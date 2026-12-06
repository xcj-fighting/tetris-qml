import QtQuick

Rectangle {
    id: root

    property bool idle: true
    property var cells: []

    width: 226
    height: 446
    color: "transparent"
    border { color: "black"; width: 2 }

    Grid {
        anchors.fill: parent
        columns: 10
        columnSpacing: 2
        rowSpacing: 2
        padding: 4

        Repeater {
            model: 200

            Block {
                required property int index
                blockType: root.idle || index >= root.cells.length
                        ? 0
                        : root.cells[index]
            }
        }
    }

    Dinologo {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 100

        active: root.idle
    }
}
