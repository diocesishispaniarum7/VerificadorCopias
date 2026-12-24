#pragma once

#include <QObject>
#include <QStringList>
#include <QUrl>
#include <QVariantList>

class Sistemas : public QObject
{
    Q_OBJECT

public:
    static Sistemas &instancia();

    Q_INVOKABLE QVariantList unidadesRemovibles() const;
    Q_INVOKABLE QVariantList carpetasNube() const;
    Q_INVOKABLE QString montarUnidad(const QString &dispositivo) const;
    Q_INVOKABLE QString directorioHome() const;
    Q_INVOKABLE bool existeCarpeta(const QString &ruta) const;
    Q_INVOKABLE QUrl rutaAUrl(const QString &ruta) const;

    Sistemas(const Sistemas &) = delete;
    Sistemas &operator=(const Sistemas &) = delete;

private:
    explicit Sistemas(QObject *parent = nullptr);
};
