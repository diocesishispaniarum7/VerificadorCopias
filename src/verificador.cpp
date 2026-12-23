#include "verificador.h"

#include <QDateTime>
#include <QFile>
#include <QTextStream>
#include <QVariantMap>
#include <QtConcurrent>

Verificador::Verificador(QObject *parent)
    : QObject(parent)
{
    connect(&m_watcher, &QFutureWatcher<InformeComparacion>::finished,
            this, &Verificador::alTerminar);
}

void Verificador::setOrigen(const QString &value)
{
    if (m_origen == value)
        return;
    m_origen = value;
    emit origenChanged();
}

void Verificador::setDestino(const QString &value)
{
    if (m_destino == value)
        return;
    m_destino = value;
    emit destinoChanged();
}

void Verificador::setVerificarContenido(bool value)
{
    if (m_verificarContenido == value)
        return;
    m_verificarContenido = value;
    emit verificarContenidoChanged();
}

void Verificador::setExcluirOcultos(bool value)
{
    if (m_excluirOcultos == value)
        return;
    m_excluirOcultos = value;
    emit excluirOcultosChanged();
}

void Verificador::setSoloProblemas(bool value)
{
    m_resultados.setSoloProblemas(value);
    emit soloProblemasChanged();
}

void Verificador::setOcupado(bool value)
{
    if (m_ocupado == value)
        return;
    m_ocupado = value;
    emit ocupadoChanged();
}

void Verificador::setProgreso(int value)
{
    if (m_progreso == value)
        return;
    m_progreso = value;
    emit progresoChanged();
}

void Verificador::setEstado(const QString &value)
{
    if (m_estado == value)
        return;
    m_estado = value;
    emit estadoChanged();
}

void Verificador::verificar()
{
    if (m_watcher.isRunning())
        return;

    if (m_origen.trimmed().isEmpty() || m_destino.trimmed().isEmpty()) {
        m_informe = InformeComparacion{};
        m_informe.error = QStringLiteral("Indica la carpeta de origen y la de destino.");
        setEstado(QStringLiteral("Faltan carpetas"));
        m_resultados.clear();
        emit informeChanged();
        return;
    }

    m_cancelado = false;
    m_descartarResultado = false;
    m_informe = InformeComparacion{};
    m_resultados.clear();
    setProgreso(0);
    setEstado(QStringLiteral("Recorriendo carpetas…"));
    setOcupado(true);
    emit informeChanged();

    const QString origen = m_origen;
    const QString destino = m_destino;
    const bool conHash = m_verificarContenido;
    const bool sinOcultos = m_excluirOcultos;

    QFuture<InformeComparacion> future = QtConcurrent::run([this, origen, destino, conHash, sinOcultos]() {
        return compararCarpetas(
            origen, destino, {conHash, sinOcultos},
            [this](int p) { emit progresoCambiado(p); },
            [this]() { return m_cancelado.load(); });
    });
    m_watcher.setFuture(future);
}

void Verificador::cancelar()
{
    if (!m_watcher.isRunning())
        return;
    m_cancelado = true;
    setEstado(QStringLiteral("Cancelando…"));
}

void Verificador::limpiar()
{
    if (m_watcher.isRunning()) {
        cancelar();
        m_descartarResultado = true;
    }

    m_informe = InformeComparacion{};
    m_resultados.clear();
    setProgreso(0);
    setEstado(QStringLiteral("Listo para verificar"));
    emit informeChanged();
}

void Verificador::alTerminar()
{
    m_informe = m_watcher.result();

    if (m_descartarResultado) {
        m_descartarResultado = false;
        m_informe = InformeComparacion{};
        m_resultados.clear();
        setProgreso(0);
        setEstado(QStringLiteral("Listo para verificar"));
        setOcupado(false);
        emit informeChanged();
        return;
    }

    if (m_informe.cancelado) {
        setEstado(QStringLiteral("Verificación cancelada"));
        setProgreso(0);
    } else if (!m_informe.error.isEmpty()) {
        setEstado(QStringLiteral("Error"));
        setProgreso(0);
    } else {
        setEstado(m_informe.hayProblemas()
                      ? QStringLiteral("Completado · hay incidencias")
                      : QStringLiteral("Completado · todo correcto"));
    }

    m_resultados.setItems(m_informe.items);
    setOcupado(false);
    emit informeChanged();
    emit verificacionTerminada(m_informe.hayProblemas() && !m_informe.cancelado && m_informe.error.isEmpty());
}

bool Verificador::exportarInforme(const QString &ruta)
{
    if (ruta.isEmpty())
        return false;

    QFile archivo(ruta);
    if (!archivo.open(QIODevice::WriteOnly | QIODevice::Text))
        return false;

    QTextStream out(&archivo);
    out << QStringLiteral("VERIFICACIÓN DE COPIAS\n");
    out << QStringLiteral("=====================\n\n");
    out << QStringLiteral("Fecha:  ") << QDateTime::currentDateTime().toString(Qt::ISODate) << '\n';
    out << QStringLiteral("Origen: ") << m_origen << '\n';
    out << QStringLiteral("Destino:") << m_destino << '\n';
    out << QStringLiteral("Modo de contenido: ")
        << (m_verificarContenido ? QStringLiteral("SHA-256") : QStringLiteral("solo tamaño")) << '\n';
    out << QStringLiteral("Archivos ocultos: ")
        << (m_excluirOcultos ? QStringLiteral("excluidos") : QStringLiteral("incluidos")) << '\n';

    if (!m_informe.error.isEmpty())
        out << QStringLiteral("\nERROR: ") << m_informe.error << '\n';
    if (m_informe.cancelado)
        out << QStringLiteral("\nVerificación cancelada por el usuario.\n");

    out << QStringLiteral("\nRESUMEN\n");
    out << QStringLiteral("  Archivos en origen:      ") << m_informe.totalOrigen << '\n';
    out << QStringLiteral("  Archivos en destino:     ") << m_informe.totalDestino << '\n';
    out << QStringLiteral("  Correctos:               ") << m_informe.correctos << '\n';
    out << QStringLiteral("  Faltan en destino:       ") << m_informe.faltan << '\n';
    out << QStringLiteral("  Solo en destino:         ") << m_informe.extras << '\n';
    out << QStringLiteral("  Tamaño distinto:         ") << m_informe.tamanos << '\n';
    out << QStringLiteral("  Archivos vacíos:         ") << m_informe.vacios << '\n';
    out << QStringLiteral("  Contenido distinto:      ") << m_informe.contenidos << '\n';
    out << QStringLiteral("  Error de lectura:        ") << m_informe.errores << '\n';

    out << QStringLiteral("\nDETALLE\n");
    out << QStringLiteral("-------\n");
    const QVector<ResultadoItem> items = m_resultados.items();
    for (const ResultadoItem &item : items) {
        out << '[' << ResultadosModelo::texto(item.tipo) << QStringLiteral("] ")
            << item.ruta << QStringLiteral(" — ") << item.detalle << '\n';
    }

    out.flush();
    const bool correcto = archivo.error() == QFileDevice::NoError;
    archivo.close();
    return correcto;
}

QVariantList Verificador::itemsDeTipo(int tipo) const
{
    QVariantList resultado;
    const auto buscado = static_cast<TipoResultado>(tipo);
    for (const ResultadoItem &item : m_informe.items) {
        if (item.tipo != buscado)
            continue;
        QVariantMap fila;
        fila.insert(QStringLiteral("ruta"), item.ruta);
        fila.insert(QStringLiteral("detalle"), item.detalle);
        fila.insert(QStringLiteral("textoTipo"), ResultadosModelo::texto(item.tipo));
        fila.insert(QStringLiteral("icono"), ResultadosModelo::icono(item.tipo));
        fila.insert(QStringLiteral("color"), ResultadosModelo::color(item.tipo));
        resultado.append(fila);
    }
    return resultado;
}

bool Verificador::exportarTipo(const QString &ruta, int tipo) const
{
    if (ruta.isEmpty())
        return false;

    const auto buscado = static_cast<TipoResultado>(tipo);
    const QString etiqueta = ResultadosModelo::texto(buscado);

    QFile archivo(ruta);
    if (!archivo.open(QIODevice::WriteOnly | QIODevice::Text))
        return false;

    QTextStream out(&archivo);
    out << QStringLiteral("VERIFICACIÓN DE COPIAS\n");
    out << QStringLiteral("=====================\n\n");
    out << QStringLiteral("Filtro:  ") << etiqueta << '\n';
    out << QStringLiteral("Fecha:   ") << QDateTime::currentDateTime().toString(Qt::ISODate) << '\n';
    out << QStringLiteral("Origen:  ") << m_origen << '\n';
    out << QStringLiteral("Destino: ") << m_destino << '\n';

    int contador = 0;
    for (const ResultadoItem &item : m_informe.items)
        if (item.tipo == buscado)
            ++contador;

    out << QStringLiteral("Elementos: ") << contador << "\n\n";
    out << QStringLiteral("DETALLE\n");
    out << QStringLiteral("-------\n");
    for (const ResultadoItem &item : m_informe.items) {
        if (item.tipo != buscado)
            continue;
        out << item.ruta << QStringLiteral(" — ") << item.detalle << '\n';
    }

    out.flush();
    const bool correcto = archivo.error() == QFileDevice::NoError;
    archivo.close();
    return correcto;
}
