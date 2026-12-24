import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import VerificadorCopias

/* Preferencias de la aplicación: idioma de la interfaz y acceso a la
   información del programa (Acerca de). */
Popup {
    id: settings

    // Se emite al pulsar «Acerca de»; Main.qml lo conecta con el diálogo.
    signal abrirAcercaDe()

    width: Math.min(520, (Overlay.overlay ? Overlay.overlay.width : 900) - 36)
    modal: true
    dim: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    padding: 0
    anchors.centerIn: Overlay.overlay

    background: Rectangle {
        radius: 20
        color: "#ffffff"
        border.width: 1
        border.color: "#cbd5e1"
    }

    contentItem: ColumnLayout {
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 16
            Layout.topMargin: 18
            Layout.bottomMargin: 12
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    text: qsTr("SETTINGS")
                    color: "#0f172a"
                    font.pixelSize: 19
                    font.bold: true
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: qsTr("Interface language and program information.")
                    color: "#64748b"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }

            Boton {
                text: "✕"
                Layout.preferredWidth: 38
                colorFondo: "#f1f5f9"
                colorTexto: "#475569"
                onClicked: settings.close()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            Layout.preferredHeight: 2
            color: "#2563eb"
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.margins: 24
            spacing: 14

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: idiomaLayout.implicitHeight + 28
                radius: 14
                color: "#f8fafc"
                border.width: 1
                border.color: "#dbe3ee"

                ColumnLayout {
                    id: idiomaLayout
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 8

                    Text {
                        Layout.fillWidth: true
                        text: qsTr("LANGUAGE")
                        color: "#64748b"
                        font.pixelSize: 11
                        font.bold: true
                    }
                    Text {
                        Layout.fillWidth: true
                        text: qsTr("Choose the language of the interface.")
                        color: "#475569"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    ComboBox {
                        id: comboIdioma
                        Layout.fillWidth: true
                        implicitHeight: 36
                        font.pixelSize: 12
                        model: Traduccion.nombres()
                        currentIndex: Math.max(0, Traduccion.codigos().indexOf(Traduccion.idioma))
                        onActivated: Traduccion.setIdioma(Traduccion.codigos()[currentIndex])
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: acercaLayout.implicitHeight + 28
                radius: 14
                color: "#f8fafc"
                border.width: 1
                border.color: "#dbe3ee"

                RowLayout {
                    id: acercaLayout
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Text {
                            Layout.fillWidth: true
                            text: qsTr("ABOUT")
                            color: "#64748b"
                            font.pixelSize: 11
                            font.bold: true
                        }
                        Text {
                            Layout.fillWidth: true
                            text: qsTr("Version, technologies used and terms of use.")
                            color: "#475569"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }

                    Boton {
                        text: qsTr("OPEN")
                        Layout.preferredWidth: 110
                        colorFondo: "#e6eeff"
                        colorTexto: "#1e3a5f"
                        onClicked: {
                            settings.close()
                            settings.abrirAcercaDe()
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            Layout.preferredHeight: 1
            color: "#e2e8f0"
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            Layout.topMargin: 12
            Layout.bottomMargin: 18
            spacing: 10

            Item { Layout.fillWidth: true }

            Boton {
                text: qsTr("CLOSE")
                Layout.preferredWidth: 110
                colorFondo: "#2563eb"
                colorTexto: "#ffffff"
                onClicked: settings.close()
            }
        }
    }
}
