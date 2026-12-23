#pragma once

#include <QAbstractListModel>
#include <QVector>

enum class TipoResultado {
    Correcto = 0,
    FaltaEnDestino,
    ExtraEnDestino,
    TamanoDistinto,
    ArchivoVacio,
    ContenidoDistinto,
    ErrorLectura
};

struct ResultadoItem {
    TipoResultado tipo = TipoResultado::Correcto;
    QString ruta;
    QString detalle;
};

class ResultadosModelo : public QAbstractListModel
{
    Q_OBJECT

    Q_PROPERTY(bool soloProblemas READ soloProblemas WRITE setSoloProblemas
               NOTIFY soloProblemasChanged)
    Q_PROPERTY(int total READ total NOTIFY totalChanged)

public:
    enum Roles {
        RutaRole = Qt::UserRole + 1,
        DetalleRole,
        TipoRole,
        TextoTipoRole,
        ColorRole,
        IconoRole,
        GravedadRole
    };
    Q_ENUM(Roles)

    explicit ResultadosModelo(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    bool soloProblemas() const;
    void setSoloProblemas(bool value);
    int total() const;

    QVector<ResultadoItem> items() const { return m_items; }
    void setItems(const QVector<ResultadoItem> &items);
    void clear();

    static QString texto(TipoResultado tipo);
    static QString color(TipoResultado tipo);
    static QString icono(TipoResultado tipo);

signals:
    void soloProblemasChanged();
    void totalChanged();

private:
    void rebuildVisible();

    static int gravedad(TipoResultado tipo);

    QVector<ResultadoItem> m_items;
    QVector<int> m_visibles;
    bool m_soloProblemas = false;
};
