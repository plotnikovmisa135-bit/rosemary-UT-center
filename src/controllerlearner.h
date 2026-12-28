#ifndef CONTROLLERLEARNER_H
#define CONTROLLERLEARNER_H

#include <QObject>
#include <QProcess>
#include <QString>

// Runs the read-only evdev learner as the app user. It never needs root.
class ControllerLearner : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool learning READ learning NOTIFY statusChanged)
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)

public:
    explicit ControllerLearner(QObject *parent = nullptr);

    bool learning() const;
    QString status() const;

    Q_INVOKABLE void learn(const QString &target);
    Q_INVOKABLE void cancel();

signals:
    void statusChanged();
    void learningFinished(const QString &actionId, bool ok,
                          const QString &resultJson);

private:
    void finishProcess(int exitCode, QProcess::ExitStatus exitStatus);
    QString learnerPath() const;

    QProcess m_process;
    QString m_target;
    QString m_status;
    QByteArray m_stdout;
    QByteArray m_stderr;
    bool m_cancelled;
};

#endif // CONTROLLERLEARNER_H
