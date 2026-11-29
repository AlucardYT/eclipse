import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.services

// Base dos widgets no jeito do Caelestia: o mesmo cartão do dashboard (Surface chapada com
// contorno fino), com a API que a Moldura passa (widgetInstance, paused, isDragging).
Surface {
    id: root

    property var widgetInstance: null
    property bool isPreview: false
    property bool paused: false
    property bool isDragging: false
    readonly property string monitorName: widgetInstance?.monitor ?? ""
    readonly property var tela: Quickshell.screens.find(s => s.name === monitorName) ?? Quickshell.screens[0]
    readonly property ScreenState screenState: ShellState.forScreen(tela)
    // conteúdo só existe (e só consome serviço) com o widget à vista
    readonly property bool ativo: !paused

    // a cor dos painéis do shell (mesma transparência; o desfoque vem da regra da camada)
    // "sem fundo" do editor (opcoes.aparencia.fundo): fica só o conteúdo sobre o wallpaper
    readonly property bool semFundo: !isPreview && widgetInstance?.opcoes?.aparencia?.fundo === "nenhum"

    color: semFundo ? "transparent" : Colours.tPalette.m3surface
    // sem a linha de contorno: a borda é o próprio fundo, como nos widgets do ii
    rim: false
    radius: Tokens.rounding.extraLarge
}
