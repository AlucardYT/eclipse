import QtQuick

import qs.services
import qs.modules.widgets.ii

AbstractBackgroundWidget {
    id: root

    property real designWidth: 240
    property real designHeight: 240
    property bool showCard: true
    property color cardColor: WidgetColorScheme.tintBackground(WidgetColorScheme.cardBgColor)
    property real cardRadius: Appearance.rounding.large
    default property alias content: contentBox.data
    readonly property alias contentItem: contentBox

    visibleWhenLocked: root.lockBehavior === "keep" || root.lockBehavior === "custom"
                    || root.lockBehavior === "center"
                    || root.lockBehavior === "lockOnly"
                    || (Config.options.lock.centerWidget === root.configEntryName)

    opacity: {
        if (root.lockBehavior === "lockOnly")
            return GlobalStates.screenLocked ? 1 : 0;
        if (GlobalStates.screenLocked && !visibleWhenLocked)
            return 0;
        return 1;
    }

    readonly property var options: Config.options?.background?.widgets?.[root.configEntryName] ?? ({})
    readonly property real contentScale: (root.options?.widgetSize ?? 100) / 100.0
    readonly property bool actionsEnabled: !root.isPreview

    function contentOn(fill) {
        const lum = c => 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;
        const a = WidgetColorScheme.textColorOnBg;
        const b = WidgetColorScheme.cardBgColor;
        return Math.abs(lum(a) - lum(fill)) >= Math.abs(lum(b) - lum(fill)) ? a : b;
    }

    signal cardTapped(point at)
    property bool _movedSincePress: false
    onIsDraggingChanged: {
        if (root.isDragging)
            root._movedSincePress = true;
        else
            Qt.callLater(() => root._movedSincePress = false);
    }
    onClicked: mouse => {
        if (mouse.button !== Qt.LeftButton || root._movedSincePress || !root.actionsEnabled || root.editModeActive)
            return;
        root.cardTapped(contentBox.mapFromItem(root, mouse.x, mouse.y));
    }

    function pill(height) {
        return Appearance.rounding.scale === 0 ? 0 : height / 2;
    }

    implicitWidth: root.designWidth * root.contentScale
    implicitHeight: root.designHeight * root.contentScale

    Item {
        anchors.centerIn: parent
        width: root.designWidth
        height: root.designHeight
        scale: root.contentScale

        StyledRectangularShadow {
            target: card
            visible: root.showCard && (Config.options.background.widgets.enableShadows ?? true)
        }

        Rectangle {
            id: card
            anchors.fill: parent
            visible: root.showCard
            radius: root.cardRadius
            color: root.cardColor

            Behavior on color {
                animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
            }
        }

        Item {
            id: contentBox
            anchors.fill: parent
        }

        MouseArea {
            anchors.fill: parent
            z: 100
            visible: root.isPreview
            hoverEnabled: true
            acceptedButtons: Qt.AllButtons
        }
    }
}
