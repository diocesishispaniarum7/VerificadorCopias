#include "comparador.h"

#include <QCoreApplication>
#include <QCryptographicHash>
#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QLocale>

namespace {

using MapaArchivos = QMap<QString, QFileInfo>;

// Los mensajes de esta unidad se traducen con el contexto "Comparador". Se
// llama a QCoreApplication::translate() con el texto literal en cada punto
// para que lupdate pueda extraerlo (no admite literales tras una variable).
QDir::Filters filtros(bool excluirOcultos)
{
    QDir::Filters resultado = QDir::Files | QDir::NoDotAndDotDot | QDir::NoSymLinks;
    if (!excluirOcultos)
        resultado |= QDir::Hidden;
    return resultado;
}

QString tamanoLegible(qint64 bytes)
{
    if (bytes < 1024)
        return QStringLiteral("%1 B").arg(bytes);
    if (bytes < 1024 * 1024)
        return QStringLiteral("%1 KB").arg(QLocale::c().toString(double(bytes) / 1024, 'f', 1));
    if (bytes < 1024LL * 1024 * 1024)
        return QStringLiteral("%1 MB").arg(QLocale::c().toString(double(bytes) / (1024 * 1024), 'f', 1));
    return QStringLiteral("%1 GB").arg(QLocale::c().toString(double(bytes) / (1024.0 * 1024 * 1024), 'f', 2));
}

int contarArchivos(const QString &raiz, bool excluirOcultos)
{
    int total = 0;
    QDirIterator it(raiz, filtros(excluirOcultos), QDirIterator::Subdirectories);
    while (it.hasNext()) {
        it.next();
        ++total;
    }
    return total;
}

bool escanear(const QString &raiz, MapaArchivos &salida, bool excluirOcultos,
              const std::function<void(int)> &progreso,
              const std::function<bool()> &cancelado,
              int base, int rango, int total)
{
    QDir dir(raiz);
    if (!dir.exists())
        return false;

    QDirIterator it(raiz, filtros(excluirOcultos), QDirIterator::Subdirectories);
    int contador = 0;
    while (it.hasNext()) {
        if (cancelado && cancelado())
            return false;

        const QString ruta = it.next();
        salida.insert(dir.relativeFilePath(ruta), it.fileInfo());

        ++contador;
        if (progreso && total > 0 && (contador % 16 == 0))
            progreso(qMin(99, base + contador * rango / total));
    }
    return true;
}

QByteArray calcularHash(const QString &ruta, bool &correcto)
{
    correcto = false;
    QFile archivo(ruta);
    if (!archivo.open(QIODevice::ReadOnly))
        return {};

    QCryptographicHash hash(QCryptographicHash::Sha256);
    while (!archivo.atEnd()) {
        const QByteArray bloque = archivo.read(1024 * 1024);
        if (bloque.isEmpty())
            break;
        hash.addData(bloque);
    }

    if (archivo.error() != QFileDevice::NoError)
        return {};

    correcto = true;
    return hash.result();
}

} // namespace

InformeComparacion compararCarpetas(
    const QString &origen,
    const QString &destino,
    const OpcionesComparacion &opciones,
    const std::function<void(int)> &progreso,
    const std::function<bool()> &cancelado)
{
    InformeComparacion informe;

    const QDir dirOrigen(origen);
    const QDir dirDestino(destino);
    if (!dirOrigen.exists()) {
        informe.error = QCoreApplication::translate("Comparador",
                            "The origin folder does not exist or is not accessible:\n%1").arg(origen);
        return informe;
    }
    if (!dirDestino.exists()) {
        informe.error = QCoreApplication::translate("Comparador",
                            "The target folder does not exist. Is the drive connected?\n%1").arg(destino);
        return informe;
    }

    const int total = contarArchivos(origen, opciones.excluirOcultos)
                    + contarArchivos(destino, opciones.excluirOcultos);
    if (total == 0) {
        informe.error = QCoreApplication::translate("Comparador",
                            "No files were found in either the origin or the target.");
        return informe;
    }

    MapaArchivos archivosOrigen;
    MapaArchivos archivosDestino;

    if (!escanear(origen, archivosOrigen, opciones.excluirOcultos, progreso, cancelado, 0, 40, total)) {
        informe.cancelado = cancelado && cancelado();
        if (!informe.cancelado)
            informe.error = QCoreApplication::translate("Comparador", "Could not scan the origin folder.");
        return informe;
    }
    if (!escanear(destino, archivosDestino, opciones.excluirOcultos, progreso, cancelado, 40, 40, total)) {
        informe.cancelado = cancelado && cancelado();
        if (!informe.cancelado)
            informe.error = QCoreApplication::translate("Comparador", "Could not scan the target folder.");
        return informe;
    }

    informe.totalOrigen = archivosOrigen.size();
    informe.totalDestino = archivosDestino.size();
    informe.items.reserve(qMax(informe.totalOrigen, informe.totalDestino));

    int procesados = 0;
    for (auto it = archivosOrigen.cbegin(); it != archivosOrigen.cend(); ++it) {
        if (cancelado && cancelado()) {
            informe.cancelado = true;
            return informe;
        }

        const QString &relativa = it.key();
        const QFileInfo &origenInfo = it.value();

        if (progreso && (++procesados % 8 == 0))
            progreso(qMin(99, 80 + procesados * 20 / qMax(1, informe.totalOrigen)));

        const auto destinoIt = archivosDestino.constFind(relativa);
        if (destinoIt == archivosDestino.cend()) {
            informe.items.append({TipoResultado::FaltaEnDestino, relativa,
                                  QCoreApplication::translate("Comparador", "Missing in the copy (%1)").arg(tamanoLegible(origenInfo.size()))});
            ++informe.faltan;
            continue;
        }

        const QFileInfo &destinoInfo = destinoIt.value();

        if (origenInfo.size() == 0 && destinoInfo.size() == 0) {
            informe.items.append({TipoResultado::ArchivoVacio, relativa,
                                  QCoreApplication::translate("Comparador", "0 bytes in origin and target")});
            ++informe.vacios;
            continue;
        }
        if (origenInfo.size() == 0) {
            informe.items.append({TipoResultado::ArchivoVacio, relativa,
                                  QCoreApplication::translate("Comparador", "0 bytes in the origin")});
            ++informe.vacios;
            continue;
        }
        if (destinoInfo.size() == 0) {
            informe.items.append({TipoResultado::ArchivoVacio, relativa,
                                  QCoreApplication::translate("Comparador", "0 bytes in the copy (origin: %1)").arg(tamanoLegible(origenInfo.size()))});
            ++informe.vacios;
            continue;
        }
        if (origenInfo.size() != destinoInfo.size()) {
            informe.items.append({TipoResultado::TamanoDistinto, relativa,
                                  QCoreApplication::translate("Comparador", "Origin %1 · copy %2")
                                      .arg(tamanoLegible(origenInfo.size()), tamanoLegible(destinoInfo.size()))});
            ++informe.tamanos;
            continue;
        }

        if (opciones.verificarContenido) {
            bool hashOrigenOk = false;
            bool hashDestinoOk = false;
            const QByteArray h1 = calcularHash(origenInfo.absoluteFilePath(), hashOrigenOk);
            const QByteArray h2 = calcularHash(destinoInfo.absoluteFilePath(), hashDestinoOk);

            if (!hashOrigenOk || !hashDestinoOk) {
                informe.items.append({TipoResultado::ErrorLectura, relativa,
                                      QCoreApplication::translate("Comparador", "One of the two files could not be read")});
                ++informe.errores;
                continue;
            }
            if (h1 != h2) {
                informe.items.append({TipoResultado::ContenidoDistinto, relativa,
                                      QCoreApplication::translate("Comparador", "Same size (%1) but different content")
                                          .arg(tamanoLegible(origenInfo.size()))});
                ++informe.contenidos;
                continue;
            }
            informe.items.append({TipoResultado::Correcto, relativa,
                                  QCoreApplication::translate("Comparador", "Identical content (%1)").arg(tamanoLegible(origenInfo.size()))});
        } else {
            informe.items.append({TipoResultado::Correcto, relativa,
                                  QCoreApplication::translate("Comparador", "Same size (%1)").arg(tamanoLegible(origenInfo.size()))});
        }
        ++informe.correctos;
    }

    for (auto it = archivosDestino.cbegin(); it != archivosDestino.cend(); ++it) {
        if (cancelado && cancelado()) {
            informe.cancelado = true;
            return informe;
        }
        if (!archivosOrigen.contains(it.key())) {
            informe.items.append({TipoResultado::ExtraEnDestino, it.key(),
                                  QCoreApplication::translate("Comparador", "Not in the origin (%1)").arg(tamanoLegible(it.value().size()))});
            ++informe.extras;
        }
    }

    if (progreso)
        progreso(100);

    return informe;
}
