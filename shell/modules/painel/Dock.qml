pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

// Dock de baixo: um ícone por botão de alternar (como a barra do overlay do end-4).
// Nome e estado aparecem num balão ao passar o mouse.
Card {
    id: root

    property var hoverTile: null
    property Item hoverItem: null

    function subtitle(id: string): string {
        const on = Painel.tileOn(id);
        switch (id) {
        case "musica":
            return Players.active?.trackTitle || Tr.tr("Nothing playing");
        case "gravar":
            return Recorder.running ? (Recorder.paused ? Tr.tr("Paused") : Tr.trCtx("Recording", "recorder state")) : Tr.tr("Ready");
        case "elo":
            return !Elo.running ? Tr.tr("Disconnected") : Elo.connected ? (Elo.name || Tr.tr("Connected")) : Tr.tr("No phone");
        case "modojogo":
            return on ? Tr.tr("On") : Tr.tr("Off");
        case "clipes":
            return Vice.ready ? Tr.tr("Keeping the replay") : Vice.running ? Tr.tr("Vice starting…") : Tr.tr("Vice off");
        case "mira":
            return PainelConfig.button("mira") ? Tr.tr("Crosshair on screen") : Tr.tr("Crosshair off");
        default:
            return on ? (PainelConfig.win(id).pinned ? Tr.tr("Pinned") : Tr.trCtx("Open", "window state")) : Tr.tr("Closed");
        }
    }

    radius: Tokens.rounding.full
    implicitWidth: row.implicitWidth + Tokens.padding.medium * 2
    implicitHeight: row.implicitHeight + Tokens.padding.medium * 2

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.small

        Repeater {
            model: Painel.tiles

            delegate: IconButton {
                id: btn

                required property var modelData

                icon: modelData.icon
                type: IconButton.Tonal
                isToggle: true
                checked: Painel.tileOn(modelData.id)
                font: Tokens.font.icon.large
                padding: Tokens.padding.medium
                onClicked: Painel.toggleTile(modelData.id)
                onHoveredChanged: {
                    if (hovered) {
                        root.hoverTile = modelData;
                        root.hoverItem = btn;
                    } else if (root.hoverItem === btn) {
                        root.hoverTile = null;
                        root.hoverItem = null;
                    }
                }

                // função da fase 2 (só guarda o estado)
                StyledRect {
                    visible: !!btn.modelData.soon
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Tokens.spacing.extraSmall
                    implicitWidth: Tokens.spacing.small * 0.75
                    implicitHeight: Tokens.spacing.small * 0.75
                    radius: Tokens.rounding.full
                    color: Colours.palette.m3tertiary
                }
            }
        }
    }

    // balão com nome + estado acima do ícone
    StyledRect {
        id: tip

        property var shownTile
        property Item shownItem
        readonly property real targetX: shownItem ? row.x + shownItem.x + shownItem.width / 2 - width / 2 : 0

        opacity: root.hoverTile ? 1 : 0
        visible: opacity > 0
        x: Math.max(0, Math.min(root.width - width, targetX))
        y: -height - Tokens.spacing.small
        implicitWidth: tipCol.implicitWidth + Tokens.padding.large * 2
        implicitHeight: tipCol.implicitHeight + Tokens.padding.small * 2
        radius: Tokens.rounding.medium
        color: Colours.palette.m3inverseSurface

        Connections {
            target: root

            function onHoverTileChanged(): void {
                if (root.hoverTile)
                    tip.shownTile = root.hoverTile;
            }

            function onHoverItemChanged(): void {
                if (root.hoverItem)
                    tip.shownItem = root.hoverItem;
            }
        }

        Behavior on opacity {
            Anim {
                type: Anim.FastEffects
            }
        }

        ColumnLayout {
            id: tipCol

            anchors.centerIn: parent
            spacing: 0

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: (tip.shownTile?.label ?? "") + (tip.shownTile?.soon ? " · " + Tr.tr("soon") : "")
                color: Colours.palette.m3inverseOnSurface
                font: Tokens.font.label.large
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: tip.shownTile ? root.subtitle(tip.shownTile.id) : ""
                color: Qt.alpha(Colours.palette.m3inverseOnSurface, 0.75)
                font: Tokens.font.label.small
            }
        }
    }
}
