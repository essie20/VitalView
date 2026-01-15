#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QUrl>


// Backend includes
#include "NetworkManager.h"
#include "VitalSignSimulator.h"


int main(int argc, char *argv[]) {
  QGuiApplication app(argc, argv);

  // Application metadata
  app.setApplicationName("VitalView");
  app.setApplicationVersion("1.0.0");
  app.setOrganizationName("Nexstim Demo");

  // Register C++ types for QML
  // Note: VitalSignSimulator and NetworkManager are registered via QML_ELEMENT
  // macro

  QQmlApplicationEngine engine;

  // Load the main QML file
  const QUrl url(QStringLiteral("qrc:/ui/Main.qml"));

  QObject::connect(
      &engine, &QQmlApplicationEngine::objectCreated, &app,
      [url](QObject *obj, const QUrl &objUrl) {
        if (!obj && url == objUrl) {
          qCritical() << "Failed to load QML file:" << objUrl;
          QCoreApplication::exit(-1);
        }
      },
      Qt::QueuedConnection);

  engine.load(url);

  return app.exec();
}
