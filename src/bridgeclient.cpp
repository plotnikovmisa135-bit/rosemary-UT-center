#include "bridgeclient.h"

#include <QDir>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocalSocket>
#include <QSharedPointer>
#include <QTimer>

namespace {
const char kPackage[] = "com.ubuntu.developer.plotnikovmisa135.rosemaryutcenter";
const int kTimeoutMs = 8000;
}

BridgeClient::BridgeClient(const QString &socketPath, QObject *parent)
    : QObject(parent)
    , m_socketPath(socketPath)
    , m_available(false)
    , m_status(QStringLiteral("Bridge status: not checked yet"))
{
    if (m_socketPath.isEmpty()) {
        m_socketPath = QDir::homePath() + QStringLiteral("/.local/share/")
                + QLatin1String(kPackage) + QStringLiteral("/bridge.sock");
    }
}

void BridgeClient::checkBridge()
{
    sendAction(QStringLiteral("ping"), false);
}

void BridgeClient::fingerprintStatus()
{
    sendAction(QStringLiteral("fpc_status"), false);
}

void BridgeClient::fingerprintStart()
{
    sendAction(QStringLiteral("fpc_start"), false);
}

void BridgeClient::fingerprintStop()
{
    sendAction(QStringLiteral("fpc_stop"), false);
}

void BridgeClient::flashlightStatus()
{
    sendAction(QStringLiteral("flashlight_status"), false);
}

void BridgeClient::flashlightOn()
{
    sendAction(QStringLiteral("flashlight_on"), false);
}

void BridgeClient::flashlightOff()
{
    sendAction(QStringLiteral("flashlight_off"), false);
}

void BridgeClient::flashlightSet(int level)
{
    if (level < 0 || level > 31) {
        emit actionFinished(QStringLiteral("flashlight_set"), false,
                            QStringLiteral("Brightness must be from 0 to 31."));
        return;
    }
    sendAction(QStringLiteral("flashlight_set"), false, level);
}

void BridgeClient::rebootStandard()
{
    sendAction(QStringLiteral("reboot_standard"), true);
}

void BridgeClient::rebootPanic()
{
    sendAction(QStringLiteral("reboot_panic"), true);
}

void BridgeClient::powerOff()
{
    sendAction(QStringLiteral("power_off"), true);
}

void BridgeClient::setStatus(bool available, const QString &status)
{
    if (m_available == available && m_status == status)
        return;
    m_available = available;
    m_status = status;
    emit bridgeStatusChanged();
}

void BridgeClient::sendAction(const QString &action, bool disconnectMeansSuccess, int level)
{
    QLocalSocket *socket = new QLocalSocket(this);
    QTimer *timeout = new QTimer(socket);
    timeout->setSingleShot(true);
    QSharedPointer<bool> finished(new bool(false));

    auto finish = [this, socket, action, finished](bool ok, const QString &message) {
        if (*finished)
            return;
        *finished = true;
        socket->disconnect();
        socket->abort();
        socket->deleteLater();
        if (action == QLatin1String("ping")) {
            setStatus(ok, ok ? QStringLiteral("Bridge status: connected")
                             : QStringLiteral("Bridge status: ") + message);
        }
        emit actionFinished(action, ok, message);
    };

    auto consumeReply = [socket, finish]() -> bool {
        if (!socket->canReadLine())
            return false;
        const QJsonDocument doc = QJsonDocument::fromJson(socket->readLine());
        const QJsonObject reply = doc.object();
        if (!reply.contains(QStringLiteral("ok"))) {
            finish(false, QStringLiteral("The bridge sent an unreadable reply."));
        } else {
            finish(reply.value(QStringLiteral("ok")).toBool(),
                   reply.value(QStringLiteral("message")).toString());
        }
        return true;
    };

    connect(socket, &QLocalSocket::connected, socket, [socket, action, level]() {
        QJsonObject request;
        request.insert(QStringLiteral("action"), action);
        if (level >= 0)
            request.insert(QStringLiteral("level"), level);
        socket->write(QJsonDocument(request).toJson(QJsonDocument::Compact) + '\n');
    });

    connect(socket, &QLocalSocket::readyRead, socket, [consumeReply]() {
        consumeReply();
    });

    connect(socket, &QLocalSocket::disconnected, socket,
            [finish, consumeReply, disconnectMeansSuccess]() {
        if (consumeReply())
            return;
        if (disconnectMeansSuccess) {
            finish(true, QStringLiteral("The bridge closed the connection; the device may already be restarting or shutting down."));
        } else {
            finish(false, QStringLiteral("The bridge closed the connection without replying."));
        }
    });

    connect(socket,
            static_cast<void (QLocalSocket::*)(QLocalSocket::LocalSocketError)>(&QLocalSocket::error),
            socket, [finish](QLocalSocket::LocalSocketError error) {
        switch (error) {
        case QLocalSocket::PeerClosedError:
            return;
        case QLocalSocket::ServerNotFoundError:
        case QLocalSocket::ConnectionRefusedError:
            finish(false, QStringLiteral("The privileged bridge is not running. Install it first (see the README)."));
            break;
        case QLocalSocket::SocketAccessError:
            finish(false, QStringLiteral("Access to the bridge socket was denied (permissions or AppArmor)."));
            break;
        default:
            finish(false, QStringLiteral("Bridge connection error."));
            break;
        }
    });

    connect(timeout, &QTimer::timeout, socket, [finish]() {
        finish(false, QStringLiteral("Timed out waiting for the bridge."));
    });

    timeout->start(kTimeoutMs);
    socket->connectToServer(m_socketPath);
}
