pragma Singleton

import QtQuick
import Quickshell
import Eclipse.Config
import qs.services

// Paralaxe do wallpaper (Nexus › Elementos do plano de fundo › Paralaxe). Opções em
// ShellExtras (extras.json). Quem usa: modules/background/Background.qml (wallpaper,
// relógio e letras do Eclipse) e modules/end4/ii/background (relógio/clima do end-4).
// view(screen) = posição da "vista" de -1 a 1 em cada eixo; a imagem anda para o lado
// oposto. Cada janela anima a sua cópia (Behavior) com `duration`.
Singleton {
    id: root

    readonly property bool enabled: ShellExtras.parallax
    readonly property real zoom: Math.max(1, ShellExtras.parallaxZoom)
    readonly property bool vertical: ShellExtras.parallaxDirection === "vertical"
    readonly property bool inverted: ShellExtras.parallaxInvert
    readonly property int duration: ShellExtras.parallaxDuration
    readonly property bool widgets: ShellExtras.parallaxWidgets
    readonly property real widgetsFactor: ShellExtras.parallaxWidgetsFactor
    readonly property int wsCount: Math.max(2, ShellExtras.parallaxWorkspaces > 0 ? ShellExtras.parallaxWorkspaces : GlobalConfig.bar.workspaces.shown)

    // [x, y] da vista para esta tela
    function view(screen: var): var {
        if (!root.enabled || !screen)
            return [0, 0];
        const id = Math.max(1, Hypr.monitorFor(screen)?.activeWorkspace?.id ?? 1);
        // -1 no primeiro workspace do grupo, 1 no último
        const pos = ((id - 1) % root.wsCount) / (root.wsCount - 1) * 2 - 1;
        const p = root.inverted ? -pos : pos;
        // Barra lateral (direita) aberta: a vista anda um pouco para a direita
        const side = ShellExtras.parallaxSidebar && (ShellState.forScreen(screen)?.sidebar ?? false) ? 0.5 : 0;
        const clamp = v => Math.max(-1, Math.min(1, v));
        return root.vertical ? [clamp(side), p] : [clamp(p + side), 0];
    }
}
