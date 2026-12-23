#pragma once

#include <QFileInfo>
#include <QMap>
#include <QString>
#include <functional>

#include "resultadosmodelo.h"

struct OpcionesComparacion {
    bool verificarContenido = false;
    bool excluirOcultos = false;
};

struct InformeComparacion {
    QVector<ResultadoItem> items;
    int totalOrigen = 0;
    int totalDestino = 0;
    int correctos = 0;
    int faltan = 0;
    int extras = 0;
    int tamanos = 0;
    int vacios = 0;
    int contenidos = 0;
    int errores = 0;
    bool cancelado = false;
    QString error;

    bool hayProblemas() const
    {
        return faltan || extras || tamanos || vacios || contenidos || errores;
    }
};

InformeComparacion compararCarpetas(
    const QString &origen,
    const QString &destino,
    const OpcionesComparacion &opciones,
    const std::function<void(int)> &progreso,
    const std::function<bool()> &cancelado);
