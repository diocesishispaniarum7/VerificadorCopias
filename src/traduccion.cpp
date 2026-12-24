#include "traduccion.h"

#include <QCoreApplication>
#include <QQmlEngine>
#include <QSettings>
#include <QTranslator>

namespace {
const QString kIdiomaPorDefecto = QStringLiteral("en");
const QString kClaveIdioma = QStringLiteral("interfaz/idioma");
}

Traduccion &Traduccion::instancia()
{
    static Traduccion instancia;
    return instancia;
}

Traduccion::Traduccion(QObject *parent)
    : QObject(parent)
{
}

void Traduccion::setMotor(QQmlEngine *motor)
{
    m_motor = motor;
}

QStringList Traduccion::codigos() const
{
    return {QStringLiteral("en"), QStringLiteral("es")};
}

QStringList Traduccion::nombres() const
{
    return {QStringLiteral("English"), QStringLiteral("Español")};
}

void Traduccion::cargarIdiomaGuardado()
{
    QSettings ajustes;
    const QString guardado = ajustes.value(kClaveIdioma, kIdiomaPorDefecto).toString();
    m_idioma = codigos().contains(guardado) ? guardado : kIdiomaPorDefecto;
    aplicar();
}

void Traduccion::setIdioma(const QString &codigo)
{
    if (!codigos().contains(codigo))
        return;
    m_idioma = codigo;
    aplicar();
}

void Traduccion::aplicar()
{
    if (m_traductor) {
        QCoreApplication::removeTranslator(m_traductor);
        delete m_traductor;
        m_traductor = nullptr;
    }

    // El inglés es el idioma base de los textos, así que no necesita traductor.
    if (m_idioma == QLatin1String("es")) {
        auto *traductor = new QTranslator(this);
        if (traductor->load(QStringLiteral(":/i18n/VerificadorCopias_es.qm")))
            m_traductor = traductor;
        else
            delete traductor;
    }

    if (m_traductor)
        QCoreApplication::installTranslator(m_traductor);

    if (m_motor)
        m_motor->retranslate();

    QSettings ajustes;
    ajustes.setValue(kClaveIdioma, m_idioma);

    emit idiomaChanged();
}
