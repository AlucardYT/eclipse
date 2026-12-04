import Quickshell

PersistentProperties {
    required property ShellScreen modelData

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

    property var launcherPickCallback: undefined

    property string assistantTab: "ai"
    property real assistantShift

    property int dashboardTab
    property int dashboardPage

    onDashboardPageChanged: dashboardTab = 0
    property date dashboardDate: new Date()

    onLauncherChanged: {
        if (launcher)
            dock = false;
        else
            launcherPickCallback = undefined;

    }
}
