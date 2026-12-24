#include <QCoreApplication>
#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQmlError>
#include <QQuickStyle>
#include <QTextStream>

#include "appinfo.h"
#include "comparador.h"
#include "resultadosmodelo.h"
#include "sistemas.h"
#include "traduccion.h"
#include "verificador.h"

namespace {

int ejecutarCli(const QStringList &args)
{
    const int indice = args.indexOf(QStringLiteral("--verificar"));
    if (indice < 0 || indice + 2 >= args.size()) {
        QTextStream(stderr) << "Usage: VerificadorCopias --verificar ORIGIN DESTINATION [--hash] [--excluir-ocultos]\n";
        return 2;
    }

    const QString origen = args.at(indice + 1);
    const QString destino = args.at(indice + 2);
    const bool conHash = args.contains(QStringLiteral("--hash"));
    const bool sinOcultos = args.contains(QStringLiteral("--excluir-ocultos"));

    const InformeComparacion informe = compararCarpetas(
        origen, destino, {conHash, sinOcultos}, nullptr, nullptr);

    QTextStream salida(stdout);
    if (!informe.error.isEmpty()) {
        salida << "ERROR: " << informe.error << '\n';
        return 2;
    }

    salida << "Origin:  " << origen << '\n'
           << "Target:  " << destino << '\n'
           << "Files: " << informe.totalOrigen << " (origin) / "
           << informe.totalDestino << " (target)\n"
           << "OK: " << informe.correctos
           << " | Missing: " << informe.faltan
           << " | Only in target: " << informe.extras
           << " | Size: " << informe.tamanos
           << " | Empty: " << informe.vacios
           << " | Content: " << informe.contenidos
           << " | Errors: " << informe.errores << '\n';

    for (const ResultadoItem &item : informe.items) {
        if (item.tipo == TipoResultado::Correcto)
            continue;
        salida << '[' << ResultadosModelo::texto(item.tipo) << "] "
               << item.ruta << " — " << item.detalle << '\n';
    }

    return informe.hayProblemas() ? 1 : 0;
}

} // namespace

int main(int argc, char *argv[])
{
    // Se detecta antes de crear la aplicación porque QCoreApplication::arguments()
    // solo está disponible una vez existe la instancia.
    bool modoCli = false;
    for (int i = 1; i < argc; ++i) {
        if (QString::fromLocal8Bit(argv[i]) == QStringLiteral("--verificar"))
            modoCli = true;
    }

    if (modoCli) {
        QCoreApplication app(argc, argv);
        app.setApplicationName(QStringLiteral("Copy Verifier"));
        return ejecutarCli(app.arguments());
    }

    QGuiApplication app(argc, argv);
    app.setOrganizationName(QStringLiteral("VerificadorCopias"));
    app.setApplicationName(QStringLiteral("Copy Verifier"));
#ifdef VERIFICADOR_VERSION
    app.setApplicationVersion(QStringLiteral(VERIFICADOR_VERSION));
#else
    app.setApplicationVersion(QStringLiteral("1.0.0"));
#endif
    app.setWindowIcon(QIcon(QStringLiteral(":/iconos/packaging/icon.svg")));

    // Estilo uniforme e independiente de la plataforma. Los colores del texto de
    // los controles se fijan con la paleta clara definida en QML (Main.qml y el
    // window de detalle en Tarjeta.qml), para que las letras sean legibles aunque
    // el sistema use un tema oscuro.
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    qmlRegisterType<Verificador>("VerificadorCopias", 1, 0, "Verificador");
    qmlRegisterType<ResultadosModelo>("VerificadorCopias", 1, 0, "ModeloResultados");
    qmlRegisterSingletonInstance("VerificadorCopias", 1, 0, "Sistemas",
                                 &Sistemas::instancia());
    qmlRegisterSingletonInstance("VerificadorCopias", 1, 0, "AppInfo",
                                 &AppInfo::instancia());
    qmlRegisterSingletonInstance("VerificadorCopias", 1, 0, "Traduccion",
                                 &Traduccion::instancia());

    QQmlApplicationEngine engine;
    // El idioma guardado se aplica antes de cargar la interfaz para que los
    // textos se muestren ya en el idioma elegido.
    Traduccion::instancia().setMotor(&engine);
    Traduccion::instancia().cargarIdiomaGuardado();
    QObject::connect(&engine, &QQmlEngine::warnings, &app,
                     [](const QList<QQmlError> &errores) {
                         for (const QQmlError &error : errores)
                             QTextStream(stderr) << error.toString() << '\n';
                     });
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
                     &app, [](const QUrl &url) {
                         QTextStream(stderr) << "Could not create the main window: "
                                             << url.toString() << '\n';
                         QCoreApplication::exit(-1);
                     }, Qt::QueuedConnection);
    engine.load(QUrl(QStringLiteral("qrc:/qml/Main.qml")));

    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
