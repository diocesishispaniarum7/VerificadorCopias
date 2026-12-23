import QtQuick
import QtQuick.Controls

Button {
    id: boton

    property string colorFondo: "#2563eb"
    property string colorTexto: "#ffffff"
    property real radio: 9

    implicitHeight: 36
    leftPadding: 12
    rightPadding: 12
    topPadding: 6
    bottomPadding: 6

    contentItem: Text {
        text: boton.text
        color: boton.colorTexto
        font: boton.font
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        implicitWidth: 64
        radius: boton.radio
        color: !boton.enabled ? "#cbd5e1"
             : boton.down ? Qt.darker(boton.colorFondo, 1.18)
             : boton.hovered ? Qt.lighter(boton.colorFondo, 1.08)
             : boton.colorFondo
        border.color: Qt.darker(boton.colorFondo, 1.1)
        border.width: 1
    }
}
