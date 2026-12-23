import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
    id: campo

    property alias texto: campoTexto.text
    property alias placeholder: campoTexto.placeholderText
    property alias botonTexto: botonExaminar.text
    signal elegir()

    spacing: 8
    Layout.fillWidth: true

    TextField {
        id: campoTexto
        Layout.fillWidth: true
        implicitHeight: 36
        leftPadding: 10
        rightPadding: 8
        selectByMouse: true
        color: "#0f172a"
        placeholderText: "Ruta de la carpeta…"
        font.pixelSize: 12
        background: Rectangle {
            radius: 8
            border.color: campoTexto.activeFocus ? "#2563eb" : "#cbd5e1"
            border.width: campoTexto.activeFocus ? 2 : 1
            color: "#ffffff"
        }
    }

    Boton {
        id: botonExaminar
        text: "…"
        Layout.preferredWidth: 42
        colorFondo: "#e2e8f0"
        colorTexto: "#334155"
        onClicked: campo.elegir()
    }
}
