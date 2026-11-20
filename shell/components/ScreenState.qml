import Quickshell

PersistentProperties {
    required property ShellScreen modelData

    // Drawer visibilities
    property bool bar
    property bool osd
    property bool session
    property bool launcher
    property bool dashboard
    property bool utilities
    property bool sidebar
    property bool workspaceDrawer
    property bool assistant
    property bool dock
    property bool overview

    // Usado pelo Dock para escolher um app no launcher e fixá-lo
    property var launcherPickCallback: undefined

    onLauncherChanged: {
        if (launcher)
            dock = false;
        else
            launcherPickCallback = undefined; // Fechou sem escolher: não fixa nada no próximo clique

    }

    // Aba do painel do assistente (ai | tradutor | midia | telefone)
    property string assistantTab: "ai"
    // quanto o painel do assistente empurra a barra (barra à esquerda)
    property real assistantShift

    // Dashboard state
    property int dashboardTab
    property date dashboardDate: new Date()
}
