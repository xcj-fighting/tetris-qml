import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

Window {
    id: window

    readonly property color functionButtonColor: "#2dc421"
    readonly property color resetButtonColor: "#dd1a1a"
    readonly property color actionButtonColor: "#5a65f1"

    // 失去焦点时清楚所有按钮按下状态
    function clearKeyboardPressedStates() {
        pauseBtn.keyboardPressed = false
        soundBtn.keyboardPressed = false
        resetBtn.keyboardPressed = false
        dropBtn.keyboardPressed = false
        rotationBtn.keyboardPressed = false
        leftBtn.keyboardPressed = false
        rightBtn.keyboardPressed = false
        downBtn.keyboardPressed = false
    }

    onActiveChanged: {
        if (!window.active) clearKeyboardPressedStates()
    }

    // 无边框窗口
    flags: Qt.Window | Qt.FramelessWindowHint
    color: "transparent"

    // 固定窗口大小
    minimumWidth: 656
    maximumWidth: 656
    minimumHeight: 983
    maximumHeight: 983

    visible: true

    // 背景图片
    Image {
        anchors.fill: parent
        source: "../resources/images/background.png"
    }

    RowLayout {
        anchors {
            left: parent.left
            leftMargin: 46
            top: parent.top
            topMargin: 644
        }
        spacing: 38

        GameButton {
            id: pauseBtn
            diameter: 54
            buttonColor: window.functionButtonColor
            labelText: "Pause(P)"

            onClicked: gameManager.togglePause()
        }

        GameButton {
            id: soundBtn
            diameter: 54
            buttonColor: window.functionButtonColor
            labelText: "Sound(S)"

            onClicked: gameManager.toggleSound()
        }

        GameButton {
            id: resetBtn
            diameter: 54
            buttonColor: window.resetButtonColor
            labelText: "Reset(R)"

            onClicked: gameManager.resetGame()
        }
    }

    // Drop
    GameButton {
        id: dropBtn
        anchors {
            left: parent.left
            leftMargin: 84
            top: parent.top
            topMargin: 746
        }

        diameter: 164
        buttonColor: window.actionButtonColor
        labelText: "Drop (SPACE)"
        labelFontSize: 21

        onClicked: gameManager.drop()
    }

    // 方向控制区域
    Item {
        id: directionPad

        // 整个方向区域的位置
        x: 321
        y: 644

        property real buttonDiameter: 102
        property real step: 92

        width: step * 2 + buttonDiameter
        height: step * 2 + buttonDiameter + 30

        // Rotation
        GameButton {
            id: rotationBtn
            x: directionPad.step
            y: 0

            diameter: directionPad.buttonDiameter
            buttonColor: window.actionButtonColor
            labelText: "Rotation"
            showLabel: false
            labelFontSize: 21

            onClicked: gameManager.idle ? gameManager.increaseStartLines() : gameManager.rotateCW()
        }

        Text {
            anchors.left: rotationBtn.right
            y: rotationBtn.y + 10
            text: "Rotation"
            font.pixelSize: 21
        }

        // Left
        GameButton {
            id: leftBtn
            x: 0
            y: directionPad.step

            diameter: directionPad.buttonDiameter
            buttonColor: window.actionButtonColor
            labelText: "Left"
            labelFontSize: 21
            autoRepeat: true

            onClicked: gameManager.idle ? gameManager.decreaseLevel() : gameManager.moveLeft()
        }

        // Right
        GameButton {
            id: rightBtn
            x: directionPad.step * 2
            y: directionPad.step

            diameter: directionPad.buttonDiameter
            buttonColor: window.actionButtonColor
            labelText: "Right"
            labelFontSize: 21
            autoRepeat: true

            onClicked: gameManager.idle ? gameManager.increaseLevel() : gameManager.moveRight()
        }

        // Down
        GameButton {
            id: downBtn
            x: directionPad.step
            y: directionPad.step * 2

            diameter: directionPad.buttonDiameter
            buttonColor: window.actionButtonColor
            labelText: "Down"
            labelFontSize: 21
            autoRepeat: true

            onClicked: gameManager.idle ? gameManager.decreaseStartLines() : gameManager.moveDown()
        }

        // 中间的四个方向三角形
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 111

            width: 68
            height: 68

            DirectionTriangle {
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
            }

            DirectionTriangle {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                rotation: 90
            }

            DirectionTriangle {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                rotation: 180
            }

            DirectionTriangle {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                rotation: -90
            }
        }
    }

    // 游戏面板
    GameBoard {
        x: 153
        y: 111

        idle: gameManager.idle
        cells: gameManager.cells
    }

    // 信息显示区域
    GameInfoPanel {
        x: 399
        y: 100

        idle: gameManager.idle
        score: gameManager.score
        clearedLines: gameManager.clearedLines
        highScore: gameManager.highScore
        startLines: gameManager.startLines
        gameLevel: gameManager.level
        nextType: gameManager.nextType

        soundEnabled: gameManager.soundEnabled
        paused: gameManager.paused
    }

    FocusScope {
        anchors.fill: parent
        focus: true

        Keys.onPressed: event => {
            // 只处理 P、S、R、空格、方向键的按下事件，重复按下事件不处理
            const singlePressKey =
                event.key === Qt.Key_P ||
                event.key === Qt.Key_S ||
                event.key === Qt.Key_R

            if (singlePressKey && event.isAutoRepeat) {
                event.accepted = true
                return
            }

            switch (event.key) {
            case Qt.Key_P:
                pauseBtn.keyboardPressed = true;
                pauseBtn.clicked();
                break;
            case Qt.Key_S:
                soundBtn.keyboardPressed = true;
                soundBtn.clicked();
                break;
            case Qt.Key_R:
                resetBtn.keyboardPressed = true;
                resetBtn.clicked();
                break;
            case Qt.Key_Space:
                dropBtn.keyboardPressed = true;
                dropBtn.clicked();
                break;
            case Qt.Key_Up:
                rotationBtn.keyboardPressed = true;
                rotationBtn.clicked();
                break;
            case Qt.Key_Down:
                downBtn.keyboardPressed = true;
                downBtn.clicked();
                break;
            case Qt.Key_Left:
                leftBtn.keyboardPressed = true;
                leftBtn.clicked();
                break;
            case Qt.Key_Right:
                rightBtn.keyboardPressed = true;
                rightBtn.clicked();
                break;
            default:
                break;
            }
        }

        Keys.onReleased: event => {
            if (event.isAutoRepeat)
                return

            switch (event.key) {
            case Qt.Key_P:
                pauseBtn.keyboardPressed = false;
                break;
            case Qt.Key_S:
                soundBtn.keyboardPressed = false;
                break;
            case Qt.Key_R:
                resetBtn.keyboardPressed = false;
                break;
            case Qt.Key_Space:
                dropBtn.keyboardPressed = false;
                break;
            case Qt.Key_Up:
                rotationBtn.keyboardPressed = false;
                break;
            case Qt.Key_Down:
                downBtn.keyboardPressed = false;
                break;
            case Qt.Key_Left:
                leftBtn.keyboardPressed = false;
                break;
            case Qt.Key_Right:
                rightBtn.keyboardPressed = false;
                break;
            default:
                break;
            }
        }
    }

    // 允许拖动窗口
    MouseArea {
        anchors {
            top: parent.top
            left: parent.left
            right: exitButton.left
            rightMargin: 8
        }

        height: 87
        z: 100

        acceptedButtons: Qt.LeftButton
        cursorShape: Qt.SizeAllCursor

        onPressed: window.startSystemMove()
    }

    Button {
        id: exitButton

        anchors {
            top: parent.top
            right: parent.right
            topMargin: 12
            rightMargin: 14
        }

        width: 30
        height: 30
        z: 101

        padding: 0
        hoverEnabled: true
        focusPolicy: Qt.NoFocus
        Accessible.name: "退出游戏"

        background: Rectangle {
            radius: 6
            color: exitButton.down ? "#a51c1c"
                : exitButton.hovered ? "#e53935"
                : "#c62828"

            border.width: 1
            border.color: "#861515"
        }

        contentItem: Item {
            Canvas {
                anchors.centerIn: parent
                width: 22
                height: 22

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = "white";
                    ctx.lineWidth = 2;
                    ctx.lineCap = "round";

                    // 圆环顶部留出缺口。
                    ctx.beginPath();
                    ctx.arc(11, 12, 7, -Math.PI / 2 + 0.65,
                            Math.PI * 3 / 2 - 0.65);
                    ctx.stroke();

                    // 电源符号的竖线。
                    ctx.beginPath();
                    ctx.moveTo(11, 2);
                    ctx.lineTo(11, 11);
                    ctx.stroke();
                }
            }
        }

        onClicked: window.close()
    }

    component DirectionTriangle: Canvas {
        width: 18
        height: 18

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.beginPath();
            ctx.moveTo(width / 2, 0);
            ctx.lineTo(width, height);
            ctx.lineTo(0, height);
            ctx.closePath();
            ctx.fillStyle = "black";
            ctx.fill();
        }
    }
}
