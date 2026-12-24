import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import VerificadorCopias

/* Información del programa, tecnologías utilizadas y condiciones de uso. */
Popup {
    id: about

    readonly property int currentYear: new Date().getFullYear()

    width: Math.min(720, (Overlay.overlay ? Overlay.overlay.width : 900) - 36)
    height: Math.min(650, (Overlay.overlay ? Overlay.overlay.height : 820) - 36)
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
                    text: qsTr("ABOUT")
                    color: "#0f172a"
                    font.pixelSize: 19
                    font.bold: true
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: qsTr("Version, technologies used and terms of use.")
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
                onClicked: about.close()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            Layout.preferredHeight: 2
            color: "#2563eb"
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Flickable {
                anchors.fill: parent
                anchors.leftMargin: 24
                anchors.rightMargin: 24
                anchors.topMargin: 16
                anchors.bottomMargin: 16
                clip: true
                contentWidth: width
                contentHeight: contenido.implicitHeight + 8
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                ColumnLayout {
                    id: contenido
                    width: parent.width - 6
                    spacing: 12

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: hero.implicitHeight + 36
                        radius: 16
                        color: "#f0f4fa"
                        border.width: 1
                        border.color: "#c7d6ea"

                        RowLayout {
                            id: hero
                            anchors.fill: parent
                            anchors.margins: 18
                            spacing: 16

                            Image {
                                Layout.preferredWidth: 72
                                Layout.preferredHeight: 72
                                Layout.alignment: Qt.AlignVCenter
                                source: "qrc:/iconos/packaging/icon.png"
                                sourceSize.width: 144
                                sourceSize.height: 144
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                                mipmap: true
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 3

                                Text {
                                    Layout.fillWidth: true
                                    text: qsTr("COPY VERIFIER")
                                    color: "#1e3a5f"
                                    font.pixelSize: 19
                                    font.bold: true
                                    elide: Text.ElideRight
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: qsTr("Version %1 · © %2 %3")
                                          .arg(AppInfo.version)
                                          .arg(about.currentYear)
                                          .arg(AppInfo.developer)
                                    color: "#64748b"
                                    font.pixelSize: 11
                                    wrapMode: Text.WordWrap
                                }
                                Text {
                                    Layout.fillWidth: true
                                    Layout.topMargin: 6
                                    text: qsTr("Desktop application to check that a backup is complete and valid.")
                                    color: "#475569"
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: tecnologia.implicitHeight + 28
                        radius: 14
                        color: "#f8fafc"
                        border.width: 1
                        border.color: "#dbe3ee"

                        ColumnLayout {
                            id: tecnologia
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 9

                            Text {
                                Layout.fillWidth: true
                                text: qsTr("TECHNOLOGY")
                                color: "#64748b"
                                font.pixelSize: 11
                                font.bold: true
                            }
                            Text {
                                Layout.fillWidth: true
                                text: qsTr("The interface is built with QML on Qt Quick and the logic with C++ and the Qt framework. The optional content comparison uses SHA-256.")
                                color: "#0f172a"
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Repeater {
                                    model: ["C++17", "Qt " + AppInfo.qtVersion,
                                            "QML · Qt Quick", "SHA-256"]

                                    delegate: Rectangle {
                                        Layout.alignment: Qt.AlignVCenter
                                        implicitWidth: chipTexto.implicitWidth + 20
                                        implicitHeight: 28
                                        radius: 14
                                        color: "#e6eeff"
                                        border.width: 1
                                        border.color: "#8ba3d1"

                                        Text {
                                            id: chipTexto
                                            anchors.centerIn: parent
                                            text: modelData
                                            color: "#1e3a5f"
                                            font.pixelSize: 11
                                            font.bold: true
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Enlace {
                                    text: qsTr("Qt website")
                                    url: "https://www.qt.io/"
                                }
                                Text {
                                    text: "·"
                                    color: "#64748b"
                                    font.pixelSize: 12
                                }
                                Enlace {
                                    text: qsTr("QML documentation")
                                    url: "https://doc.qt.io/qt-6/qmlapplications.html"
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: qsTr("Qt is a trademark of The Qt Company Ltd. This program is independent and not affiliated with The Qt Company.")
                                color: "#64748b"
                                font.pixelSize: 10
                                wrapMode: Text.WordWrap
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: desarrollador.implicitHeight + 28
                        radius: 14
                        color: "#f8fafc"
                        border.width: 1
                        border.color: "#dbe3ee"

                        ColumnLayout {
                            id: desarrollador
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 6

                            Text {
                                Layout.fillWidth: true
                                text: qsTr("DEVELOPER")
                                color: "#64748b"
                                font.pixelSize: 11
                                font.bold: true
                            }
                            Text {
                                Layout.fillWidth: true
                                text: AppInfo.developer
                                color: "#0f172a"
                                font.pixelSize: 14
                                font.bold: true
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Text {
                                    text: qsTr("Contact:")
                                    color: "#64748b"
                                    font.pixelSize: 12
                                }
                                Enlace {
                                    text: AppInfo.email
                                    url: "mailto:" + AppInfo.email
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: avisoLayout.implicitHeight + 28
                        radius: 14
                        color: "#fffbeb"
                        border.width: 1
                        border.color: "#f59e0b"

                        RowLayout {
                            id: avisoLayout
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 12

                            Text {
                                text: "⚠"
                                color: "#b45309"
                                font.pixelSize: 24
                                Layout.alignment: Qt.AlignTop
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 5

                                Text {
                                    Layout.fillWidth: true
                                    text: qsTr("FREE SOFTWARE · NO WARRANTY")
                                    color: "#b45309"
                                    font.pixelSize: 12
                                    font.bold: true
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: qsTr("The program is provided as is, without warranty of any kind. The author is not liable for failures, data loss or damage resulting from its use. Verification is read-only and use of the program is the sole responsibility of the user.")
                                    color: "#475569"
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: "#e2e8f0"
                    }

                    Text {
                        Layout.fillWidth: true
                        text: qsTr("No configuration or registration: it does not store personal data or modify your files.")
                        color: "#64748b"
                        font.pixelSize: 10
                        wrapMode: Text.WordWrap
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

            Text {
                Layout.fillWidth: true
                text: qsTr("Free software · No warranty · Use at your own risk")
                color: "#64748b"
                font.pixelSize: 11
                wrapMode: Text.WordWrap
            }

            Boton {
                text: qsTr("CLOSE")
                Layout.preferredWidth: 110
                colorFondo: "#2563eb"
                colorTexto: "#ffffff"
                onClicked: about.close()
            }
        }
    }
}
