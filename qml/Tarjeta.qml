import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Dialogs.quickimpl as Dialogs
import VerificadorCopias

Rectangle {
    id: tarjeta

    property string titulo: "Carpeta ↔ Carpeta"
    property string descripcion: ""
    property string acento: "#2563eb"
    property string emoji: "📁"
    property int modo: 1
    readonly property bool esWindows: Qt.platform.os === "windows"
    property alias verificador: ver
    property var modeloDestinos: []

    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.minimumWidth: 330
    Layout.preferredHeight: 690

    radius: 16
    color: "#ffffff"
    border.color: "#dbe3ee"
    border.width: 1

    Verificador { id: ver }

    Dialogs.FolderDialog {
        id: dlgOrigen
        title: "Carpeta de origen"
        onAccepted: ver.origen = aRuta(dlgOrigen.selectedFolder)
    }

    Dialogs.FolderDialog {
        id: dlgDestino
        title: "Carpeta de destino"
        onAccepted: ver.destino = aRuta(dlgDestino.selectedFolder)
    }

    Dialogs.FolderDialog {
        id: dlgCarpetaInforme
        title: "Carpeta donde guardar el informe"
        onAccepted: campoInforme.texto = aRuta(dlgCarpetaInforme.selectedFolder) + "/informe.txt"
    }

    Dialogs.FolderDialog {
        id: dlgCarpetaDetalle
        title: "Carpeta donde guardar la lista"
        onAccepted: campoDetalle.texto = aRuta(dlgCarpetaDetalle.selectedFolder) + "/detalle.txt"
    }

    Dialog {
        id: dlgInforme
        title: "Guardar informe de verificación"
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel
        anchors.centerIn: parent
        width: Math.min(520, tarjeta.width - 36)

        contentItem: ColumnLayout {
            spacing: 8
            Text {
                Layout.fillWidth: true
                text: "Ruta del archivo .txt:"
                font.pixelSize: 11
                color: "#475569"
            }
            Campo {
                id: campoInforme
                Layout.fillWidth: true
                texto: "informe.txt"
                placeholder: esWindows ? "C:\\Users\\usuario\\informe.txt" : "/home/usuario/informe.txt"
                onElegir: dlgCarpetaInforme.open()
            }
        }

        onAccepted: {
            var destino = campoInforme.texto.trim()
            if (destino.length === 0)
                return
            if (!destino.endsWith(".txt"))
                destino += ".txt"
            aviso.texto = ver.exportarInforme(destino)
                    ? "Informe guardado correctamente"
                    : "No se pudo guardar el informe"
            aviso.visible = true
        }
    }

    Dialog {
        id: dlgExportarDetalle
        title: "Guardar lista filtrada"
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel
        anchors.centerIn: parent
        width: Math.min(520, tarjeta.width - 36)

        contentItem: ColumnLayout {
            spacing: 8
            Text {
                Layout.fillWidth: true
                text: "Ruta del archivo .txt:"
                font.pixelSize: 11
                color: "#475569"
            }
            Campo {
                id: campoDetalle
                Layout.fillWidth: true
                texto: "detalle.txt"
                placeholder: esWindows ? "C:\\Users\\usuario\\detalle.txt" : "/home/usuario/detalle.txt"
                onElegir: dlgCarpetaDetalle.open()
            }
        }

        onAccepted: {
            var destino = campoDetalle.texto.trim()
            if (destino.length === 0)
                return
            if (!destino.endsWith(".txt"))
                destino += ".txt"
            aviso.texto = ver.exportarTipo(destino, ventanaDetalle.tipoFiltro)
                    ? "Lista guardada correctamente"
                    : "No se pudo guardar la lista"
            aviso.visible = true
        }
    }

    // Ventana independiente con la lista de archivos de un solo grupo.
    Window {
        id: ventanaDetalle
        width: 680
        height: 520
        minimumWidth: 420
        minimumHeight: 300
        color: "#eef2f7"

        // Paleta clara propia: es una ventana independiente y no hereda la del
        // ApplicationWindow. Evita que sus controles sigan el tema del sistema.
        palette.window: "#eef2f7"
        palette.windowText: "#0f172a"
        palette.base: "#ffffff"
        palette.text: "#0f172a"
        palette.button: "#e2e8f0"
        palette.buttonText: "#334155"
        palette.highlight: "#2563eb"
        palette.highlightedText: "#ffffff"

        property int tipoFiltro: 0
        property var elementos: []

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    Layout.fillWidth: true
                    text: ventanaDetalle.title
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                    elide: Text.ElideRight
                }

                Boton {
                    text: "Guardar .txt"
                    colorFondo: "#f1f5f9"
                    colorTexto: "#475569"
                    enabled: ventanaDetalle.elementos.length > 0
                    onClicked: dlgExportarDetalle.open()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                color: "#ffffff"
                border.color: "#e2e8f0"
                border.width: 1
                clip: true

                ListView {
                    id: vistaDetalle
                    anchors.fill: parent
                    anchors.margins: 4
                    clip: true
                    model: ventanaDetalle.elementos
                    spacing: 2
                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                    delegate: Item {
                        width: vistaDetalle.width
                        height: 40

                        Rectangle {
                            anchors.fill: parent
                            radius: 5
                            color: index % 2 === 0 ? "#ffffff" : "#f8fafc"
                        }
                        Rectangle {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            width: 3
                            radius: 2
                            color: modelData.color
                        }
                        Text {
                            id: iconoDetalle
                            anchors.left: parent.left
                            anchors.leftMargin: 11
                            anchors.verticalCenter: parent.verticalCenter
                            width: 16
                            text: modelData.icono
                            color: modelData.color
                            font.pixelSize: 13
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                        }
                        Column {
                            anchors.left: iconoDetalle.right
                            anchors.leftMargin: 6
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1
                            Text {
                                width: parent.width
                                text: modelData.ruta
                                font.pixelSize: 10
                                color: "#0f172a"
                                elide: Text.ElideMiddle
                            }
                            Text {
                                width: parent.width
                                text: modelData.detalle
                                font.pixelSize: 9
                                color: "#64748b"
                                elide: Text.ElideRight
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: vistaDetalle.count === 0
                        text: "No hay archivos en este grupo"
                        color: "#94a3b8"
                        font.pixelSize: 11
                    }
                }
            }
        }
    }

    function aRuta(url) {
        var s = String(url)
        if (s.indexOf("file://") === 0)
            s = s.substring(7)
        // En Windows, file:///C:/... deja una barra inicial antes de la letra.
        if (/^\/[A-Za-z]:\//.test(s))
            s = s.substring(1)
        return decodeURIComponent(s)
    }

    function actualizarDestinos() {
        modeloDestinos = (tarjeta.modo === 2)
                ? Sistemas.unidadesRemovibles()
                : Sistemas.carpetasNube()
        for (var i = 0; i < modeloDestinos.length; ++i) {
            if (modeloDestinos[i].ruta) {
                ver.destino = modeloDestinos[i].ruta
                break
            }
        }
    }

    function seleccionarDestino(indice) {
        if (indice < 0 || indice >= modeloDestinos.length)
            return
        var item = modeloDestinos[indice]
        if (item.ruta) {
            ver.destino = item.ruta
            return
        }
        if (item.dispositivo) {
            var punto = Sistemas.montarUnidad(item.dispositivo)
            if (punto) {
                ver.destino = punto
                actualizarDestinos()
                aviso.texto = "Unidad montada en " + punto
            } else {
                aviso.texto = "No se pudo montar " + item.dispositivo
            }
            aviso.visible = true
        }
    }

    function abrirDetalle(tipo, nombre) {
        ventanaDetalle.tipoFiltro = tipo
        ventanaDetalle.elementos = ver.itemsDeTipo(tipo)
        ventanaDetalle.title = "Detalle · " + nombre + " (" + ventanaDetalle.elementos.length + ")"
        ventanaDetalle.show()
        ventanaDetalle.raise()
        ventanaDetalle.requestActivate()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 10

        // Cabecera de la tarjeta
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 44
                Layout.preferredHeight: 44
                radius: 12
                color: tarjeta.acento
                Text {
                    anchors.centerIn: parent
                    text: tarjeta.emoji
                    font.pixelSize: 21
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    Layout.fillWidth: true
                    text: tarjeta.titulo
                    font.pixelSize: 15
                    font.bold: true
                    color: "#0f172a"
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: tarjeta.descripcion
                    font.pixelSize: 10
                    color: "#64748b"
                    wrapMode: Text.WordWrap
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#e2e8f0"
        }

        Text {
            text: "ORIGEN"
            font.pixelSize: 10
            font.bold: true
            color: tarjeta.acento
        }

        Campo {
            placeholder: esWindows ? "C:\\Users\\usuario\\Documentos…" : "/home/usuario/Documentos…"
            texto: ver.origen
            onTextoChanged: ver.origen = texto
            onElegir: dlgOrigen.open()
        }

        Text {
            text: tarjeta.modo === 1 ? "DESTINO" : (tarjeta.modo === 2 ? "DESTINO (UNIDAD DETECTADA)" : "DESTINO (CARPETA DE SINCRONIZACIÓN)")
            font.pixelSize: 10
            font.bold: true
            color: tarjeta.acento
        }

        // Destino: campo libre en el modo 1, lista de unidades/nube en los otros
        Campo {
            visible: tarjeta.modo === 1
            Layout.fillWidth: true
            placeholder: esWindows ? "E:\\Respaldo…" : "/media/usb/Respaldo…"
            texto: ver.destino
            onTextoChanged: ver.destino = texto
            onElegir: dlgDestino.open()
        }

        RowLayout {
            visible: tarjeta.modo !== 1
            Layout.fillWidth: true
            spacing: 8

            ComboBox {
                id: comboDestino
                Layout.fillWidth: true
                implicitHeight: 36
                font.pixelSize: 12
                model: tarjeta.modeloDestinos
                textRole: "texto"
                valueRole: "ruta"
                onActivated: tarjeta.seleccionarDestino(comboDestino.currentIndex)
                Component.onCompleted: actualizarDestinos()
            }

            Boton {
                text: "↻"
                Layout.preferredWidth: 42
                colorFondo: "#e2e8f0"
                colorTexto: "#334155"
                onClicked: actualizarDestinos()
                ToolTip.visible: hovered
                ToolTip.text: "Volver a detectar"
            }

            Boton {
                text: "…"
                Layout.preferredWidth: 42
                colorFondo: "#e2e8f0"
                colorTexto: "#334155"
                onClicked: dlgDestino.open()
                ToolTip.visible: hovered
                ToolTip.text: "Elegir carpeta manualmente"
            }
        }

        Text {
            visible: tarjeta.modo !== 1 && comboDestino.count === 0
            Layout.fillWidth: true
            text: tarjeta.modo === 2
                    ? "No se detectaron unidades extraíbles. Usa «…» para elegir la carpeta."
                    : "No se detectaron carpetas de nube. Usa «…» para elegir la carpeta."
            font.pixelSize: 10
            color: "#ea580c"
            wrapMode: Text.WordWrap
        }

        Text {
            visible: tarjeta.modo === 3
            Layout.fillWidth: true
            text: "Compara contra la carpeta local que sincroniza Google Drive u OneDrive. Espera a que termine de sincronizar antes de verificar."
            font.pixelSize: 9
            color: "#94a3b8"
            wrapMode: Text.WordWrap
        }

        CheckBox {
            id: chkHash
            Layout.fillWidth: true
            text: "Verificar contenido (SHA-256, más lento)"
            checked: ver.verificarContenido
            onToggled: ver.verificarContenido = checked
            font.pixelSize: 11
            indicator.width: 16
            indicator.height: 16
        }

        CheckBox {
            id: chkOcultos
            visible: tarjeta.modo === 2
            Layout.fillWidth: true
            text: esWindows ? "Excluir archivos ocultos del sistema"
                            : "Excluir archivos ocultos (empiezan por «.»)"
            checked: ver.excluirOcultos
            onToggled: ver.excluirOcultos = checked
            font.pixelSize: 11
            indicator.width: 16
            indicator.height: 16
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Boton {
                id: botonVerificar
                Layout.fillWidth: true
                text: ver.ocupado ? "Cancelar verificación" : "Verificar copia"
                colorFondo: ver.ocupado ? "#64748b" : tarjeta.acento
                enabled: ver.ocupado || (ver.origen.trim().length > 0 && ver.destino.trim().length > 0)
                onClicked: ver.ocupado ? ver.cancelar() : ver.verificar()
            }

            Boton {
                text: "Limpiar"
                colorFondo: "#f1f5f9"
                colorTexto: "#475569"
                onClicked: ver.limpiar()
            }
        }

        // Progreso
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            visible: ver.ocupado || ver.progreso > 0

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: ver.estado
                    font.pixelSize: 10
                    color: "#475569"
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    text: ver.progreso + "%"
                    font.pixelSize: 10
                    font.bold: true
                    color: tarjeta.acento
                }
            }
            ProgressBar {
                Layout.fillWidth: true
                value: ver.progreso / 100
            }
        }

        // Resumen
        GridLayout {
            Layout.fillWidth: true
            columns: 3
            rowSpacing: 6
            columnSpacing: 6

            Chip { etiqueta: "Correctos"; numero: ver.correctos; acento: "#16a34a"; onPulsado: abrirDetalle(0, "Correctos") }
            Chip { etiqueta: "Faltan"; numero: ver.faltan; acento: "#dc2626"; onPulsado: abrirDetalle(1, "Faltan en destino") }
            Chip { etiqueta: "Solo destino"; numero: ver.extras; acento: "#ea580c"; onPulsado: abrirDetalle(2, "Solo en destino") }
            Chip { etiqueta: "Tamaño"; numero: ver.tamanos; acento: "#dc2626"; onPulsado: abrirDetalle(3, "Tamaño distinto") }
            Chip { etiqueta: "Vacíos"; numero: ver.vacios; acento: "#ea580c"; onPulsado: abrirDetalle(4, "Archivos vacíos") }
            Chip { etiqueta: "Contenido"; numero: ver.contenidos; acento: "#dc2626"; onPulsado: abrirDetalle(5, "Contenido distinto") }
        }

        // Lista de resultados
        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            CheckBox {
                text: "Solo incidencias"
                checked: ver.soloProblemas
                onToggled: ver.soloProblemas = checked
                font.pixelSize: 10
                indicator.width: 15
                indicator.height: 15
            }
            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                text: vista.count + " / " + ver.resultados.total
                font.pixelSize: 10
                color: "#94a3b8"
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 120
            radius: 8
            color: "#f8fafc"
            border.color: "#e2e8f0"
            border.width: 1
            clip: true

            ListView {
                id: vista
                anchors.fill: parent
                anchors.margins: 4
                clip: true
                model: ver.resultados
                spacing: 3
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                delegate: Item {
                    width: vista.width
                    height: 44

                    Rectangle {
                        anchors.fill: parent
                        radius: 5
                        color: index % 2 === 0 ? "#ffffff" : "#f8fafc"
                    }
                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: 3
                        radius: 2
                        color: colorResultado
                    }
                    Text {
                        id: icono
                        anchors.left: parent.left
                        anchors.leftMargin: 11
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        text: iconoResultado
                        color: colorResultado
                        font.pixelSize: 13
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                    }
                    Column {
                        anchors.left: icono.right
                        anchors.leftMargin: 6
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1
                        Text {
                            width: parent.width
                            text: ruta
                            font.pixelSize: 10
                            color: "#0f172a"
                            elide: Text.ElideMiddle
                        }
                        Text {
                            width: parent.width
                            text: textoTipo + " · " + detalle
                            font.pixelSize: 9
                            color: "#64748b"
                            elide: Text.ElideRight
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: vista.count === 0
                    text: ver.ocupado ? "Analizando archivos…"
                          : ver.ultimoError.length > 0 ? ver.ultimoError
                          : "Pulsa «Verificar copia» para comenzar"
                    color: "#94a3b8"
                    font.pixelSize: 11
                    width: parent.width - 24
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }
            }
        }

        Boton {
            Layout.fillWidth: true
            text: "Guardar informe (.txt)"
            colorFondo: "#f1f5f9"
            colorTexto: "#475569"
            enabled: ver.resultados.total > 0
            onClicked: dlgInforme.open()
        }
    }

    Rectangle {
        id: aviso
        property string texto: ""
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        width: Math.min(parent.width - 36, 280)
        height: 34
        radius: 8
        color: "#0f172a"
        opacity: 0.95
        visible: false
        Text {
            anchors.centerIn: parent
            text: aviso.texto
            color: "#ffffff"
            font.pixelSize: 10
        }
        Timer {
            interval: 2200
            running: aviso.visible
            onTriggered: aviso.visible = false
        }
    }
}
