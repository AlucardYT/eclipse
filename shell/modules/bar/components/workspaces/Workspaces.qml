pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.effects
import qs.services

StyledClippingRect {
    id: root

    required property ShellScreen screen
    required property bool fullscreen

    readonly property bool onSpecial: (GlobalConfig.bar.workspaces.perMonitorWorkspaces ? Hypr.monitorFor(screen) : Hypr.focusedMonitor)?.lastIpcObject.specialWorkspace?.name !== ""
    readonly property int activeWsId: GlobalConfig.bar.workspaces.perMonitorWorkspaces ? (Hypr.monitorFor(screen).activeWorkspace?.id ?? 1) : Hypr.activeWsId

    readonly property var occupied: {
        const occ = {};
        for (const ws of Hypr.workspaces.values)
            occ[ws.id] = ws.lastIpcObject.windows > 0;
        return occ;
    }
    readonly property int groupOffset: Math.floor((activeWsId - 1) / Config.bar.workspaces.shown) * Config.bar.workspaces.shown

    property real blur: onSpecial ? 1 : 0

    readonly property bool isHorizontal: Config.bar.position === "top" || Config.bar.position === "bottom"

    readonly property real baseLength: (isHorizontal ? layout.implicitWidth : layout.implicitHeight) + Tokens.padding.small
    readonly property real peekLength: 5 * (Tokens.sizes.bar.innerWidth - Tokens.padding.small) + 4 * Math.floor(Tokens.spacing.small) + Tokens.padding.small
    property real peekExtra: musicPeek.open && Config.bar.workspaces.shown < 3 ? Math.max(0, peekLength - baseLength) : 0

    implicitWidth: isHorizontal ? baseLength + peekExtra : Tokens.sizes.bar.innerWidth
    implicitHeight: isHorizontal ? Tokens.sizes.bar.innerWidth : baseLength + peekExtra

    color: Colours.tPalette.m3surfaceContainer
    radius: Tokens.rounding.full

    Item {
        anchors.fill: parent
        scale: root.onSpecial ? 0.8 : 1
        opacity: root.onSpecial ? 0.5 : musicPeek.open ? 0 : 1
        visible: !root.fullscreen

        layer.enabled: root.blur > 0
        layer.effect: MultiEffect {
            blurEnabled: true
            blur: root.blur
            blurMax: 32
        }

        Loader {
            asynchronous: true
            active: Config.bar.workspaces.occupiedBg

            anchors.fill: parent
            anchors.margins: Tokens.padding.extraSmall

            sourceComponent: OccupiedBg {
                workspaces: workspaces
                occupied: root.occupied
                groupOffset: root.groupOffset
            }
        }

        GridLayout {
            id: layout

            anchors.centerIn: parent
            columns: isHorizontal ? -1 : 1
            rows: isHorizontal ? 1 : -1
            flow: isHorizontal ? GridLayout.LeftToRight : GridLayout.TopToBottom
            columnSpacing: Math.floor(Tokens.spacing.small)
            rowSpacing: Math.floor(Tokens.spacing.small)

            Repeater {
                id: workspaces

                model: Config.bar.workspaces.shown

                Workspace {
                    activeWsId: root.activeWsId
                    occupied: root.occupied
                    groupOffset: root.groupOffset
                }
            }
        }

        AccentGlow {
            target: indicatorLoader.item
            origin: Qt.point(indicatorLoader.x, indicatorLoader.y)
            strength: 0.8
        }

        Loader {
            id: indicatorLoader

            asynchronous: true
            anchors.horizontalCenter: isHorizontal ? undefined : parent.horizontalCenter
            anchors.verticalCenter: isHorizontal ? parent.verticalCenter : undefined
            active: Config.bar.workspaces.activeIndicator

            sourceComponent: ActiveIndicator {
                activeWsId: root.activeWsId
                workspaces: workspaces
                mask: layout
                fullscreen: root.fullscreen
            }
        }

        MouseArea {
            anchors.fill: layout
            onClicked: event => {
                const ws = (layout.childAt(event.x, event.y) as Workspace)?.ws;
                if (!ws)
                    return;
                if (Hypr.activeWsId !== ws)
                    Hypr.dispatch(Hypr.usingLua ? `hl.dsp.focus({ workspace = "${ws}" })` : `workspace ${ws}`);
                else
                    Hypr.dispatch(Hypr.usingLua ? 'hl.dsp.workspace.toggle_special("special")' : "togglespecialworkspace special");
            }
        }

        Behavior on scale {
            Anim {}
        }

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }
    }

    MusicPeek {
        id: musicPeek

        anchors.fill: parent
        anchors.margins: Tokens.padding.small / 2
        isHorizontal: root.isHorizontal
        blocked: root.fullscreen
        special: root.onSpecial
        originStart: {
            if (root.onSpecial && specialWs.item)
                return (root.isHorizontal ? specialWs.x : specialWs.y) + specialWs.item.indicatorStart - anchors.margins;
            if (indicatorLoader.item)
                return (root.isHorizontal ? indicatorLoader.item.x : indicatorLoader.item.y) - anchors.margins;
            return (root.baseLength - Tokens.sizes.bar.innerWidth) / 2;
        }
        originLength: {
            if (root.onSpecial && specialWs.item)
                return specialWs.item.indicatorSize;
            if (indicatorLoader.item)
                return root.isHorizontal ? indicatorLoader.item.width : indicatorLoader.item.height;
            return 0;
        }
    }

    Loader {
        id: specialWs

        asynchronous: true

        anchors.fill: parent
        anchors.margins: Tokens.padding.extraSmall

        active: opacity > 0 || root.onSpecial

        scale: root.onSpecial ? 1 : 0.5
        opacity: root.onSpecial && !musicPeek.open ? 1 : 0

        sourceComponent: SpecialWorkspaces {
            screen: root.screen
        }

        Behavior on scale {
            Anim {}
        }

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }
    }

    Behavior on peekExtra {
        Anim {
            type: musicPeek.open ? Anim.DefaultSpatial : Anim.Emphasized
        }
    }

    Behavior on blur {
        Anim {
            type: Anim.StandardSmall
        }
    }
}
