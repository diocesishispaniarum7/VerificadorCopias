#ifndef APPINFO_H
#define APPINFO_H

#include <QCoreApplication>
#include <QObject>
#include <QString>
#include <QtGlobal>

/* Datos estáticos de la aplicación, expuestos al QML para el «Acerca de». */
class AppInfo : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString version READ version CONSTANT)
    Q_PROPERTY(QString qtVersion READ qtVersion CONSTANT)
    Q_PROPERTY(QString developer READ developer CONSTANT)
    Q_PROPERTY(QString email READ email CONSTANT)

public:
    static AppInfo &instancia()
    {
        static AppInfo instancia;
        return instancia;
    }

    QString version() const
    {
        const QString valor = QCoreApplication::applicationVersion();
        return valor.isEmpty() ? QStringLiteral("1.0.0") : valor;
    }

    QString qtVersion() const
    {
        return QString::fromLatin1(qVersion());
    }

    QString developer() const
    {
        return QStringLiteral("Juan Miguel Martin");
    }

    QString email() const
    {
        return QStringLiteral("diocesis.hispaniarum7@gmail.com");
    }

private:
    explicit AppInfo(QObject *parent = nullptr) : QObject(parent) {}
};

#endif // APPINFO_H
