#include <QGuiApplication>
#include <QQmlError>
#include <QQuickView>
#include <QDebug>
#include <QDir>
#include <QStandardPaths>
#include <QQmlContext>

#include "bridgeclient.h"
#include "controllerlearner.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QCoreApplication::setOrganizationName(QStringLiteral("plotnikovmisa135-bit"));
    QCoreApplication::setApplicationName(QStringLiteral("rosemary-ut-center"));

    BridgeClient bridge;
    ControllerLearner controllerLearner;

    const QString photoSaveDirectory =
        QStandardPaths::writableLocation(QStandardPaths::AppDataLocation)
        + QStringLiteral("/Pictures");
    if (!QDir().mkpath(photoSaveDirectory)) {
        qCritical() << "Unable to create app photo directory:" << photoSaveDirectory;
        return 1;
    }

    QQuickView view;
    view.rootContext()->setContextProperty(QStringLiteral("photoSaveDirectory"), photoSaveDirectory);
    view.rootContext()->setContextProperty(QStringLiteral("bridge"), &bridge);
    view.rootContext()->setContextProperty(QStringLiteral("controllerLearner"), &controllerLearner);
    view.setResizeMode(QQuickView::SizeRootObjectToView);
    view.setSource(QUrl(QStringLiteral("qrc:/Main.qml")));

    if (view.status() == QQuickView::Error) {
        const QList<QQmlError> errors = view.errors();
        for (const QQmlError &error : errors)
            qCritical() << error.toString();
        return 1;
    }

    view.show();
    return app.exec();
}
