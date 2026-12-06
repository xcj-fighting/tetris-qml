import QtQuick

Item {
    id: root

    width: 224
    height: 200

    // 外部控制动画是否显示、播放
    property bool active: true

    property int frame: 0
    property bool facingLeft: false
    property bool showContent: false
    property int runCount: 0

    function resetAnimation() {
        animation.stop()

        frame = 0
        facingLeft = false
        showContent = false
        runCount = 0

        if (active)
            animation.start()
    }

    onActiveChanged: resetAnimation()
    Component.onCompleted: resetAnimation()

    Item {
        anchors.fill: parent
        visible: root.active && root.showContent

        Image {
            anchors.horizontalCenter: parent.horizontalCenter

            width: 80
            height: 86

            source: "../resources/images/tetris-sprite.png"
            sourceClipRect: Qt.rect(root.frame * 100, 100, 80, 86)

            mirror: root.facingLeft
            smooth: false
            mipmap: false
        }

        Text {
            y: 100
            width: parent.width

            text: "TETRIS"
            horizontalAlignment: Text.AlignHCenter
            color: "black"
            font.pixelSize: 20
            font.letterSpacing: 6
        }
    }

    SequentialAnimation {
        id: animation

        // 出现时闪烁两次
        PauseAnimation { duration: 150 }
        PropertyAction {
            target: root; property: "showContent"; value: true
        }

        SequentialAnimation {
            loops: 2

            PauseAnimation { duration: 150 }
            PropertyAction {
                target: root; property: "showContent"; value: false
            }

            PauseAnimation { duration: 150 }
            PropertyAction {
                target: root; property: "showContent"; value: true
            }
        }

        // 循环：眨眼 → 跑步 → 休息
        SequentialAnimation {
            loops: Animation.Infinite

            PauseAnimation { duration: 1000 }
            PropertyAction {
                target: root; property: "frame"; value: 1
            }

            PauseAnimation { duration: 1500 }
            PropertyAction {
                target: root; property: "frame"; value: 0
            }

            SequentialAnimation {
                loops: 2

                PauseAnimation { duration: 150 }
                PropertyAction {
                    target: root; property: "frame"; value: 1
                }

                PauseAnimation { duration: 150 }
                PropertyAction {
                    target: root; property: "frame"; value: 0
                }
            }

            PropertyAction {
                target: root; property: "frame"; value: 1
            }
            PropertyAction {
                target: root; property: "runCount"; value: 0
            }

            // 跑步：两种腿部姿势交替显示
            SequentialAnimation {
                loops: 40

                PauseAnimation { duration: 100 }
                PropertyAction {
                    target: root; property: "frame"; value: 3
                }

                PauseAnimation { duration: 100 }
                PropertyAction {
                    target: root; property: "frame"; value: 2
                }

                ScriptAction {
                    script: {
                        root.runCount++

                        if (root.runCount === 10 ||
                            root.runCount === 20 ||
                            root.runCount === 30) {
                            root.facingLeft = !root.facingLeft
                        }
                    }
                }
            }

            // 恢复站立，休息四秒
            PropertyAction {
                target: root; property: "frame"; value: 0
            }
            PauseAnimation { duration: 4000 }
        }
    }
}
