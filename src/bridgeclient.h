#ifndef BRIDGECLIENT_H
#define BRIDGECLIENT_H

#include <QObject>
#include <QString>

// Talks to the root helper in bridge/rosemary-bridge over a Unix socket.
// Only fixed, named operations are exposed to QML; nothing user-supplied
// is ever sent to the helper.
class BridgeClient : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool bridgeAvailable READ bridgeAvailable NOTIFY bridgeStatusChanged)
    Q_PROPERTY(QString bridgeStatus READ bridgeStatus NOTIFY bridgeStatusChanged)

public:
    explicit BridgeClient(const QString &socketPath = QString(), QObject *parent = nullptr);

    bool bridgeAvailable() const { return m_available; }
    QString bridgeStatus() const { return m_status; }

    Q_INVOKABLE void checkBridge();
    Q_INVOKABLE void fingerprintStatus();
    Q_INVOKABLE void fingerprintStart();
    Q_INVOKABLE void fingerprintStop();
    Q_INVOKABLE void vibratorStatus();
    Q_INVOKABLE void vibrateTest();
    Q_INVOKABLE void flashlightStatus();
    Q_INVOKABLE void flashlightOn();
    Q_INVOKABLE void flashlightOff();
    Q_INVOKABLE void flashlightSet(int level);
    Q_INVOKABLE void rebootStandard();
    Q_INVOKABLE void rebootPanic();
    Q_INVOKABLE void powerOff();

signals:
    void bridgeStatusChanged();
    void actionFinished(const QString &action, bool ok, const QString &message);

private:
    void sendAction(const QString &action, bool disconnectMeansSuccess, int level = -1);
    void setStatus(bool available, const QString &status);

    QString m_socketPath;
    bool m_available;
    QString m_status;
};

#endif // BRIDGECLIENT_H
