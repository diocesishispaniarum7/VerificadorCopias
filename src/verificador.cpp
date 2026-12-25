#include "verificador.h"

#include <QDateTime>
#include <QFile>
#include <QTextStream>
#include <QVariantMap>
#include <QtConcurrent>

Verificador::Verificador(QObject *parent)
    : QObject(parent)
{
    m_estado = tr("Ready to verify");
    connect(&m_watcher, &QFutureWatcher<InformeComparacion>::finished,
            this, &Verificador::alTerminar);
    connect(this, &Verificador::progresoCambiado,
            this, &Verificador::setProgreso, Qt::QueuedConnection);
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
        m_informe.error = tr("Specify the origin and target folders.");
        setEstado(tr("Folders missing"));
        m_resultados.clear();
        emit informeChanged();
        return;
    }

    m_cancelado = false;
    m_descartarResultado = false;
    m_informe = InformeComparacion{};
    m_resultados.clear();
    setProgreso(0);
    setEstado(tr("Scanning folders…"));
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
    setEstado(tr("Cancelling…"));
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
    setEstado(tr("Ready to verify"));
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
        setEstado(tr("Ready to verify"));
        setOcupado(false);
        emit informeChanged();
        return;
    }

    if (m_informe.cancelado) {
        setEstado(tr("Verification cancelled"));
        setProgreso(0);
    } else if (!m_informe.error.isEmpty()) {
        setEstado(tr("Error"));
        setProgreso(0);
    } else {
        setEstado(m_informe.hayProblemas()
                      ? tr("Completed · issues found")
                      : tr("Completed · all good"));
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
    out << tr("COPY VERIFICATION") << '\n';
    out << QStringLiteral("=====================\n\n");
    out << tr("Date:    ") << QDateTime::currentDateTime().toString(Qt::ISODate) << '\n';
    out << tr("Origin:  ") << m_origen << '\n';
    out << tr("Target:  ") << m_destino << '\n';
    out << tr("Content mode: ")
        << (m_verificarContenido ? QStringLiteral("SHA-256") : tr("size only")) << '\n';
    out << tr("Hidden files: ")
        << (m_excluirOcultos ? tr("excluded") : tr("included")) << '\n';

    if (!m_informe.error.isEmpty())
        out << QStringLiteral("\nERROR: ") << m_informe.error << '\n';
    if (m_informe.cancelado)
        out << tr("\nVerification cancelled by the user.\n");

    out << tr("\nSUMMARY\n");
    out << tr("  Files in origin:         ") << m_informe.totalOrigen << '\n';
    out << tr("  Files in target:         ") << m_informe.totalDestino << '\n';
    out << tr("  OK:                      ") << m_informe.correctos << '\n';
    out << tr("  Missing in target:       ") << m_informe.faltan << '\n';
    out << tr("  Only in target:          ") << m_informe.extras << '\n';
    out << tr("  Size mismatch:           ") << m_informe.tamanos << '\n';
    out << tr("  Empty files:             ") << m_informe.vacios << '\n';
    out << tr("  Content mismatch:        ") << m_informe.contenidos << '\n';
    out << tr("  Read error:              ") << m_informe.errores << '\n';

    out << tr("\nDETAIL\n");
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
    out << tr("COPY VERIFICATION") << '\n';
    out << QStringLiteral("=====================\n\n");
    out << tr("Filter:  ") << etiqueta << '\n';
    out << tr("Date:    ") << QDateTime::currentDateTime().toString(Qt::ISODate) << '\n';
    out << tr("Origin:  ") << m_origen << '\n';
    out << tr("Target:  ") << m_destino << '\n';

    int contador = 0;
    for (const ResultadoItem &item : m_informe.items)
        if (item.tipo == buscado)
            ++contador;

    out << tr("Items:   ") << contador << "\n\n";
    out << tr("\nDETAIL\n");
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
