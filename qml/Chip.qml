import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: chip

    property alias etiqueta: etiquetaTexto.text
    property alias numero: numeroTexto.text
    property string acento: "#2563eb"
    signal pulsado()

    Layout.fillWidth: true
    Layout.minimumWidth: 84
    implicitHeight: 54
    radius: 10
    color: Qt.lighter(chip.acento, 3.6)
    border.color: Qt.lighter(chip.acento, 2.0)
    border.width: 1

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 4
        anchors.topMargin: 5
        anchors.bottomMargin: 4
        spacing: 0

        Text {
            id: numeroTexto
            Layout.fillWidth: true
            color: chip.acento
            font.pixelSize: 17
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
        }
        Text {
            id: etiquetaTexto
            Layout.fillWidth: true
            color: "#475569"
            font.pixelSize: 9
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
        }
    }

    MouseArea {
        id: zona
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.pulsado()
    }

    ToolTip.visible: zona.containsMouse
    ToolTip.text: qsTr("View only these files")
}
