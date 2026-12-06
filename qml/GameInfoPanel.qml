import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property int spacing1: 18

    width: 116
    height: 446

    property bool idle: true
    property int score: 0
    property int clearedLines: 0
    property int highScore: 0
    property int startLines: 0
    property int gameLevel: 1
    property int nextType: 3
    property bool soundEnabled: true
    property bool paused: false

    property date currentTime: new Date()
    // 冒号可见
    property bool colonVisible: true
    property bool pauseFlash: false

    function nextIndexes(type) {
        switch (type) {
        case 1: return [4, 5, 6, 7]    // I
        case 2: return [1, 2, 5, 6]    // O
        case 3: return [1, 4, 5, 6]    // T
        case 4: return [1, 2, 4, 5]    // S
        case 5: return [0, 1, 5, 6]    // Z
        case 6: return [2, 4, 5, 6]    // L
        case 7: return [0, 4, 5, 6]    // J
        default: return []
        }
    }

    function twoDigits(number) {
        return number < 10 ? "0" + number : number.toString()
    }

    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: {
            root.currentTime = new Date()
            root.colonVisible = !root.colonVisible
        }
    }

    Timer {
        interval: 250
        running: root.paused
        repeat: true

        onTriggered: root.pauseFlash = !root.pauseFlash
    }

    // 暂停闪烁
    onPausedChanged: {
        if (!paused)
            pauseFlash = false
    }

    component InfoLabel: Item {
        property alias text: label.text

        width: 108
        height: 57

        Text {
            id: label
            y: 10
            width: parent.width
            height: 47

            verticalAlignment: Text.AlignVCenter
            color: "black"
            font.pixelSize: 20
            font.family: "Arial"
        }
    }

    component SpriteDigit: Image {
        required property string symbol

        width: 14
        height: 24

        source: "../resources/images/tetris-sprite.png"
        smooth: false
        mipmap: false

        readonly property int spriteX: {
            if (symbol >= "0" && symbol <= "9")
                return 75 + Number(symbol) * 14

            if (symbol === "n")
                return 215

            if (symbol === "colon")
                return 243

            return 229 // 隐藏的冒号
        }

        // 只显示截取的部分
        sourceClipRect: Qt.rect(spriteX, 25, 14, 24)
    }

    component NumberDisplay: Row {
        id: numberDisplay

        property int value: 0
        property int length: 6

        readonly property string symbols: {
            let valueText = value.toString()

            while (valueText.length < length)
                valueText = "n" + valueText

            return valueText
        }

        anchors.rightMargin: 12
        width: length * 14
        height: 24
        spacing: 0

        Repeater {
            model: numberDisplay.symbols.length

            SpriteDigit {
                required property int index
                symbol: numberDisplay.symbols.charAt(index)
            }
        }
    }

    // Point/Max：第一个标签从y=0开始
    InfoLabel {
        y: 0
        text: root.idle ? "Max" : "Point"
    }

    NumberDisplay {
        anchors.right: parent.right
        y: 57

        value: root.idle ? root.highScore : root.score
        length: 6
    }

    // Cleans/StartLine
    InfoLabel {
        y: 81
        text: root.idle ? "StartLine" : "Cleans"
    }

    NumberDisplay {
        anchors.right: parent.right
        y: 138

        value: root.idle ? root.startLines : root.clearedLines
        length: 6
    }

    // Level
    InfoLabel {
        y: 162
        text: "Level"
    }

    NumberDisplay {
        anchors.right: parent.right
        y: 219

        value: root.gameLevel
        length: 1
    }

    // Next
    InfoLabel {
        y: 243
        text: "Next"
    }

    Grid {
        x: 20
        y: 300

        width: 88
        height: 44
        columns: 4

        columnSpacing: 2
        rowSpacing: 2

        readonly property var activeIndexes: root.nextIndexes(root.nextType)

        Repeater {
            model: 8

            Block {
                required property int index
                blockType: parent.activeIndexes.indexOf(index) !== -1 ? 1 : 0
            }
        }
    }

    Item {
        x: 0
        y: 426
        width: 114
        height: 24

        // 声音图标
        Image {
            x: -12
            y: 2
            width: 25
            height: 21

            source: "../resources/images/tetris-sprite.png"
            sourceClipRect: Qt.rect(root.soundEnabled ? 175 : 150, 75, 25, 21)

            smooth: false
            mipmap: false
        }

        // 暂停图标
        Image {
            x: 18
            y: 3
            width: 20
            height: 18

            source: "../resources/images/tetris-sprite.png"
            sourceClipRect: Qt.rect(root.pauseFlash ? 75 : 100, 75, 20, 18)

            smooth: false
            mipmap: false
        }

        Row {
            id: clockRow

            anchors.right: parent.right
            spacing: 0

            readonly property string hourText: root.twoDigits(root.currentTime.getHours())
            readonly property string minuteText: root.twoDigits(root.currentTime.getMinutes())

            SpriteDigit { symbol: clockRow.hourText.charAt(0) }
            SpriteDigit { symbol: clockRow.hourText.charAt(1) }

            SpriteDigit { symbol: root.colonVisible ? "colon" : "colonHidden" }

            SpriteDigit { symbol: clockRow.minuteText.charAt(0) }
            SpriteDigit { symbol: clockRow.minuteText.charAt(1) }
        }
    }
}
