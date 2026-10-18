import QtQuick
import QtQuick.Layouts
import qs.modules.dashboard
import qs.modules.nexus.common

PageBase {
    title: qsTr("Konachan")
    isSubPage: true
    scrollable: false

    WallhavenTab {
        anchors.fill: parent
    }
}
