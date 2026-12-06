import QtQuick
import QtQuick.Controls.Basic

Item {
    id: root

    required property int diameter          // 直径
    required property color buttonColor     // 按钮颜色
    required property string labelText      // 按钮下方的文字
    property int labelFontSize: 16          // 按钮下方的文字大小
    property bool showLabel: true           // 是否显现按钮下方文字
    property bool keyboardPressed: false    // 键盘是否按下
    property alias autoRepeat: button.autoRepeat    // 是否运行重复触发，默认false

    signal clicked

    implicitWidth: diameter
    implicitHeight: diameter + (root.showLabel ? 5 + label.implicitHeight : 0)

    Button {
        id: button
        width: root.diameter
        height: root.diameter
        anchors.horizontalCenter: parent.horizontalCenter
        down: root.keyboardPressed || pressed
        focusPolicy: Qt.NoFocus

        containmentMask: QtObject {
            function contains(point: point): bool {
                const radius = root.diameter / 2 - 1;
                const dx = point.x - radius;
                const dy = point.y - radius;
                return dx * dx + dy * dy <= radius * radius;
            }
        }

        background: Canvas {
            id: surface
            // Leave room for the small shadow underneath the raised button.
            anchors.fill: parent
            anchors.margins: -3
            property bool pressed: button.down
            property color faceColor: root.buttonColor
            onPressedChanged: requestPaint()
            onFaceColorChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const cx = width / 2;
                const cy = height / 2;
                const r = Math.max(1, root.diameter / 2 - 1);
                function circle() {
                    ctx.beginPath();
                    ctx.arc(cx, cy, r, 0, Math.PI * 2);
                    ctx.closePath();
                }

                // 绘制阴影
                if (!pressed) {
                    const shadow = ctx.createRadialGradient(cx, cy + 2, r - 2, cx, cy + 2, r + 3);
                    shadow.addColorStop(0, "#65000000");
                    shadow.addColorStop(1, "transparent");
                    ctx.fillStyle = shadow;
                    ctx.fillRect(0, 0, width, height);
                }
                ctx.save();
                circle();
                ctx.clip();
                ctx.fillStyle = faceColor;
                ctx.fillRect(0, 0, width, height);

                // Offset circular gradients leave crescent-shaped shading at the rim.
                // Moving the center down puts the strongest shading on the upper arc.
                const depth = Math.max(2, r * (pressed ? 0.16 : 0.30));
                function paintArc(offset, edgeColor) {
                    const arc = ctx.createRadialGradient(cx, cy + offset, Math.max(0, r - depth), cx, cy + offset, r + depth * 0.35);
                    arc.addColorStop(0, "transparent");
                    arc.addColorStop(0.18, "transparent");
                    arc.addColorStop(0.52, Qt.rgba(edgeColor.r, edgeColor.g, edgeColor.b, edgeColor.a * 0.25));
                    arc.addColorStop(0.78, Qt.rgba(edgeColor.r, edgeColor.g, edgeColor.b, edgeColor.a * 0.65));
                    arc.addColorStop(1, edgeColor);
                    ctx.fillStyle = arc;
                    ctx.fillRect(0, 0, width, height);
                }
                paintArc(depth * 0.48, pressed ? Qt.rgba(0, 0, 0, 0.72) : Qt.rgba(1, 1, 1, 0.68));
                paintArc(-depth * 0.48, pressed ? Qt.rgba(1, 1, 1, 0.20) : Qt.rgba(0, 0, 0, 0.78));
                const rim = ctx.createRadialGradient(cx, cy, r * 0.94, cx, cy, r);
                rim.addColorStop(0, "transparent");
                rim.addColorStop(1, "#20000000");
                ctx.fillStyle = rim;
                ctx.fillRect(0, 0, width, height);
                ctx.restore();
                circle();
                ctx.strokeStyle = "#26261b";
                ctx.lineWidth = 1;
                ctx.stroke();
            }
        }

        onClicked: root.clicked()
    }

    // 按钮下方的文字
    Text {
        id: label
        anchors {
            top: button.bottom
            topMargin: 5
            horizontalCenter: parent.horizontalCenter
        }
        visible: root.showLabel

        text: root.labelText
        font.family: "Arial"
        font.pixelSize: root.labelFontSize
        color: "black"
    }
}
