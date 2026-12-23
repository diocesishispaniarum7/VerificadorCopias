import QtQuick

/* Texto que abre un enlace externo al pulsarlo. */
Text {
    id: enlace

    property string url: ""

    color: "#1d4ed8"
    font.pixelSize: 12
    font.underline: area.containsMouse

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (enlace.url.length > 0)
                Qt.openUrlExternally(enlace.url)
        }
    }
}
