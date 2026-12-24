import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import VerificadorCopias

ApplicationWindow {
    id: ventana

    visible: true
    width: 1120
    height: 820
    minimumWidth: 430
    minimumHeight: 580
    title: qsTr("Copy Verifier")
    color: "#eef2f7"

    // La interfaz usa colores claros fijos. Se fija una paleta clara para que los
    // controles estándar (CheckBox, ComboBox, diálogos…) no hereden el tema
    // oscuro del sistema y su texto siga siendo legible sobre el fondo blanco.
    palette.window: "#eef2f7"
    palette.windowText: "#0f172a"
    palette.base: "#ffffff"
    palette.alternateBase: "#f8fafc"
    palette.text: "#0f172a"
    palette.placeholderText: "#94a3b8"
    palette.button: "#e2e8f0"
    palette.buttonText: "#334155"
    palette.highlight: "#2563eb"
    palette.highlightedText: "#ffffff"

    header: Rectangle {
        height: 72
        color: "#0f172a"

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 38
                Layout.preferredHeight: 38
                radius: 10
                color: "#2563eb"
                Text {
                    anchors.centerIn: parent
                    text: "✓"
                    color: "white"
                    font.pixelSize: 20
                    font.bold: true
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    text: qsTr("Copy Verifier")
                    color: "#f8fafc"
                    font.pixelSize: 16
                    font.bold: true
                }
                Text {
                    text: qsTr("Check that your backup is complete and valid")
                    color: "#94a3b8"
                    font.pixelSize: 10
                }
            }

            Text {
                text: "v" + AppInfo.version
                color: "#64748b"
                font.pixelSize: 10
            }

            Boton {
                text: "⚙ " + qsTr("Settings")
                colorFondo: "#1e293b"
                colorTexto: "#cbd5e1"
                onClicked: ajustes.open()
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 12

        Text {
            Layout.fillWidth: true
            text: qsTr("Choose the source and the target type, select the folders to compare and press «Verify copy».")
            color: "#475569"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }

        Tarjeta {
            id: panel
            titulo: qsTr("Verify copy")
            descripcion: qsTr("Compare a folder on your PC with another folder, a USB / external drive or your synced cloud.")
            emoji: "✓"
            acento: "#2563eb"
            modo: 1
        }
    }

    // Al cambiar el idioma se descarta el resultado actual: los mensajes de
    // detalle ya generados conservan el idioma anterior y no se retraducen.
    Connections {
        target: Traduccion
        function onIdiomaChanged() {
            panel.verificador.limpiar()
        }
    }

    Settings {
        id: ajustes
        onAbrirAcercaDe: acerca.open()
    }

    AcercaDe { id: acerca }
}
