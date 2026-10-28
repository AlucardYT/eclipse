pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Disposição das telas em miniatura: arraste para mudar a posição (encaixa na borda das outras)
ConnectedRect {
    id: root

    readonly property var names: Telas.placed(Telas.draft).sort()
    readonly property var box: {
        if (names.length === 0)
            return { x: 0, y: 0, w: 1920, h: 1080 };
        const rs = names.map(n => Telas.rect(Telas.draft, n));
        const x = Math.min(...rs.map(r => r.x)), y = Math.min(...rs.map(r => r.y));
        return { x, y, w: Math.max(...rs.map(r => r.x + r.w)) - x, h: Math.max(...rs.map(r => r.y + r.h)) - y };
    }

    // congelado durante o arraste para a miniatura não "fugir" do mouse
    property bool dragging
    property real frozenFactor: 1
    readonly property real liveFactor: Math.min(area.width / (box.w * 1.35), area.height / (box.h * 1.25))
    readonly property real factor: dragging ? frozenFactor : liveFactor
    property real frozenOx
    property real frozenOy
    readonly property real ox: dragging ? frozenOx : (area.width - box.w * factor) / 2 - box.x * factor
    readonly property real oy: dragging ? frozenOy : (area.height - box.h * factor) / 2 - box.y * factor

    Layout.fillWidth: true
    implicitHeight: 280

    Item {
        id: area

        anchors.fill: parent
        anchors.margins: Tokens.padding.large

        Repeater {
            model: root.names

            delegate: StyledRect {
                id: mon

                required property string modelData
                readonly property var cfg: Telas.draft[modelData]
                readonly property var r: Telas.rect(Telas.draft, modelData)
                readonly property bool selected: Telas.selected === modelData
                readonly property var mode: Telas.parseMode(cfg.mode)
                property real dx
                property real dy

                x: root.ox + r.x * root.factor + dx
                y: root.oy + r.y * root.factor + dy
                width: r.w * root.factor
                height: r.h * root.factor
                z: mouse.pressed ? 2 : selected ? 1 : 0
                radius: Tokens.rounding.medium
                color: selected ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHighest
                border.width: selected ? 2 : 1
                border.color: selected ? Colours.palette.m3primary : Colours.palette.m3outlineVariant

                Behavior on x {
                    enabled: !mouse.pressed
                    Anim {}
                }
                Behavior on y {
                    enabled: !mouse.pressed
                    Anim {}
                }
                Behavior on width {
                    Anim {}
                }
                Behavior on height {
                    Anim {}
                }

                Column {
                    anchors.centerIn: parent
                    width: parent.width - Tokens.padding.medium * 2
                    spacing: 0

                    StyledText {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: mon.modelData
                        color: mon.selected ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
                        font: Tokens.font.title.small
                        elide: Text.ElideRight
                    }

                    StyledText {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        visible: mon.height > 70
                        text: mon.mode ? `${mon.mode.w}×${mon.mode.h} · ${Math.round(mon.cfg.scale * 100)}%` : ""
                        color: mon.selected ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3outline
                        font: Tokens.font.label.small
                        elide: Text.ElideRight
                    }
                }

                MouseArea {
                    id: mouse

                    property point start

                    anchors.fill: parent
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    enabled: !Telas.pending

                    onPressed: e => {
                        Telas.selected = mon.modelData;
                        root.frozenFactor = root.liveFactor;
                        root.frozenOx = root.ox;
                        root.frozenOy = root.oy;
                        root.dragging = true;
                        start = mapToItem(area, e.x, e.y);
                    }
                    onPositionChanged: e => {
                        const p = mapToItem(area, e.x, e.y);
                        mon.dx = p.x - start.x;
                        mon.dy = Telas.lockRow ? 0 : p.y - start.y;
                    }
                    onReleased: {
                        const moved = Math.abs(mon.dx) + Math.abs(mon.dy) > 3;
                        const lx = (mon.x - root.ox) / root.factor;
                        const ly = (mon.y - root.oy) / root.factor;
                        mon.dx = 0;
                        mon.dy = 0;
                        if (moved && Telas.lockRow)
                            Telas.reorderRow(mon.modelData, lx);
                        else if (moved)
                            Telas.moveTo(mon.modelData, lx, ly);
                        root.dragging = false;
                    }
                }
            }
        }

        StyledText {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            visible: root.names.length > 1
            text: Telas.lockRow ? Tr.tr("Arraste para mudar a ordem (cadeado: só na horizontal)") : Tr.tr("Arraste as telas para mudar a posição")
            color: Colours.palette.m3outline
            font: Tokens.font.label.small
        }

        IconButton {
            anchors.right: parent.right
            anchors.top: parent.top
            visible: root.names.length > 1
            icon: Telas.lockRow ? "lock" : "lock_open"
            type: IconButton.Tonal
            isToggle: true
            checked: Telas.lockRow
            onClicked: Telas.lockRow = !Telas.lockRow
        }
    }
}
