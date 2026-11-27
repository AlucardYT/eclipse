pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.effects
import qs.services
import qs.i18n

// Conteúdo do teclado virtual: botões do lado (fixar, modo, fechar), barra de sugestões
// e as teclas. Nada aqui pega o foco do teclado.
Item {
    id: root

    readonly property real unit: 58
    readonly property real keyH: 50
    readonly property real gap: 6

    implicitWidth: bg.implicitWidth
    implicitHeight: bg.implicitHeight

    HoverHandler {
        onHoveredChanged: Osk.hovered = hovered
    }

    Elevation {
        anchors.fill: bg
        radius: bg.radius
        level: 3
    }

    Surface {
        id: bg

        implicitWidth: layout.implicitWidth + Tokens.padding.large * 2
        implicitHeight: layout.implicitHeight + Tokens.padding.large * 2
        radius: Tokens.rounding.extraLarge

        RowLayout {
            id: layout

            anchors.centerIn: parent
            spacing: Tokens.spacing.medium

            // Coluna do lado, como no end-4
            ColumnLayout {
                Layout.alignment: Qt.AlignTop
                Layout.fillHeight: true
                spacing: Tokens.spacing.small

                SideButton {
                    icon: "push_pin"
                    active: Osk.pinned
                    tip: Osk.pinned ? Tr.tr("Solto (por cima das janelas)") : Tr.tr("Fixar (empurra as janelas pra cima)")
                    onClicked: Osk.pinned = !Osk.pinned
                }

                SideButton {
                    icon: Osk.mode === "sempre" ? "text_select_start" : Osk.mode === "controle" ? "sports_esports" : "do_not_touch"
                    active: Osk.mode !== "nunca"
                    tip: Osk.mode === "sempre" ? Tr.tr("Abre sozinho em campos de texto") : Osk.mode === "controle" ? Tr.tr("Abre sozinho só se o controle foi usado") : Tr.tr("Só abre pelo atalho (Super+Ctrl+/ ou RS 2× no controle)")
                    onClicked: Osk.mode = Osk.mode === "sempre" ? "controle" : Osk.mode === "controle" ? "nunca" : "sempre"
                }

                SideButton {
                    label: Osk.lang.toUpperCase()
                    tip: Osk.lang === "pt" ? Tr.tr("Sugestões em português") : Tr.tr("Sugestões em inglês")
                    onClicked: Osk.lang = Osk.lang === "pt" ? "en" : "pt"
                }

                Item {
                    Layout.fillHeight: true
                }

                SideButton {
                    icon: "keyboard_hide"
                    tip: Tr.tr("Fechar")
                    onClicked: Osk.hide()
                }
            }

            ColumnLayout {
                spacing: root.gap

                // Sugestões de palavras
                Item {
                    Layout.preferredWidth: root.unit * 12 - root.gap
                    implicitHeight: 40

                    RowLayout {
                        anchors.fill: parent
                        spacing: root.gap
                        visible: Osk.suggestions.length > 0

                        Repeater {
                            model: 3

                            Suggestion {
                                required property int index

                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                word: Osk.suggestions[index] ?? ""
                                main: index === 0
                                selected: Osk.padUsed && Osk.selRow === -1 && Osk.selCol === index
                            }
                        }
                    }

                    // sem sugestão: o que está acontecendo
                    StyledText {
                        anchors.centerIn: parent
                        visible: Osk.suggestions.length === 0
                        text: Osk.deadKey ? Tr.tr("Acento %1: escolha a letra").arg(Osk.deadKey) : Osk.sensitive ? Tr.tr("Campo de senha: sem sugestões") : !Osk.daemonOk ? Tr.tr("eclipse-osk não está rodando") : Osk.fieldActive ? Tr.tr("Digite para ver sugestões") : Tr.tr("Nenhum campo de texto focado: digitando direto na janela")
                        color: Colours.palette.m3outline
                        font: Tokens.font.body.small
                    }
                }

                Repeater {
                    model: Osk.rows

                    Row {
                        id: keyRow

                        required property var modelData
                        required property int index

                        spacing: root.gap

                        Repeater {
                            model: keyRow.modelData

                            Key {
                                required property var modelData
                                required property int index

                                spec: modelData
                                row: keyRow.index
                                col: index
                            }
                        }
                    }
                }

                // Dica dos botões do controle (aparece depois de usar o controle)
                Row {
                    Layout.alignment: Qt.AlignRight
                    opacity: Osk.padUsed ? 1 : 0
                    spacing: Tokens.spacing.medium

                    Behavior on opacity {
                        Anim {
                            type: Anim.DefaultEffects
                        }
                    }

                    Repeater {
                        model: [["A", Tr.tr("tecla")], ["B", "⌫"], ["X", Tr.tr("espaço")], ["Y", "⇧"], ["LB RB", Tr.tr("cursor")], ["Menu", "↵"], ["View", "?123"], ["RS", Tr.tr("mover")], ["RS 2×", Tr.tr("fechar")]]

                        Row {
                            id: hintItem

                            required property var modelData

                            spacing: Tokens.spacing.extraSmall

                            StyledRect {
                                anchors.verticalCenter: parent.verticalCenter
                                implicitWidth: Math.max(implicitHeight, btnText.implicitWidth + Tokens.padding.small * 1.5)
                                implicitHeight: btnText.implicitHeight + Tokens.padding.extraSmall
                                radius: Tokens.rounding.full
                                color: Colours.palette.m3secondaryContainer

                                StyledText {
                                    id: btnText

                                    anchors.centerIn: parent
                                    text: hintItem.modelData[0]
                                    color: Colours.palette.m3onSecondaryContainer
                                    font: Tokens.font.label.small
                                }
                            }

                            StyledText {
                                anchors.verticalCenter: parent.verticalCenter
                                text: hintItem.modelData[1]
                                color: Colours.palette.m3onSurfaceVariant
                                font: Tokens.font.label.small
                            }
                        }
                    }
                }
            }
        }
    }

    component SideButton: Item {
        id: sb

        property string icon
        property string label
        property bool active
        property string tip

        signal clicked

        implicitWidth: 44
        implicitHeight: 44

        StyledRect {
            anchors.fill: parent
            radius: sb.active ? Tokens.rounding.large : Tokens.rounding.full
            color: sb.active ? Colours.palette.m3primaryContainer : "transparent"

            Behavior on radius {
                Anim {}
            }
        }

        StateLayer {
            radius: sb.active ? Tokens.rounding.large : Tokens.rounding.full
            color: sb.active ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
            onClicked: {
                Osk.padUsed = false;
                sb.clicked();
            }
        }

        StyledText {
            anchors.centerIn: parent
            visible: !sb.icon
            text: sb.label
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.large
        }

        MaterialIcon {
            anchors.centerIn: parent
            visible: !!sb.icon
            text: sb.icon
            fill: sb.active ? 1 : 0
            color: sb.active ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
            fontStyle: Tokens.font.icon.medium
        }

        // dica ao passar o mouse
        StyledRect {
            opacity: hover.hovered ? 1 : 0
            visible: opacity > 0
            anchors.left: parent.right
            anchors.leftMargin: Tokens.spacing.small
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: tipText.implicitWidth + Tokens.padding.large * 2
            implicitHeight: tipText.implicitHeight + Tokens.padding.small * 2
            radius: Tokens.rounding.full
            color: Colours.palette.m3inverseSurface
            z: 10

            StyledText {
                id: tipText

                anchors.centerIn: parent
                text: sb.tip
                color: Colours.palette.m3inverseOnSurface
                font: Tokens.font.label.medium
            }

            Behavior on opacity {
                Anim {
                    type: Anim.FastEffects
                }
            }
        }

        HoverHandler {
            id: hover
        }
    }

    component Suggestion: Item {
        id: sug

        property string word
        property bool main
        property bool selected

        opacity: word ? 1 : 0

        StyledRect {
            anchors.fill: parent
            radius: Tokens.rounding.full
            color: sug.selected ? Colours.palette.m3primary : sug.main ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHigh

            Behavior on color {
                CAnim {}
            }
        }

        StateLayer {
            radius: Tokens.rounding.full
            color: sug.selected ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
            disabled: !sug.word
            onClicked: {
                Osk.padUsed = false;
                Osk.accept(sug.word);
            }
        }

        StyledText {
            anchors.centerIn: parent
            width: parent.width - 20
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: sug.word
            color: sug.selected ? Colours.palette.m3onPrimary : sug.main ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
            font.family: Tokens.font.body.medium.family
            font.pointSize: Tokens.font.body.medium.pointSize
            font.weight: sug.main ? Font.DemiBold : Font.Normal
        }
    }

    component Key: Item {
        id: keyItem

        property var spec
        property int row
        property int col

        readonly property bool special: keyItem.spec.t !== "char"
        readonly property bool toggled: (keyItem.spec.t === "shift" && Osk.upper) || (keyItem.spec.t === "dead" && Osk.deadKey === keyItem.spec.c) || (keyItem.spec.t === "layer" && Osk.layer === 1)
        readonly property bool selected: Osk.padUsed && Osk.selRow === row && Osk.selCol === col
        readonly property bool accent: keyItem.spec.t === "enter"
        readonly property bool down: area.pressed || flash.running

        width: root.unit * keyItem.spec.w - root.gap
        height: root.keyH
        z: selected ? 2 : 0

        readonly property string label: {
            switch (keyItem.spec.t) {
            case "char":
            case "dead":
                return Osk.upper && keyItem.spec.t === "char" ? keyItem.spec.c.toUpperCase() : keyItem.spec.c;
            case "space":
                return Osk.layer ? "" : Osk.lang === "pt" ? "Português" : "English";
            case "layer":
                return Osk.layer ? "ABC" : "?123";
            default:
                return "";
            }
        }
        readonly property string icon: ({
                back: "backspace",
                enter: "keyboard_return",
                shift: Osk.caps ? "keyboard_capslock_badge" : "shift",
                left: "chevron_left",
                right: "chevron_right",
                hide: "keyboard_hide",
                tab: "keyboard_tab"
            })[keyItem.spec.t] ?? ""

        // tecla apertada pelo controle pisca igual ao clique
        Timer {
            id: flash

            interval: 110
        }

        Connections {
            target: Osk

            function onPadActionDone(r: int, c: int): void {
                if (r === keyItem.row && c === keyItem.col)
                    flash.restart();
            }
        }

        StyledRect {
            id: face

            anchors.fill: parent
            radius: keyItem.down ? Tokens.rounding.small : Tokens.rounding.medium
            color: keyItem.toggled ? Colours.palette.m3primary : keyItem.accent ? Colours.palette.m3tertiaryContainer : keyItem.special ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHighest
            scale: keyItem.down ? 0.92 : keyItem.selected ? 1.06 : 1
            border.width: keyItem.selected ? 2 : 0
            border.color: Colours.palette.m3primary

            Behavior on radius {
                Anim {
                    type: Anim.FastSpatial
                }
            }
            Behavior on scale {
                Anim {
                    type: Anim.FastSpatial
                }
            }
            Behavior on color {
                CAnim {}
            }

            // camada de hover/pressionado
            StyledRect {
                anchors.fill: parent
                radius: parent.radius
                color: keyItem.toggled ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                opacity: keyItem.down ? Sunrice.states.pressed : area.containsMouse ? Sunrice.states.hover : 0

                Behavior on opacity {
                    Anim {
                        type: Anim.FastEffects
                    }
                }
            }
        }

        StyledText {
            anchors.centerIn: face
            visible: !keyItem.icon
            text: keyItem.label
            color: keyItem.toggled ? Colours.palette.m3onPrimary : keyItem.special ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
            font.family: Tokens.font.body.large.family
            font.pointSize: keyItem.spec.t === "space" || keyItem.spec.t === "layer" ? Tokens.font.body.medium.pointSize : Tokens.font.body.large.pointSize * 1.1
            opacity: keyItem.spec.t === "space" ? 0.7 : 1
            scale: face.scale
        }

        MaterialIcon {
            anchors.centerIn: face
            visible: !!keyItem.icon
            text: keyItem.icon
            fill: keyItem.toggled ? 1 : 0
            color: keyItem.toggled ? Colours.palette.m3onPrimary : keyItem.accent ? Colours.palette.m3onTertiaryContainer : Colours.palette.m3onSecondaryContainer
            fontStyle: Tokens.font.icon.medium
            scale: face.scale
        }

        MouseArea {
            id: area

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPressed: {
                Osk.padUsed = false;
                Osk.press(keyItem.spec);
                if (keyItem.spec.t === "back")
                    holdTimer.restart();
            }
            onReleased: holdTimer.stop()
            onCanceled: holdTimer.stop()

            // segurar o apagar repete
            Timer {
                id: holdTimer

                interval: 400
                repeat: true
                onTriggered: {
                    interval = 60;
                    Osk.backspace();
                }
                onRunningChanged: if (!running)
                    interval = 400
            }
        }
    }
}
