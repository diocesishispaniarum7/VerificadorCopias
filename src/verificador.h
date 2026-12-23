#pragma once

#include <QFutureWatcher>
#include <QObject>
#include <QString>
#include <QVariantList>
#include <atomic>

#include "comparador.h"
#include "resultadosmodelo.h"

class Verificador : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString origen READ origen WRITE setOrigen NOTIFY origenChanged)
    Q_PROPERTY(QString destino READ destino WRITE setDestino NOTIFY destinoChanged)
    Q_PROPERTY(bool verificarContenido READ verificarContenido
               WRITE setVerificarContenido NOTIFY verificarContenidoChanged)
    Q_PROPERTY(bool excluirOcultos READ excluirOcultos
               WRITE setExcluirOcultos NOTIFY excluirOcultosChanged)
    Q_PROPERTY(bool ocupado READ ocupado NOTIFY ocupadoChanged)
    Q_PROPERTY(int progreso READ getProgreso NOTIFY progresoChanged)
    Q_PROPERTY(QString estado READ estado NOTIFY estadoChanged)
    Q_PROPERTY(ResultadosModelo *resultados READ resultados CONSTANT)
    Q_PROPERTY(bool soloProblemas READ soloProblemas WRITE setSoloProblemas
               NOTIFY soloProblemasChanged)

    Q_PROPERTY(int totalOrigen READ totalOrigen NOTIFY informeChanged)
    Q_PROPERTY(int totalDestino READ totalDestino NOTIFY informeChanged)
    Q_PROPERTY(int correctos READ correctos NOTIFY informeChanged)
    Q_PROPERTY(int faltan READ faltan NOTIFY informeChanged)
    Q_PROPERTY(int extras READ extras NOTIFY informeChanged)
    Q_PROPERTY(int tamanos READ tamanos NOTIFY informeChanged)
    Q_PROPERTY(int vacios READ vacios NOTIFY informeChanged)
    Q_PROPERTY(int contenidos READ contenidos NOTIFY informeChanged)
    Q_PROPERTY(int errores READ errores NOTIFY informeChanged)
    Q_PROPERTY(bool hayProblemas READ hayProblemas NOTIFY informeChanged)
    Q_PROPERTY(QString ultimoError READ ultimoError NOTIFY informeChanged)

public:
    explicit Verificador(QObject *parent = nullptr);

    QString origen() const { return m_origen; }
    QString destino() const { return m_destino; }
    bool verificarContenido() const { return m_verificarContenido; }
    bool excluirOcultos() const { return m_excluirOcultos; }
    bool ocupado() const { return m_ocupado; }
    int getProgreso() const { return m_progreso; }
    QString estado() const { return m_estado; }
    ResultadosModelo *resultados() { return &m_resultados; }

    bool soloProblemas() const { return m_resultados.soloProblemas(); }
    void setSoloProblemas(bool value);

    int totalOrigen() const { return m_informe.totalOrigen; }
    int totalDestino() const { return m_informe.totalDestino; }
    int correctos() const { return m_informe.correctos; }
    int faltan() const { return m_informe.faltan; }
    int extras() const { return m_informe.extras; }
    int tamanos() const { return m_informe.tamanos; }
    int vacios() const { return m_informe.vacios; }
    int contenidos() const { return m_informe.contenidos; }
    int errores() const { return m_informe.errores; }
    bool hayProblemas() const { return m_informe.hayProblemas(); }
    QString ultimoError() const { return m_informe.error; }

    void setOrigen(const QString &value);
    void setDestino(const QString &value);
    void setVerificarContenido(bool value);
    void setExcluirOcultos(bool value);

    Q_INVOKABLE void verificar();
    Q_INVOKABLE void cancelar();
    Q_INVOKABLE void limpiar();
    Q_INVOKABLE bool exportarInforme(const QString &ruta);
    Q_INVOKABLE QVariantList itemsDeTipo(int tipo) const;
    Q_INVOKABLE bool exportarTipo(const QString &ruta, int tipo) const;

signals:
    void origenChanged();
    void destinoChanged();
    void verificarContenidoChanged();
    void excluirOcultosChanged();
    void ocupadoChanged();
    void progresoChanged();
    void estadoChanged();
    void soloProblemasChanged();
    void informeChanged();
    void progresoCambiado(int valor);
    void verificacionTerminada(bool conProblemas);

private slots:
    void alTerminar();

private:
    void setOcupado(bool value);
    void setProgreso(int value);
    void setEstado(const QString &value);

    QString m_origen;
    QString m_destino;
    bool m_verificarContenido = false;
    bool m_excluirOcultos = false;
    bool m_ocupado = false;
    int m_progreso = 0;
    QString m_estado = QStringLiteral("Listo para verificar");

    ResultadosModelo m_resultados;
    InformeComparacion m_informe;
    QFutureWatcher<InformeComparacion> m_watcher;
    std::atomic<bool> m_cancelado{false};
    bool m_descartarResultado = false;
};
