#include <QGuiApplication>
#include <QQmlError>
#include <QQuickView>
#include <QDebug>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQuickView view;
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
