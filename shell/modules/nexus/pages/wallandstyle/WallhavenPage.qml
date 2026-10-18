import QtQuick
import QtQuick.Layouts
import qs.modules.dashboard
import qs.modules.nexus.common
import qs.i18n

PageBase {
    title: Tr.tr("Konachan")
    isSubPage: true
    scrollable: false

    WallhavenTab {
        anchors.fill: parent
    }
}
