pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

Item {
    id: root

    required property var entry
    property bool divider: true

    readonly property string sid: entry.id
    readonly property var value: Settings.get(sid)
    readonly property bool available: Settings.available(sid)
    readonly property bool numeric: entry.type === "int" || entry.type === "real"
    readonly property bool lit: SettingsUi.highlight === sid
    readonly property real span: (entry.max ?? 1) - (entry.min ?? 0)

    property bool picking

    signal focusMe(item: Item)

    Timer {
        id: pending

        property string colour

        interval: 150
        onTriggered: Settings.set(root.sid, colour)
    }

    function format(v: real): string {
        return SettingsUi.format(entry, v);
    }

    function fraction(v: real): real {
        return span > 0 ? (v - (entry.min ?? 0)) / span : 0;
    }

    function fromFraction(f: real): real {
        const step = entry.step ?? (entry.type === "int" ? 1 : 0.01);
        const raw = (entry.min ?? 0) + f * span;
        return Math.round(raw / step) * step;
    }

    Layout.fillWidth: true
    implicitHeight: layout.implicitHeight + Tokens.padding.large * 2
    opacity: available ? 1 : 0.4
    enabled: available

    function flash(): void {
        focusMe(root);
        pulse.restart();
    }

    onLitChanged: if (lit)
        flash()
    Component.onCompleted: if (lit)
        Qt.callLater(flash)

    Behavior on opacity {
        Anim {
            type: Anim.DefaultEffects
        }
    }

    StyledRect {
        id: glow

        anchors.fill: parent
        anchors.margins: Tokens.padding.extraSmall
        radius: Tokens.rounding.large
        color: Colours.palette.m3primary
        opacity: 0
    }

    SequentialAnimation {
        id: pulse

        loops: 2

        Anim {
            target: glow
            property: "opacity"
            to: 0.22
            type: Anim.DefaultEffects
        }
        Anim {
            target: glow
            property: "opacity"
            to: 0
            type: Anim.SlowEffects
        }
    }

    StyledRect {
        visible: root.divider
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Tokens.padding.largeIncreased
        anchors.rightMargin: Tokens.padding.largeIncreased
        implicitHeight: 1
        color: Qt.alpha(Colours.palette.m3outlineVariant, 0.6)
    }

    ColumnLayout {
        id: layout

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Tokens.padding.largeIncreased
        anchors.rightMargin: Tokens.padding.largeIncreased
        spacing: Tokens.spacing.small

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.medium

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                StyledText {
                    Layout.fillWidth: true
                    text: Tr.tr(root.entry.label)
                    font: Tokens.font.body.medium
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    visible: !!root.entry.description
                    text: root.entry.description ? Tr.tr(root.entry.description) : ""
                    font: Tokens.font.body.small
                    color: Colours.palette.m3onSurfaceVariant
                    wrapMode: Text.WordWrap
                }
            }

            IconButton {
                visible: !Settings.isDefault(root.sid) && root.entry.default !== undefined
                icon: "restart_alt"
                type: IconButton.Text
                font: Tokens.font.icon.small
                onClicked: Settings.reset(root.sid)
            }

            StyledText {
                visible: root.numeric
                text: root.format(slider.pressed ? root.fromFraction(slider.value) : root.value)
                font: Tokens.font.label.large
                color: Colours.palette.m3primary
            }

            StyledRect {
                visible: root.entry.type === "color"
                implicitWidth: 36
                implicitHeight: 36
                radius: Tokens.rounding.full
                color: root.entry.type === "color" ? root.value : "transparent"
                border.width: root.picking ? 3 : 1
                border.color: root.picking ? Colours.palette.m3primary : Colours.palette.m3outlineVariant

                StateLayer {
                    radius: parent.radius
                    color: Colours.palette.m3onSurface
                    onClicked: root.picking = !root.picking
                }
            }

            StyledSwitch {
                visible: root.entry.type === "bool"
                checked: !!root.value
                onToggled: Settings.set(root.sid, checked)
            }
        }

        StyledSlider {
            id: slider

            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            visible: root.numeric
            implicitHeight: Tokens.padding.medium * 2
            radius: Tokens.rounding.small
            value: root.numeric ? root.fraction(root.value) : 0
            onReleased: v => Settings.set(root.sid, root.fromFraction(v))
        }

        Loader {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            active: root.entry.type === "color" && root.picking && root.available
            visible: active

            sourceComponent: ColourPicker {
                value: root.value
                onPicked: c => {
                    pending.colour = c.toString();
                    pending.restart();
                }
            }
        }

        Flow {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            visible: root.entry.type === "choice"
            spacing: Tokens.spacing.small

            Repeater {
                model: root.entry.type === "choice" ? root.entry.options : []

                ChoiceChip {
                    required property var modelData

                    text: Tr.tr(modelData.label)
                    selected: root.value === modelData.value
                    onClicked: Settings.set(root.sid, modelData.value)
                }
            }
        }
    }
}
