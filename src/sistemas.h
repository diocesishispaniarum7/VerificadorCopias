#pragma once

#include <QObject>
#include <QStringList>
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

    Sistemas(const Sistemas &) = delete;
    Sistemas &operator=(const Sistemas &) = delete;

private:
    explicit Sistemas(QObject *parent = nullptr);
};
