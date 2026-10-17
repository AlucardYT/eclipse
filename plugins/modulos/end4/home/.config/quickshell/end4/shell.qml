//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000

// Versão reduzida do shell "ii" do end-4/dots-hyprland.
// Roda junto com o Caelestia e carrega apenas:
//   - Cheatsheet (Super + /)
//   - Relógio do fundo (sem desenhar wallpaper; o Caelestia cuida disso)
// Cores vêm de ~/.local/state/caelestia/scheme.json (ver services/MaterialThemeLoader.qml)

import "modules/common"
import "services"

import QtQuick
import Quickshell

import qs.modules.ii.background
import qs.modules.ii.cheatsheet

ShellRoot {
    Component.onCompleted: MaterialThemeLoader.reapplyTheme()

    // Fontes do relógio carregadas só neste processo. Instalar a Google Sans Flex no sistema
    // conflita com a cópia embutida no Caelestia e embaralha o texto dele.
    Instantiator {
        model: ["GoogleSansFlex.ttf", "Nunito.ttf", "Nunito-Italic.ttf", "SpaceGrotesk.ttf"]
        delegate: FontLoader {
            required property string modelData
            source: Qt.resolvedUrl(`assets/fonts/${modelData}`)
        }
    }

    LazyLoader { active: Config.ready; component: Background {} }
    LazyLoader { active: Config.ready; component: Cheatsheet {} }
}
