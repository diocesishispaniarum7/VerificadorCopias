import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import VerificadorCopias

ApplicationWindow {
    id: ventana

    visible: true
    width: 1320
    height: 860
    minimumWidth: 430
    minimumHeight: 580
    title: "Verificador de copias"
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
                    text: "Verificador de copias"
                    color: "#f8fafc"
                    font.pixelSize: 16
                    font.bold: true
                }
                Text {
                    text: "Comprueba que tu respaldo esté completo y sea válido"
                    color: "#94a3b8"
                    font.pixelSize: 10
                }
            }

            Boton {
                text: "Acerca de"
                colorFondo: "#1e293b"
                colorTexto: "#cbd5e1"
                onClicked: acerca.open()
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 12

        Text {
            Layout.fillWidth: true
            text: "Elige el tipo de copia que quieres comprobar. Puedes usar las tres tarjetas a la vez."
            color: "#475569"
            font.pixelSize: 12
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: ventana.width >= 1240 ? 3 : (ventana.width >= 820 ? 2 : 1)
            columnSpacing: 14
            rowSpacing: 14

            Tarjeta {
                modo: 1
                titulo: "Carpeta → Carpeta"
                descripcion: "Dos carpetas cualquiera del equipo (por ejemplo, original y copia en otro disco)."
                emoji: "📁"
                acento: "#2563eb"
            }

            Tarjeta {
                modo: 2
                titulo: "PC → USB / Disco externo"
                descripcion: "Compara una carpeta local con una unidad extraíble detectada automáticamente."
                emoji: "🔌"
                acento: "#0891b2"
            }

            Tarjeta {
                modo: 3
                titulo: "PC → Google Drive / OneDrive"
                descripcion: "Compara con la carpeta local de sincronización de tu servicio en la nube."
                emoji: "☁️"
                acento: "#7c3aed"
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 30
            radius: 8
            color: "#ffffff"
            border.color: "#dbe3ee"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 16

                Rectangle { Layout.preferredWidth: 8; Layout.preferredHeight: 8; radius: 4; color: "#16a34a" }
                Text { text: "Correcto"; font.pixelSize: 10; color: "#475569" }
                Rectangle { Layout.preferredWidth: 8; Layout.preferredHeight: 8; radius: 4; color: "#dc2626" }
                Text { text: "Falta o distinto"; font.pixelSize: 10; color: "#475569" }
                Rectangle { Layout.preferredWidth: 8; Layout.preferredHeight: 8; radius: 4; color: "#ea580c" }
                Text { text: "Revisar"; font.pixelSize: 10; color: "#475569" }
                Item { Layout.fillWidth: true }
                Text { text: "v1.0.0"; font.pixelSize: 10; color: "#94a3b8" }
            }
        }
    }

    AcercaDe { id: acerca }
}
