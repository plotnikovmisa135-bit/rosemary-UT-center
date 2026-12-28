#include "controllerlearner.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QStringList>

ControllerLearner::ControllerLearner(QObject *parent)
    : QObject(parent)
    , m_status(QStringLiteral("No controller input is being learned."))
    , m_cancelled(false)
{
    connect(&m_process, &QProcess::readyReadStandardOutput, this, [this]() {
        m_stdout += m_process.readAllStandardOutput();
    });
    connect(&m_process, &QProcess::readyReadStandardError, this, [this]() {
        m_stderr += m_process.readAllStandardError();
    });
    connect(&m_process,
            static_cast<void (QProcess::*)(int, QProcess::ExitStatus)>(&QProcess::finished),
            this, [this](int code, QProcess::ExitStatus status) {
        finishProcess(code, status);
    });
    connect(&m_process,
            static_cast<void (QProcess::*)(QProcess::ProcessError)>(&QProcess::error),
            this, [this](QProcess::ProcessError error) {
        if (error == QProcess::FailedToStart) {
            m_status = QStringLiteral("Could not start the controller learner: ")
                    + m_process.errorString();
            emit statusChanged();
            emit learningFinished(m_target, false, QString());
        }
    });
}

bool ControllerLearner::learning() const
{
    return m_process.state() != QProcess::NotRunning;
}

QString ControllerLearner::status() const
{
    return m_status;
}

QString ControllerLearner::learnerPath() const
{
    QDir packageRoot(QCoreApplication::applicationDirPath());
    if (!packageRoot.cdUp() || !packageRoot.cdUp() || !packageRoot.cdUp())
        return QString();
    return packageRoot.filePath(
                QStringLiteral("share/rosemary-ut-center/tools/controller-learn.py"));
}

void ControllerLearner::learn(const QString &target)
{
    static const QStringList allowedTargets = QStringList()
            << QStringLiteral("move_up") << QStringLiteral("move_down")
            << QStringLiteral("move_left") << QStringLiteral("move_right")
            << QStringLiteral("jump") << QStringLiteral("interact")
            << QStringLiteral("attack") << QStringLiteral("inventory")
            << QStringLiteral("pause") << QStringLiteral("use_item");
    if (learning() || !allowedTargets.contains(target))
        return;

    const QString script = learnerPath();
    if (script.isEmpty() || !QFile::exists(script)) {
        m_status = QStringLiteral("Controller learner script was not found in the installed package.");
        emit statusChanged();
        emit learningFinished(target, false, QString());
        return;
    }

    m_target = target;
    m_stdout.clear();
    m_stderr.clear();
    m_cancelled = false;
    m_status = QStringLiteral("Listening: press the controller control to bind.");
    emit statusChanged();

    m_process.setProgram(QStringLiteral("/usr/bin/python3"));
    m_process.setArguments(QStringList() << script << target);
    m_process.setProcessChannelMode(QProcess::SeparateChannels);
    m_process.start();
}

void ControllerLearner::cancel()
{
    if (!learning())
        return;
    m_cancelled = true;
    m_process.kill();
}

void ControllerLearner::finishProcess(int exitCode, QProcess::ExitStatus exitStatus)
{
    m_stdout += m_process.readAllStandardOutput();
    m_stderr += m_process.readAllStandardError();

    if (m_cancelled) {
        m_status = QStringLiteral("Learning cancelled.");
        emit statusChanged();
        emit learningFinished(m_target, false, QString());
        return;
    }

    QJsonObject captured;
    bool found = false;
    const QList<QByteArray> lines = m_stdout.split('\n');
    for (const QByteArray &line : lines) {
        const QJsonDocument document = QJsonDocument::fromJson(line.trimmed());
        if (document.isObject()) {
            captured = document.object();
            found = true;
        }
    }

    const bool ok = exitStatus == QProcess::NormalExit && exitCode == 0 && found;
    if (ok) {
        m_status = QStringLiteral("Captured ") +
                captured.value(QStringLiteral("control")).toString() +
                QStringLiteral(" for ") + m_target + QStringLiteral(".");
        emit learningFinished(m_target, true,
                              QString::fromUtf8(QJsonDocument(captured).toJson(QJsonDocument::Compact)));
    } else {
        QString detail = QString::fromUtf8(m_stderr).trimmed();
        if (detail.isEmpty())
            detail = QStringLiteral("No controller input was captured.");
        m_status = detail;
        emit learningFinished(m_target, false, QString());
    }
    emit statusChanged();
}
