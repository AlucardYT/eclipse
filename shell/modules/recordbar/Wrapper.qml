pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Eclipse.Config
import qs.components
import qs.services

// Mini painel preso à borda inferior direita enquanto o gravador está ativo.
// Recolhe quando o Utilities (que já mostra os mesmos controles), a sidebar
// ou a sessão estão abertos. Também some quando há janela em tiling no
// workspace ou workspace especial aberto (só aparece com área de trabalho
// livre ou janelas flutuantes).
Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState

    // Workspace especial aberto por cima também esconde (o activeWorkspace
    // continua sendo o normal de baixo, que pode estar vazio)
    readonly property bool onSpecial: (Hypr.monitorFor(screen)?.lastIpcObject?.specialWorkspace?.name.length ?? 0) > 0
    readonly property bool hasTiled: Hypr.monitorFor(screen)?.activeWorkspace?.toplevels?.values.some(t => !t.lastIpcObject?.floating && !(t.lastIpcObject?.fullscreen > 0)) ?? false
    // Clique direito esconde o painel só durante a gravação atual
    property bool dismissed
    readonly property bool shouldBeActive: Recorder.running && !dismissed && !hasTiled && !onSpecial && !(screenState.utilities && Config.utilities.enabled) && !screenState.sidebar && !(screenState.session && Config.session.enabled)
    property real offsetScale: shouldBeActive ? 0 : 1

    visible: offsetScale < 1
    anchors.bottomMargin: Config.bar.position === "bottom" ? 0 : (-implicitHeight - 5) * offsetScale
    anchors.topMargin: Config.bar.position === "bottom" ? (-implicitHeight - 5) * offsetScale : 0
    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight
    opacity: 1 - offsetScale

    // Após reiniciar o shell os toplevels podem estar sem lastIpcObject
    // (floating indefinido); atualiza ao começar a gravar
    Connections {
        target: Recorder

        function onRunningChanged(): void {
            root.dismissed = false;
            if (Recorder.running)
                Hyprland.refreshToplevels();
        }
    }

    Behavior on offsetScale {
        Anim {}
    }

    // Fica atrás do conteúdo: os botões só aceitam o esquerdo, então o
    // clique direito chega aqui
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        onClicked: root.dismissed = true
    }

    Loader {
        id: content

        anchors.left: parent.left
        anchors.top: parent.top

        active: root.shouldBeActive || root.visible

        sourceComponent: Content {}
    }
}
