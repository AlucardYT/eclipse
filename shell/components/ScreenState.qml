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

    // Dashboard state
    property int dashboardTab
    property date dashboardDate: new Date()
}
