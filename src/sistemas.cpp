#include "sistemas.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocale>
#include <QProcess>
#include <QRegularExpression>
#include <QStorageInfo>
#include <QTextStream>
#include <QVariantMap>

#ifdef Q_OS_WIN
#include <windows.h>
#endif

Sistemas::Sistemas(QObject *parent)
    : QObject(parent)
{
}

Sistemas &Sistemas::instancia()
{
    static Sistemas instancia;
    return instancia;
}

QString Sistemas::directorioHome() const
{
    return QDir::homePath();
}

bool Sistemas::existeCarpeta(const QString &ruta) const
{
    const QString limpia = ruta.trimmed();
    return !limpia.isEmpty() && QFileInfo(limpia).isDir();
}

QUrl Sistemas::rutaAUrl(const QString &ruta) const
{
    return QUrl::fromLocalFile(ruta.trimmed());
}

#ifndef Q_OS_WIN

// /proc/mounts codifica los espacios como \040. Esta función los decodifica.
static QString desescapar(QStringView valor)
{
    QString salida;
    salida.reserve(valor.size());
    for (int i = 0; i < valor.size(); ++i) {
        if (valor.at(i) == QLatin1Char('\\') && i + 3 < valor.size()) {
            bool ok = false;
            const int codigo = QStringView(valor).mid(i + 1, 3).toInt(&ok, 8);
            if (ok && codigo > 0 && codigo < 256) {
                salida.append(QChar(codigo));
                i += 3;
                continue;
            }
        }
        salida.append(valor.at(i));
    }
    return salida;
}

namespace {

// Recorre el árbol de lsblk y añade los dispositivos extraíbles con sistema de
// archivos, estén montados o no. `padreExtraible` propaga la condición de la
// unidad física a sus particiones.
void recogerExtraibles(const QJsonObject &nodo, QVariantList &resultado,
                       QStringList &puntosVistos, bool padreExtraible)
{
    const QString tipo = nodo.value(QStringLiteral("type")).toString();
    const bool removible = nodo.value(QStringLiteral("rm")).toBool();
    const QString transporte = nodo.value(QStringLiteral("tran")).toString();
    const bool extraible = padreExtraible || removible
            || transporte == QLatin1String("usb");

    const QJsonArray hijos = nodo.value(QStringLiteral("children")).toArray();
    for (const QJsonValue &hijo : hijos)
        recogerExtraibles(hijo.toObject(), resultado, puntosVistos, extraible);

    const QString nombre = nodo.value(QStringLiteral("name")).toString();
    const QString sistemaArchivos = nodo.value(QStringLiteral("fstype")).toString();
    if (!extraible || nombre.isEmpty())
        return;
    if (tipo == QLatin1String("loop") || tipo == QLatin1String("rom"))
        return;
    if (sistemaArchivos.isEmpty() || sistemaArchivos == QLatin1String("swap"))
        return;

    const QString punto = nodo.value(QStringLiteral("mountpoint")).toString();
    const bool montado = punto.startsWith(QLatin1Char('/'));
    if (montado && puntosVistos.contains(punto))
        return;

    QString etiqueta = nodo.value(QStringLiteral("label")).toString();
    if (etiqueta.isEmpty())
        etiqueta = nombre;
    const QString tamano = nodo.value(QStringLiteral("size")).toString();

    QString texto = etiqueta;
    if (!tamano.isEmpty())
        texto += QStringLiteral(" · %1").arg(tamano);
    if (montado) {
        texto += QStringLiteral(" · %1").arg(punto);
        puntosVistos.append(punto);
    } else {
        texto += QStringLiteral(" · ") + QCoreApplication::translate("Sistemas", "not mounted");
    }

    QVariantMap entrada;
    entrada.insert(QStringLiteral("texto"), texto);
    entrada.insert(QStringLiteral("ruta"), montado ? punto : QString());
    entrada.insert(QStringLiteral("dispositivo"), QStringLiteral("/dev/") + nombre);
    entrada.insert(QStringLiteral("montado"), montado);
    resultado.append(entrada);
}

} // namespace

QVariantList Sistemas::unidadesRemovibles() const
{
    QVariantList resultado;
    QStringList puntosVistos;

    // 1) Dispositivos extraíbles detectados por lsblk (montados o no).
    QProcess lsblk;
    lsblk.start(QStringLiteral("lsblk"),
                {QStringLiteral("-J"), QStringLiteral("-o"),
                 QStringLiteral("NAME,LABEL,SIZE,RM,TYPE,MOUNTPOINT,FSTYPE,TRAN")});
    if (lsblk.waitForFinished(4000)) {
        const QJsonDocument doc = QJsonDocument::fromJson(lsblk.readAllStandardOutput());
        const QJsonArray dispositivos =
                doc.object().value(QStringLiteral("blockdevices")).toArray();
        for (const QJsonValue &valor : dispositivos)
            recogerExtraibles(valor.toObject(), resultado, puntosVistos, false);
    }

    // 2) Cualquier otro montaje bajo /media, /run/media o /mnt (red, manual…).
    QFile montajes(QStringLiteral("/proc/mounts"));
    if (!montajes.open(QIODevice::ReadOnly | QIODevice::Text))
        return resultado;

    const QRegularExpression prefijo(QStringLiteral("^(/media/|/run/media/|/mnt/)"));
    const QStringList sistemasIgnorados {
        QStringLiteral("squashfs"), QStringLiteral("overlay"), QStringLiteral("proc"),
        QStringLiteral("sysfs"), QStringLiteral("tmpfs"), QStringLiteral("devtmpfs")
    };

    QTextStream flujo(&montajes);
    while (!flujo.atEnd()) {
        const QStringList partes = flujo.readLine().split(QLatin1Char(' '), Qt::SkipEmptyParts);
        if (partes.size() < 3)
            continue;

        const QString punto = desescapar(QStringView(partes.at(1)));
        if (!prefijo.match(punto).hasMatch())
            continue;
        if (sistemasIgnorados.contains(partes.at(2)))
            continue;
        if (puntosVistos.contains(punto))
            continue;

        const QFileInfo info(punto);
        if (!info.isDir() || !info.isWritable())
            continue;

        puntosVistos.append(punto);
        QVariantMap entrada;
        entrada.insert(QStringLiteral("texto"), punto);
        entrada.insert(QStringLiteral("ruta"), punto);
        entrada.insert(QStringLiteral("dispositivo"), QString());
        entrada.insert(QStringLiteral("montado"), true);
        resultado.append(entrada);
    }

    return resultado;
}

#else // Q_OS_WIN

static QString tamanoUnidad(qint64 bytes)
{
    if (bytes >= 1024LL * 1024 * 1024)
        return QStringLiteral("%1 GB").arg(QLocale::c().toString(
            double(bytes) / (1024.0 * 1024 * 1024), 'f', 1));
    if (bytes >= 1024 * 1024)
        return QStringLiteral("%1 MB").arg(QLocale::c().toString(
            double(bytes) / (1024 * 1024), 'f', 0));
    return {};
}

QVariantList Sistemas::unidadesRemovibles() const
{
    QVariantList resultado;
    QStringList vistas;

    // En Windows las unidades extraíbles ya están montadas y asignadas a una
    // letra. QStorageInfo las enumera y GetDriveTypeW filtra las removibles
    // (USB, tarjetas SD, etc.), excluyendo discos fijos y de red.
    for (const QStorageInfo &volumen : QStorageInfo::mountedVolumes()) {
        const QString ruta = QDir::toNativeSeparators(volumen.rootPath());
        if (ruta.isEmpty() || vistas.contains(ruta))
            continue;
        if (ruta.size() < 3 || ruta.at(1) != QLatin1Char(':'))
            continue;

        const UINT tipo = GetDriveTypeW(reinterpret_cast<const wchar_t *>(ruta.utf16()));
        if (tipo != DRIVE_REMOVABLE)
            continue;

        QString etiqueta = volumen.name();
        if (etiqueta.isEmpty())
            etiqueta = ruta;
        QString texto = etiqueta + QStringLiteral(" · ") + ruta;
        const QString tamano = tamanoUnidad(volumen.bytesTotal());
        if (!tamano.isEmpty())
            texto += QStringLiteral(" · ") + tamano;

        vistas.append(ruta);
        QVariantMap entrada;
        entrada.insert(QStringLiteral("texto"), texto);
        entrada.insert(QStringLiteral("ruta"), ruta);
        entrada.insert(QStringLiteral("dispositivo"), QString());
        entrada.insert(QStringLiteral("montado"), true);
        resultado.append(entrada);
    }
    return resultado;
}

#endif // Q_OS_WIN

QVariantList Sistemas::carpetasNube() const
{
    const QString home = QDir::homePath();
    const QStringList candidatas {
        home + QStringLiteral("/Google Drive"),
        home + QStringLiteral("/GoogleDrive"),
        home + QStringLiteral("/Mi unidad"),
        home + QStringLiteral("/Drive"),
        home + QStringLiteral("/OneDrive"),
        home + QStringLiteral("/OneDrive - Personal"),
        home + QStringLiteral("/onedrive"),
        home + QStringLiteral("/Dropbox")
    };

    QVariantList resultado;
    QStringList vistas;
    for (const QString &candidata : candidatas) {
        const QFileInfo info(candidata);
        if (!info.isDir() || vistas.contains(candidata))
            continue;

        vistas.append(candidata);
        QVariantMap entrada;
        entrada.insert(QStringLiteral("texto"), candidata);
        entrada.insert(QStringLiteral("ruta"), candidata);
        entrada.insert(QStringLiteral("dispositivo"), QString());
        entrada.insert(QStringLiteral("montado"), true);
        resultado.append(entrada);
    }
    return resultado;
}

QString Sistemas::montarUnidad(const QString &dispositivo) const
{
#ifdef Q_OS_WIN
    Q_UNUSED(dispositivo);
    // Windows monta automáticamente las unidades extraíbles al asignarles letra.
    return {};
#else
    if (!dispositivo.startsWith(QStringLiteral("/dev/")))
        return {};

    QProcess proc;
    proc.start(QStringLiteral("udisksctl"),
               {QStringLiteral("mount"), QStringLiteral("-b"), dispositivo});
    if (!proc.waitForFinished(20000)) {
        proc.kill();
        return {};
    }

    // Salida típica: "Mounted /dev/sdb1 at /run/media/usuario/ETIQUETA."
    const QString salida = QString::fromUtf8(proc.readAllStandardOutput());
    const int pos = salida.indexOf(QStringLiteral(" at "));
    if (pos < 0)
        return {};

    QString punto = salida.mid(pos + 4).trimmed();
    while (punto.endsWith(QLatin1Char('.')) || punto.endsWith(QLatin1Char('\n')))
        punto.chop(1);

    const QFileInfo info(punto);
    return info.isDir() ? punto : QString();
#endif
}
