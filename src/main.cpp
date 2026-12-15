#include <QApplication>
#include <QDebug>
#include <QIcon>
#include <QImageReader>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>

#include <KAboutData>
#include <KIconTheme>
#include <KLocalizedContext>
#include <KLocalizedQmlContext>
#include <KLocalizedString>

#include <qapplication.h>
#include <qcoreapplication.h>
#include <qqmlapplicationengine.h>
#include <qtdeprecationdefinitions.h>
#include <qurl.h>

Q_DECL_EXPORT int main(int argc, char *argv[]) {
    KIconTheme::initTheme();

    QApplication app(argc, argv);
    app.setWindowIcon(QIcon::fromTheme(QStringLiteral("folder-pictures")));

    KLocalizedString::setApplicationDomain("gallery");

    QApplication::setOrganizationName(QStringLiteral("mnmun"));
    QApplication::setOrganizationDomain(QStringLiteral("github.com"));
    QApplication::setApplicationName(QStringLiteral("gallery"));
    QApplication::setDesktopFileName(
        QStringLiteral("com.github.mnmun.gallery"));

    QApplication::setStyle(QStringLiteral("breeze"));
    if (qEnvironmentVariableIsEmpty("QT_QUICK_CONTROLS_STYLE")) {
        QQuickStyle::setStyle(QStringLiteral("org.kde.desktop"));
    }

    KAboutData aboutData(QStringLiteral("gallery"), i18nc("@title", "gallery"),
                         QStringLiteral("1.0.0"), i18n("Image viewer"),
                         KAboutLicense::MIT, i18n("(c) 2026"));
    aboutData.setProgramLogo(QStringLiteral("folder-pictures"));

    aboutData.setHomepage(QStringLiteral("https://github.com/mnmun/gallery"));
    aboutData.addAuthor(i18nc("@info:credit", "mnmun"),
                        i18nc("@info:credit", "Maintainer"),
                        QStringLiteral("mnmnmun@proton.me"),
                        QStringLiteral("https://mnmun.github.io/"));
    KAboutData::setApplicationData(aboutData);

    qmlRegisterSingletonType("com.github.mnmun.gallery", 1, 0, "About",
                             [](QQmlEngine *engine, QJSEngine *) -> QJSValue {
                                 return engine->toScriptValue(
                                     KAboutData::applicationData());
                             });

    QQmlApplicationEngine engine;

    KLocalization::setupLocalizedContext(&engine);
    engine.load(QUrl(QStringLiteral("qrc:///Main.qml")));

    if (engine.rootObjects().isEmpty()) {
        return -1;
    }

    return app.exec();
}
