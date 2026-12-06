import QtQuick
import QtQuick.Layouts

Window {
    id: mainWindow
    property color shellColor: "#efcc19"

    // 固定窗口大小
    minimumWidth: 656
    maximumWidth: 656
    minimumHeight: 983
    maximumHeight: 983

    visible: true
    color: "transparent"

    // flags: Qt.Window | Qt.FramelessWindowHint

    Rectangle {
        anchors.fill: parent
        color: shellColor
        radius: 22

        // 最外层：左上亮，右下暗
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: "#fff5a0"
            }
            GradientStop {
                position: 0.5
                color: "#e7c320"
            }
            GradientStop {
                position: 1.0
                color: "#ac8909"
            }
        }

        // 第二层：形成反光边缘
        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 20

            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: "#fff085"
                }
                GradientStop {
                    position: 1.0
                    color: "#d5ac10"
                }
            }
        }

        // 第三层：外壳表面
        Rectangle {
            anchors.fill: parent
            anchors.margins: 6
            radius: 16

            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: "#f9dc44"
                }
                GradientStop {
                    position: 0.035
                    color: "#efcc19"
                }
                GradientStop {
                    position: 0.965
                    color: "#efcc19"
                }
                GradientStop {
                    position: 1.0
                    color: "#e0b813"
                }
            }
        }

        // 左侧装饰
        ColumnLayout {
            anchors {
                left: parent.left
                leftMargin: 20
                top: parent.top
                topMargin: 64
            }
            spacing: 24

            Piece {
                invisibleIndexes: [0, 5]
            }

            Piece {
                invisibleIndexes: [1, 5]
            }

            Piece {
                rowCount: 2
            }

            Piece {
                invisibleIndexes: [0, 4]
            }

            Piece {
                invisibleIndexes: [2, 4]
            }

            Piece {
                rowCount: 4
                invisibleIndexes: [1, 3, 5, 7]
            }
        }

        // 中间黑色细边框
        Rectangle {
            id: centerBorder
            anchors {
                top: parent.top
                topMargin: 42
            }
            anchors.horizontalCenter: parent.horizontalCenter
            width: 492
            height: 583

            border {
                color: "black"
                width: 10
            }
            color: "transparent"
        }

        // 顶部装饰
        Rectangle {
            anchors.top: centerBorder.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: 388
            height: 10
            color: shellColor

            // 左侧虚线
            Row {
                anchors {
                    left: parent.left
                    leftMargin: 10
                }
                spacing: 10

                Repeater {
                    model: 4
                    delegate: Rectangle {
                        width: 10
                        height: 10
                        color: "black"
                    }
                }
            }

            // 中间标题
            Text {
                anchors.centerIn: parent
                text: "Good Old Tetris"
                color: "black"
                font.pixelSize: 25
            }

            // 右侧虚线
            Row {
                anchors {
                    right: parent.right
                    rightMargin: 10
                }
                spacing: 10

                Repeater {
                    model: 4
                    delegate: Rectangle {
                        width: 10
                        height: 10
                        color: "black"
                    }
                }
            }
        }

        // 右侧装饰
        ColumnLayout {
            anchors {
                right: parent.right
                rightMargin: 20
                top: parent.top
                topMargin: 64
            }
            spacing: 24

            Piece {
                invisibleIndexes: [1, 4]
            }

            Piece {
                invisibleIndexes: [0, 4]
            }

            Piece {
                rowCount: 2
            }

            Piece {
                invisibleIndexes: [1, 5]
            }

            Piece {
                invisibleIndexes: [3, 5]
            }

            Piece {
                rowCount: 4
                invisibleIndexes: [0, 2, 4, 6]
            }
        }

        // 显示屏外侧边框
        Item {
            x: 131
            y: 88
            width: 400
            height: 490

            Canvas {
                anchors.fill: parent

                onPaint: {
                    const ctx = getContext("2d");
                    const w = width;
                    const h = height;
                    const b = 6; // 边框厚度

                    ctx.clearRect(0, 0, w, h);
                    function polygon(points, color) {
                        ctx.beginPath();
                        ctx.moveTo(points[0][0], points[0][1]);
                        for (let i = 1; i < points.length; i++)
                            ctx.lineTo(points[i][0], points[i][1]);
                        ctx.closePath();
                        ctx.fillStyle = color;
                        ctx.fill();
                    }

                    // 左边和上边阴影
                    polygon([[0, 0], [w, 0], [w - b, b], [b, b], [b, h - b], [0, h]], "#9e8c16");

                    // 右边和下边阴影
                    polygon([[w, 0], [w, h], [0, h], [b, h - b], [w - b, h - b], [w - b, b]], "#fff087");
                }
            }

            Rectangle {
                x: 6
                y: 6
                width: 388
                height: 478
                color: "#a0ad87"
                border.color: "#30351e"
                border.width: 2
            }
        }
    }

    component Piece: Grid {
        id: root
        property int rowCount: 3
        property var invisibleIndexes: []

        rows: rowCount
        columns: 2
        spacing: 2

        Repeater {
            model: rowCount * root.columns
            delegate: Block {
                required property int index
                blockType: 1
                opacity: root.invisibleIndexes.includes(index) ? 0 : 1
            }
        }
    }

    Shortcut {
        sequence: "Ctrl+S"

        onActivated: {
            mainWindow.contentItem.grabToImage(function (result) {
                    const path = "resources/images/background.png";
                    const ok = result.saveToFile(path);
                    console.log(ok ? "背景已保存：" + path : "保存失败");
                }, Qt.size(mainWindow.width, mainWindow.height));
        }
    }
}
