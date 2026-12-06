import QtQuick

Rectangle {
    id: block

    property int blockType: 0

    readonly property color blockColor:
        blockType === 0 ? "#879372" :
        blockType === 2 ? "#560000" : "black"

    width: 20
    height: 20
    color: "transparent"

    border.width: 2
    border.color: blockColor

    Rectangle {
        anchors.fill: parent
        anchors.margins: 4
        color: block.blockColor
    }
}
