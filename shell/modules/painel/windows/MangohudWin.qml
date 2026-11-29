pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.painel
import qs.i18n

// Editor da aparência do HUD do MangoHud (FPS no jogo). Salva em painel.json → roda o hook
// hooks.d/mangohud, que escreve MangoHud.conf com as cores do wallpaper; o MangoHud relê sozinho.
ColumnLayout {
    id: root

    readonly property var h: PainelConfig.mangohud ?? {}
    readonly property var positions: ["top-left", "top-center", "top-right", "middle-left", "", "middle-right", "bottom-left", "bottom-center", "bottom-right"]
    readonly property var items: [
        { key: "fps", label: Tr.tr("FPS") },
        { key: "frametime", label: Tr.tr("Frametime graph") },
        { key: "cpu", label: Tr.tr("CPU") },
        { key: "gpu", label: Tr.tr("GPU") },
        { key: "temps", label: Tr.tr("Temperatures") },
        { key: "ram", label: Tr.tr("RAM") },
        { key: "vram", label: Tr.tr("VRAM") }
    ]

    function set(patch: var): void {
        PainelConfig.setMangohud(patch);
        apply.restart();
    }

    spacing: Tokens.spacing.medium

    // espera a config ser salva (300 ms) antes de gerar o MangoHud.conf
    Timer {
        id: apply

        interval: 600
        onTriggered: hook.running = true
    }

    Process {
        id: hook

        command: [`${Quickshell.env("HOME")}/.config/eclipse/hooks.d/mangohud`, `${Quickshell.env("HOME")}/.local/state/eclipse/scheme.json`]
    }

    RowLayout {
        spacing: Tokens.spacing.small

        StyledSwitch {
            checked: root.h.show !== false
            onToggled: root.set({ show: checked })
        }

        ColumnLayout {
            spacing: 0

            StyledText {
                text: Tr.tr("Show the HUD in games")
                font: Tokens.font.body.medium
            }

            StyledText {
                text: Tr.tr("Games opened with MangoHud · Right Shift + F12 toggles")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.small
            }
        }
    }

    RowLayout {
        spacing: Tokens.spacing.large

        // posição na tela (3x3, o meio não existe no MangoHud)
        GridLayout {
            columns: 3
            rowSpacing: 4
            columnSpacing: 4

            Repeater {
                model: root.positions

                delegate: StyledRect {
                    id: pos

                    required property string modelData
                    readonly property bool sel: root.h.position === modelData

                    implicitWidth: 34
                    implicitHeight: 22
                    radius: Tokens.rounding.small
                    opacity: modelData ? 1 : 0
                    color: sel ? Colours.palette.m3primary : Colours.layer(Colours.palette.m3surfaceContainer, 2)

                    StateLayer {
                        visible: pos.modelData !== ""
                        radius: pos.radius
                        color: pos.sel ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                        onClicked: root.set({ position: pos.modelData })
                    }
                }
            }
        }

        ColumnLayout {
            spacing: Tokens.spacing.small

            RowLayout {
                spacing: Tokens.spacing.small

                IconTextButton {
                    icon: "view_column"
                    text: Tr.tr("Horizontal")
                    type: IconTextButton.Tonal
                    isToggle: true
                    checked: root.h.horizontal !== false
                    onClicked: root.set({ horizontal: true })
                }

                IconTextButton {
                    icon: "view_agenda"
                    text: Tr.tr("Vertical")
                    type: IconTextButton.Tonal
                    isToggle: true
                    checked: root.h.horizontal === false
                    onClicked: root.set({ horizontal: false })
                }
            }

            HudSlider {
                label: Tr.tr("Font")
                key: "fontSize"
                from: 12
                to: 32
                shown: Math.round(root.h.fontSize ?? 18)
            }

            HudSlider {
                label: Tr.trCtx("Background", "widget fill")
                key: "alpha"
                from: 0
                to: 1
                shown: Math.round((root.h.alpha ?? 0.6) * 100) + "%"
            }
        }
    }

    Flow {
        Layout.fillWidth: true
        Layout.preferredWidth: 420
        spacing: Tokens.spacing.extraSmall

        Repeater {
            model: root.items

            delegate: IconTextButton {
                required property var modelData

                icon: root.h[modelData.key] ? "check" : "add"
                text: modelData.label
                type: IconTextButton.Tonal
                isToggle: true
                checked: !!root.h[modelData.key]
                onClicked: root.set({ [modelData.key]: !root.h[modelData.key] })
            }
        }
    }

    Item {
        implicitHeight: 1
    }

    component HudSlider: RowLayout {
        id: hs

        property string label
        property string key
        property real from
        property real to
        property var shown

        spacing: Tokens.spacing.small

        StyledText {
            Layout.preferredWidth: 46
            text: hs.label
            font: Tokens.font.label.large
        }

        StyledSlider {
            Layout.preferredWidth: 150
            from: hs.from
            to: hs.to
            value: root.h[hs.key] ?? hs.from
            // o StyledSlider avisa por interaction(posição 0–1), não por moved
            onInteraction: v => {
                const val = hs.from + v * (hs.to - hs.from);
                root.set({ [hs.key]: hs.key === "alpha" ? Math.round(val * 100) / 100 : Math.round(val) });
            }
        }

        StyledText {
            Layout.preferredWidth: 36
            horizontalAlignment: Text.AlignRight
            text: hs.shown
            font: Tokens.font.mono.small
        }
    }
}
