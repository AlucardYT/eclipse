pragma ComponentBehavior: Bound

import QtQuick

import qs.services
import qs.modules.widgets.ii

AbstractBackgroundWidget {
    id: root

    configEntryName: "clock_type_stack"

    visibleWhenLocked: root.lockBehavior === "keep" || root.lockBehavior === "custom"
                    || root.lockBehavior === "center"
                    || root.lockBehavior === "lockOnly"
                    || (Config.options.lock.centerWidget === "clock_type_stack")

    opacity: {
        if (root.lockBehavior === "lockOnly")
            return GlobalStates.screenLocked ? 1 : 0;
        if (GlobalStates.screenLocked && !visibleWhenLocked)
            return 0;
        return 1;
    }

    readonly property var options: Config.options?.background?.widgets?.clock_type_stack ?? ({})
    readonly property real contentScale: (root.options?.widgetSize ?? 100) / 100.0
    readonly property bool heavyTop: root.options?.heavyTop ?? true

    readonly property real designWidth: 240
    readonly property real designHeight: 492
    readonly property real padding: 18
    readonly property real bandHeight: 34
    readonly property real digitStep: (root.designHeight - root.padding * 2 - root.bandHeight) / 4
    readonly property real digitSize: Math.round(root.digitStep * 1.24)
    readonly property real capOffset: 0.23
    readonly property var weights: root.heavyTop ? [920, 680, 420, 150] : [150, 420, 680, 920]

    implicitWidth: root.designWidth * root.contentScale
    implicitHeight: root.designHeight * root.contentScale

    readonly property date now: DateTime.clock.date
    readonly property string digits: DateTime.hours.padStart(2, "0") + DateTime.minutes

    Item {
        anchors.centerIn: parent
        width: root.designWidth
        height: root.designHeight
        scale: root.contentScale

        TypeClockFrame {
            anchors.fill: parent
            showBackground: root.options?.showBackground ?? true
            textShadow: root.options?.textShadow ?? true

            Repeater {
                model: 4

                delegate: Text {
                    required property int index
                    readonly property real slotTop: root.padding + index * root.digitStep + (index >= 2 ? root.bandHeight : 0)
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: slotTop + (root.digitStep - root.digitSize * 0.74) / 2 - root.digitSize * root.capOffset
                    text: root.digits.charAt(index)
                    color: index < 2 ? WidgetColorScheme.accentColor : WidgetColorScheme.textColorOnBg
                    font.family: Appearance.font.family.main
                    font.pixelSize: root.digitSize
                    font.variableAxes: ({ "wght": root.weights[index], "wdth": 151, "ROND": 100, "opsz": 144 })
                    renderType: Text.QtRendering
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.padding + root.digitStep * 2 + (root.bandHeight - height) / 2
                height: 22
                spacing: 8

                MaterialShape {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitSize: 20
                    shape: MaterialShape.Shape.Sunny
                    color: WidgetColorScheme.accentColor
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Qt.locale().toString(root.now, "ddd dd").replace(".", "").toUpperCase()
                    color: WidgetColorScheme.subtextColorOnBg
                    font.family: Appearance.font.family.monospace
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    font.letterSpacing: 1.5
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: DateTime.use12HourClock
                    text: DateTime.meridiem.toUpperCase()
                    color: WidgetColorScheme.accentColor
                    font.family: Appearance.font.family.monospace
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    font.letterSpacing: 1.5
                }
            }
        }
    }
}
