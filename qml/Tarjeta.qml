import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Dialogs.quickimpl as Dialogs
import VerificadorCopias

Rectangle {
    id: tarjeta

    property string titulo: qsTr("Folder ↔ Folder")
    property string descripcion: ""
    property string acento: "#2563eb"
    property string emoji: "📁"
    property int modo: 1
    readonly property bool esWindows: Qt.platform.os === "windows"
    property alias verificador: ver
    property var modeloDestinos: []

    // Se recuerda la carpeta elegida para cada tipo de destino al cambiar de
    // selector, sin mezclar una ruta local con la raíz de un USB o de la nube.
    property string destinoManual: ""
    property string destinoUsb: ""
    property string destinoNube: ""
    property bool cargandoModo: false

    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.minimumHeight: 560

    radius: 16
    color: "#ffffff"
    border.color: "#dbe3ee"
    border.width: 1

    Verificador { id: ver }

    Dialogs.FolderDialog {
        id: dlgOrigen
        title: qsTr("Origin folder")
        onAccepted: ver.origen = aRuta(dlgOrigen.selectedFolder)
    }

    Dialogs.FolderDialog {
        id: dlgDestino
        title: qsTr("Target folder")
        onAccepted: ver.destino = aRuta(dlgDestino.selectedFolder)
    }

    Dialogs.FolderDialog {
        id: dlgCarpetaInforme
        title: qsTr("Folder to save the report")
        onAccepted: campoInforme.texto = aRuta(dlgCarpetaInforme.selectedFolder) + "/report.txt"
    }

    Dialogs.FolderDialog {
        id: dlgCarpetaDetalle
        title: qsTr("Folder to save the list")
        onAccepted: campoDetalle.texto = aRuta(dlgCarpetaDetalle.selectedFolder) + "/detail.txt"
    }

    Dialog {
        id: dlgInforme
        title: qsTr("Save verification report")
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel
        anchors.centerIn: parent
        width: Math.min(520, tarjeta.width - 36)

        contentItem: ColumnLayout {
            spacing: 8
            Text {
                Layout.fillWidth: true
                text: qsTr("Path to the .txt file:")
                font.pixelSize: 11
                color: "#475569"
            }
            Campo {
                id: campoInforme
                Layout.fillWidth: true
                texto: "report.txt"
                placeholder: esWindows ? "C:\\Users\\user\\report.txt" : "/home/user/report.txt"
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
                    ? qsTr("Report saved successfully")
                    : qsTr("Could not save the report")
            aviso.visible = true
        }
    }

    Dialog {
        id: dlgExportarDetalle
        title: qsTr("Save filtered list")
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel
        anchors.centerIn: parent
        width: Math.min(520, tarjeta.width - 36)

        contentItem: ColumnLayout {
            spacing: 8
            Text {
                Layout.fillWidth: true
                text: qsTr("Path to the .txt file:")
                font.pixelSize: 11
                color: "#475569"
            }
            Campo {
                id: campoDetalle
                Layout.fillWidth: true
                texto: "detail.txt"
                placeholder: esWindows ? "C:\\Users\\user\\detail.txt" : "/home/user/detail.txt"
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
                    ? qsTr("List saved successfully")
                    : qsTr("Could not save the list")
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
                    text: qsTr("Save .txt")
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
                        text: qsTr("No files in this group")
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

    function normalizarRuta(ruta) {
        return String(ruta || "").replace(/\\/g, "/").replace(/[\\/]+$/, "")
    }

    function guardarDestino(ruta) {
        if (cargandoModo)
            return
        if (tarjeta.modo === 1)
            destinoManual = ruta
        else if (tarjeta.modo === 2)
            destinoUsb = ruta
        else
            destinoNube = ruta
    }

    // Cambia el tipo de destino y recupera la carpeta que se había elegido
    // para ese tipo, o detecta la unidad/carpeta de nube si aún no hay ninguna.
    function cambiarModo(nuevo) {
        if (nuevo < 1 || nuevo > 3 || nuevo === tarjeta.modo)
            return
        var guardado = (nuevo === 1) ? destinoManual
                     : (nuevo === 2 ? destinoUsb : destinoNube)
        cargandoModo = true
        tarjeta.modo = nuevo
        comboTipoDestino.currentIndex = nuevo - 1
        ver.destino = guardado
        if (nuevo !== 1)
            actualizarDestinos()
        cargandoModo = false
        guardarDestino(ver.destino)
        sincronizarCombo()
    }

    // Marca en el selector la unidad que contiene la carpeta elegida, aunque
    // esta sea una subcarpeta (por ejemplo /run/media/usb/Proyecto).
    function sincronizarCombo() {
        var destino = normalizarRuta(ver.destino)
        for (var i = 0; i < modeloDestinos.length; ++i) {
            var ruta = normalizarRuta(modeloDestinos[i].ruta)
            if (ruta && (destino === ruta || destino.indexOf(ruta + "/") === 0)) {
                comboDestino.currentIndex = i
                return
            }
        }
        comboDestino.currentIndex = -1
    }

    function actualizarDestinos() {
        modeloDestinos = (tarjeta.modo === 2)
                ? Sistemas.unidadesRemovibles()
                : Sistemas.carpetasNube()
        // Si el usuario ya eligió una carpeta concreta y sigue existiendo,
        // no la sobrescribimos con la raíz de la unidad al refrescar o montar.
        if (Sistemas.existeCarpeta(ver.destino)) {
            sincronizarCombo()
            return
        }
        for (var i = 0; i < modeloDestinos.length; ++i) {
            if (modeloDestinos[i].ruta) {
                ver.destino = modeloDestinos[i].ruta
                sincronizarCombo()
                return
            }
        }
        comboDestino.currentIndex = -1
    }

    function seleccionarDestino(indice) {
        if (indice < 0 || indice >= modeloDestinos.length)
            return
        var item = modeloDestinos[indice]
        if (item.ruta) {
            ver.destino = item.ruta
            sincronizarCombo()
            return
        }
        if (item.dispositivo) {
            var punto = Sistemas.montarUnidad(item.dispositivo)
            if (punto) {
                ver.destino = punto
                actualizarDestinos()
                aviso.texto = qsTr("Drive mounted. Choose the folder to check with «…».")
            } else {
                aviso.texto = qsTr("Could not mount ") + item.dispositivo
            }
            aviso.visible = true
        }
    }

    // Abre el selector de carpetas empezando en la unidad/carpeta actual para
    // poder elegir directamente una subcarpeta del USB sin volver a buscarla.
    function abrirDestino() {
        var inicial = ver.destino.trim()
        if (!Sistemas.existeCarpeta(inicial)) {
            var indice = comboDestino.currentIndex
            if (indice >= 0 && indice < modeloDestinos.length)
                inicial = String(modeloDestinos[indice].ruta || "")
        }
        if (!Sistemas.existeCarpeta(inicial))
            inicial = Sistemas.directorioHome()
        dlgDestino.currentFolder = Sistemas.rutaAUrl(inicial)
        dlgDestino.open()
    }

    function abrirOrigen() {
        var inicial = ver.origen.trim()
        if (!Sistemas.existeCarpeta(inicial))
            inicial = Sistemas.directorioHome()
        dlgOrigen.currentFolder = Sistemas.rutaAUrl(inicial)
        dlgOrigen.open()
    }

    Connections {
        target: ver
        function onDestinoChanged() {
            guardarDestino(ver.destino)
            sincronizarCombo()
        }
    }

    function abrirDetalle(tipo, nombre) {
        ventanaDetalle.tipoFiltro = tipo
        ventanaDetalle.elementos = ver.itemsDeTipo(tipo)
        ventanaDetalle.title = qsTr("Detail · %1 (%2)").arg(nombre).arg(ventanaDetalle.elementos.length)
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
            text: qsTr("1 · SOURCE")
            font.pixelSize: 10
            font.bold: true
            color: tarjeta.acento
        }

        ComboBox {
            id: comboFuente
            Layout.fillWidth: true
            implicitHeight: 36
            font.pixelSize: 12
            model: [qsTr("Local PC folder")]
            currentIndex: 0
        }

        Campo {
            placeholder: esWindows ? "C:\\Users\\user\\Documents…" : "/home/user/Documents…"
            texto: ver.origen
            onTextoChanged: ver.origen = texto
            onElegir: abrirOrigen()
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#e2e8f0"
        }

        Text {
            Layout.fillWidth: true
            text: qsTr("2 · DESTINATION (FOLDER, USB / EXTERNAL DRIVE, GOOGLE DRIVE / ONEDRIVE)")
            font.pixelSize: 10
            font.bold: true
            color: tarjeta.acento
            wrapMode: Text.WordWrap
        }

        ComboBox {
            id: comboTipoDestino
            Layout.fillWidth: true
            implicitHeight: 36
            font.pixelSize: 12
            model: [qsTr("Folder"), qsTr("USB / external drive"), qsTr("Google Drive / OneDrive")]
            currentIndex: tarjeta.modo - 1
            onActivated: tarjeta.cambiarModo(currentIndex + 1)
        }

        // Unidades extraíbles / carpetas de nube detectadas (modos 2 y 3).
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
                Component.onCompleted: {
                    if (tarjeta.modo !== 1)
                        actualizarDestinos()
                }
            }

            Boton {
                text: "↻"
                Layout.preferredWidth: 42
                colorFondo: "#e2e8f0"
                colorTexto: "#334155"
                onClicked: actualizarDestinos()
                ToolTip.visible: hovered
                ToolTip.text: qsTr("Detect again (keeps the chosen folder)")
            }
        }

        Text {
            visible: tarjeta.modo !== 1
            Layout.fillWidth: true
            text: qsTr("Folder to check (you can pick a subfolder of the drive)")
            font.pixelSize: 9
            color: "#64748b"
            wrapMode: Text.WordWrap
        }

        // Ruta editable del destino en todos los modos: permite ver y elegir
        // una carpeta concreta dentro del USB, no solo la raíz de la unidad.
        Campo {
            Layout.fillWidth: true
            placeholder: tarjeta.modo === 1
                    ? (esWindows ? "E:\\Backup…" : "/media/usb/Backup…")
                    : (tarjeta.modo === 2
                       ? (esWindows ? "E:\\USBFolder…" : "/run/media/usb/Folder…")
                       : (esWindows ? "C:\\Users\\user\\OneDrive…" : "/home/user/OneDrive…"))
            texto: ver.destino
            onTextoChanged: ver.destino = texto
            onElegir: abrirDestino()
        }

        Text {
            visible: tarjeta.modo !== 1 && comboDestino.count === 0
            Layout.fillWidth: true
            text: tarjeta.modo === 2
                    ? qsTr("No removable drives were detected. Use «…» to choose the folder on the disk.")
                    : qsTr("No cloud folders were detected. Use «…» to choose the folder.")
            font.pixelSize: 10
            color: "#ea580c"
            wrapMode: Text.WordWrap
        }

        Text {
            visible: tarjeta.modo === 3
            Layout.fillWidth: true
            text: qsTr("Compares against the local folder synced by Google Drive or OneDrive. Wait until syncing finishes before verifying.")
            font.pixelSize: 9
            color: "#94a3b8"
            wrapMode: Text.WordWrap
        }

        CheckBox {
            id: chkHash
            Layout.fillWidth: true
            text: qsTr("Verify content (SHA-256, slower)")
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
            text: esWindows ? qsTr("Exclude hidden system files")
                            : qsTr("Exclude hidden files (starting with «.»)")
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
                Layout.preferredWidth: 180
                text: ver.ocupado ? qsTr("Cancel verification") : qsTr("Verify copy")
                colorFondo: ver.ocupado ? "#64748b" : tarjeta.acento
                enabled: ver.ocupado || (ver.origen.trim().length > 0 && ver.destino.trim().length > 0)
                onClicked: ver.ocupado ? ver.cancelar() : ver.verificar()
            }

            Boton {
                text: qsTr("Clear")
                colorFondo: "#f1f5f9"
                colorTexto: "#475569"
                onClicked: ver.limpiar()
            }

            Item { Layout.fillWidth: true }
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

            Chip { etiqueta: qsTr("OK"); numero: ver.correctos; acento: "#16a34a"; onPulsado: abrirDetalle(0, qsTr("OK")) }
            Chip { etiqueta: qsTr("Missing"); numero: ver.faltan; acento: "#dc2626"; onPulsado: abrirDetalle(1, qsTr("Missing in target")) }
            Chip { etiqueta: qsTr("Only target"); numero: ver.extras; acento: "#ea580c"; onPulsado: abrirDetalle(2, qsTr("Only in target")) }
            Chip { etiqueta: qsTr("Size"); numero: ver.tamanos; acento: "#dc2626"; onPulsado: abrirDetalle(3, qsTr("Size mismatch")) }
            Chip { etiqueta: qsTr("Empty"); numero: ver.vacios; acento: "#ea580c"; onPulsado: abrirDetalle(4, qsTr("Empty files")) }
            Chip { etiqueta: qsTr("Content"); numero: ver.contenidos; acento: "#dc2626"; onPulsado: abrirDetalle(5, qsTr("Content mismatch")) }
        }

        // Lista de resultados
        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            CheckBox {
                text: qsTr("Issues only")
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
                    text: ver.ocupado ? qsTr("Analyzing files…")
                          : ver.ultimoError.length > 0 ? ver.ultimoError
                          : qsTr("Press «Verify copy» to start")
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
            text: qsTr("Save report (.txt)")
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
