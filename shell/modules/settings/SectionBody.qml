import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components.rows
import qs.modules.settings.common
import qs.modules.settings.sections
import qs.modules.settings.sections.apps
import qs.modules.settings.sections.audio
import qs.modules.settings.sections.background
import qs.modules.settings.sections.bluetooth
import qs.modules.settings.sections.displays
import qs.modules.settings.sections.hyprland
import qs.modules.settings.sections.network
import qs.modules.settings.sections.panels
import qs.modules.settings.sections.panels.taskbar
import qs.modules.settings.sections.services
import qs.modules.settings.sections.tokens
import qs.modules.settings.sections.wallandstyle

Loader {
    id: root

    required property var entry
    required property int legacy
    property Item viewport

    Layout.fillWidth: true

    Component.onCompleted: setSource(Quickshell.shellPath(entry.component), {
        nState: SettingsUi.nav(legacy),
        viewport: viewport
    })
}
