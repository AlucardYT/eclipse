import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

ColumnLayout {
    id: root

    property color value: "#ffffff"
    property real hue
    property real sat
    property real val: 1

    signal picked(color colour)

    function hex(c: color): string {
        const h = n => Math.round(n * 255).toString(16).padStart(2, "0");
        return (h(c.r) + h(c.g) + h(c.b)).toUpperCase();
    }

    function sync(): void {
        if (value.hsvHue >= 0)
            hue = value.hsvHue;
        sat = value.hsvSaturation;
        val = value.hsvValue;
        hexField.text = hex(value);
    }

    function commit(): void {
        const c = Qt.hsva(hue, sat, val, 1);
        hexField.text = hex(c);
        picked(c);
    }

    spacing: Tokens.spacing.medium

    onValueChanged: if (!area.pressed && !hueBar.pressed) sync()
    Component.onCompleted: sync()

    StyledClippingRect {
        Layout.fillWidth: true
        implicitHeight: 160
        radius: Tokens.rounding.medium
        color: Qt.hsva(root.hue, 1, 1, 1)

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal

                GradientStop {
                    position: 0
                    color: "#ffffffff"
                }
                GradientStop {
                    position: 1
                    color: "#00ffffff"
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: "#00000000"
                }
                GradientStop {
                    position: 1
                    color: "#ff000000"
                }
            }
        }

        Knob {
            x: root.sat * parent.width - width / 2
            y: (1 - root.val) * parent.height - height / 2
            fill: Qt.hsva(root.hue, root.sat, root.val, 1)
        }

        MouseArea {
            id: area

            function update(m: var): void {
                root.sat = Math.max(0, Math.min(1, m.x / width));
                root.val = Math.max(0, Math.min(1, 1 - m.y / height));
                root.commit();
            }

            anchors.fill: parent
            cursorShape: Qt.CrossCursor
            preventStealing: true
            onPressed: m => update(m)
            onPositionChanged: m => update(m)
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 20
        radius: height / 2
        gradient: Gradient {
            orientation: Gradient.Horizontal

            GradientStop {
                position: 0
                color: "#ff0000"
            }
            GradientStop {
                position: 1 / 6
                color: "#ffff00"
            }
            GradientStop {
                position: 2 / 6
                color: "#00ff00"
            }
            GradientStop {
                position: 3 / 6
                color: "#00ffff"
            }
            GradientStop {
                position: 4 / 6
                color: "#0000ff"
            }
            GradientStop {
                position: 5 / 6
                color: "#ff00ff"
            }
            GradientStop {
                position: 1
                color: "#ff0000"
            }
        }

        Knob {
            x: root.hue * (parent.width - parent.height) + parent.height / 2 - width / 2
            anchors.verticalCenter: parent.verticalCenter
            fill: Qt.hsva(root.hue, 1, 1, 1)
        }

        MouseArea {
            id: hueBar

            function update(m: var): void {
                root.hue = Math.max(0, Math.min(0.9999, (m.x - parent.height / 2) / (width - parent.height)));
                root.commit();
            }

            anchors.fill: parent
            anchors.margins: -6
            preventStealing: true
            onPressed: m => update(m)
            onPositionChanged: m => update(m)
        }
    }

    StyledTextField {
        id: hexField

        Layout.fillWidth: true
        leadingIcon: "tag"
        validate: /^#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$/
        emptyIsValid: false
        onAccepted: {
            if (!valid)
                return;
            let t = text.replace("#", "");
            if (t.length === 3)
                t = t.split("").map(c => c + c).join("");
            root.picked(Qt.color("#" + t));
        }
        onActiveFocusChanged: if (!activeFocus) accepted()
    }

    component Knob: Rectangle {
        property color fill

        width: 22
        height: 22
        radius: 11
        color: fill
        border.width: 3
        border.color: "white"

        Rectangle {
            anchors.fill: parent
            anchors.margins: -1
            radius: width / 2
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(0, 0, 0, 0.35)
        }
    }
}
