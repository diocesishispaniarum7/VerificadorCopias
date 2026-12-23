#include "resultadosmodelo.h"

ResultadosModelo::ResultadosModelo(QObject *parent)
    : QAbstractListModel(parent)
{
}

int ResultadosModelo::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid())
        return 0;
    return m_visibles.size();
}

QVariant ResultadosModelo::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_visibles.size())
        return {};

    const ResultadoItem &item = m_items.at(m_visibles.at(index.row()));

    switch (role) {
    case Qt::DisplayRole:
    case RutaRole:
        return item.ruta;
    case DetalleRole:
        return item.detalle;
    case TipoRole:
        return static_cast<int>(item.tipo);
    case TextoTipoRole:
        return texto(item.tipo);
    case ColorRole:
        return color(item.tipo);
    case IconoRole:
        return icono(item.tipo);
    case GravedadRole:
        return gravedad(item.tipo);
    default:
        return {};
    }
}

QHash<int, QByteArray> ResultadosModelo::roleNames() const
{
    return {
        {RutaRole, "ruta"},
        {DetalleRole, "detalle"},
        {TipoRole, "tipo"},
        {TextoTipoRole, "textoTipo"},
        {ColorRole, "colorResultado"},
        {IconoRole, "iconoResultado"},
        {GravedadRole, "gravedad"}
    };
}

bool ResultadosModelo::soloProblemas() const
{
    return m_soloProblemas;
}

void ResultadosModelo::setSoloProblemas(bool value)
{
    if (m_soloProblemas == value)
        return;

    m_soloProblemas = value;
    beginResetModel();
    rebuildVisible();
    endResetModel();
    emit soloProblemasChanged();
}

int ResultadosModelo::total() const
{
    return m_items.size();
}

void ResultadosModelo::setItems(const QVector<ResultadoItem> &items)
{
    beginResetModel();
    m_items = items;
    rebuildVisible();
    endResetModel();
    emit totalChanged();
}

void ResultadosModelo::clear()
{
    beginResetModel();
    m_items.clear();
    m_visibles.clear();
    endResetModel();
    emit totalChanged();
}

void ResultadosModelo::rebuildVisible()
{
    m_visibles.clear();
    m_visibles.reserve(m_items.size());
    for (int i = 0; i < m_items.size(); ++i) {
        if (!m_soloProblemas || m_items.at(i).tipo != TipoResultado::Correcto)
            m_visibles.append(i);
    }
}

QString ResultadosModelo::texto(TipoResultado tipo)
{
    switch (tipo) {
    case TipoResultado::Correcto:
        return QStringLiteral("Correcto");
    case TipoResultado::FaltaEnDestino:
        return QStringLiteral("Falta en destino");
    case TipoResultado::ExtraEnDestino:
        return QStringLiteral("Solo en destino");
    case TipoResultado::TamanoDistinto:
        return QStringLiteral("Tamaño distinto");
    case TipoResultado::ArchivoVacio:
        return QStringLiteral("Archivo vacío");
    case TipoResultado::ContenidoDistinto:
        return QStringLiteral("Contenido distinto");
    case TipoResultado::ErrorLectura:
        return QStringLiteral("No se pudo leer");
    }
    return {};
}

QString ResultadosModelo::color(TipoResultado tipo)
{
    switch (tipo) {
    case TipoResultado::Correcto:
        return QStringLiteral("#16a34a");
    case TipoResultado::FaltaEnDestino:
    case TipoResultado::TamanoDistinto:
    case TipoResultado::ContenidoDistinto:
        return QStringLiteral("#dc2626");
    case TipoResultado::ExtraEnDestino:
    case TipoResultado::ArchivoVacio:
        return QStringLiteral("#ea580c");
    case TipoResultado::ErrorLectura:
        return QStringLiteral("#7c3aed");
    }
    return QStringLiteral("#6b7280");
}

QString ResultadosModelo::icono(TipoResultado tipo)
{
    switch (tipo) {
    case TipoResultado::Correcto:
        return QStringLiteral("✓");
    case TipoResultado::FaltaEnDestino:
        return QStringLiteral("✕");
    case TipoResultado::ExtraEnDestino:
        return QStringLiteral("＋");
    case TipoResultado::TamanoDistinto:
    case TipoResultado::ContenidoDistinto:
        return QStringLiteral("≠");
    case TipoResultado::ArchivoVacio:
        return QStringLiteral("∅");
    case TipoResultado::ErrorLectura:
        return QStringLiteral("!");
    }
    return QStringLiteral("•");
}

int ResultadosModelo::gravedad(TipoResultado tipo)
{
    switch (tipo) {
    case TipoResultado::Correcto:
        return 0;
    case TipoResultado::ExtraEnDestino:
    case TipoResultado::ArchivoVacio:
    case TipoResultado::ErrorLectura:
        return 1;
    default:
        return 2;
    }
}
