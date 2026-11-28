pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Menu do botão direito na área de trabalho vazia (modules/menudesktop): wallpaper, presets,
// editor, configurações e apps. Quem abre é a janela dos widgets (modules/widgets/Camada.qml),
// que fica por baixo das janelas e recebe os cliques onde não há janela.
Singleton {
    id: root

    property bool aberto: false
    property string monitor: ""
    // onde o clique foi (coordenadas da tela)
    property real x: 0
    property real y: 0

    function abrir(monitor: string, x: real, y: real): void {
        root.monitor = monitor;
        root.x = x;
        root.y = y;
        aberto = true;
    }

    function fechar(): void {
        aberto = false;
    }

    IpcHandler {
        target: "menuDesktop"

        // abre no meio da tela em foco (para testar ou ligar num atalho)
        function abrir(): void {
            const tela = Quickshell.screens.find(s => s.name === (Hypr.focusedMonitor?.name ?? "")) ?? Quickshell.screens[0];
            root.abrir(tela?.name ?? "", (tela?.width ?? 800) / 2, (tela?.height ?? 600) / 2);
        }

        function abrirEm(monitor: string, x: real, y: real): void {
            root.abrir(monitor, x, y);
        }

        function fechar(): void {
            root.fechar();
        }
    }
}
