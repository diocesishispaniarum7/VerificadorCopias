#pragma once

#include <QObject>
#include <QString>
#include <QStringList>

class QQmlEngine;
class QTranslator;

/* Gestiona el idioma de la interfaz. Los textos de la aplicación se escriben en
   inglés (idioma base); al elegir español se instala un traductor que los
   sustituye. El idioma elegido se recuerda entre ejecuciones. */
class Traduccion : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString idioma READ idioma NOTIFY idiomaChanged)

public:
    static Traduccion &instancia();

    // El motor QML es necesario para pedirle que vuelva a traducir la interfaz
    // cuando cambia el idioma.
    void setMotor(QQmlEngine *motor);

    QString idioma() const { return m_idioma; }

    Q_INVOKABLE QStringList codigos() const;
    Q_INVOKABLE QStringList nombres() const;

    Q_INVOKABLE void setIdioma(const QString &codigo);

    // Aplica el idioma guardado en las preferencias del usuario.
    void cargarIdiomaGuardado();

signals:
    void idiomaChanged();

private:
    explicit Traduccion(QObject *parent = nullptr);

    void aplicar();

    QQmlEngine *m_motor = nullptr;
    QTranslator *m_traductor = nullptr;
    QString m_idioma = QStringLiteral("en");
};
