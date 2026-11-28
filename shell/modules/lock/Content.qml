import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services
import "weather"

Item {
    id: root

    required property var lock
    required property bool isPortrait
    required property real lockHeight
    // modo livre: só o centro; o resto (clima, fetch, mídia, recursos, notificações) vira widget
    property bool livre: false
    property bool previa: false
    readonly property real livreW: centroLivre.item?.implicitWidth ?? 0
    readonly property real livreH: centroLivre.item?.implicitHeight ?? 0

    Loader {
        anchors.fill: parent
        focus: !root.livre
        visible: !root.livre
        active: !root.livre
        sourceComponent: root.isPortrait ? portraitComp : landscapeComp
    }

    // Loader = escopo de foco próprio: só existe no modo livre e não disputa o foco da senha
    Loader {
        id: centroLivre

        anchors.centerIn: parent
        active: root.livre
        visible: root.livre
        focus: root.livre
        sourceComponent: Center {
            lock: root.lock
            lockHeight: root.lockHeight
            previa: root.previa
        }
    }

    // Portrait layout
    Component {
        id: portraitComp

        ColumnLayout {
            spacing: Tokens.spacing.medium

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.largeIncreased

                WeatherInfo {
                    Layout.fillWidth: true
                    rootHeight: root.height / Tokens.sizes.lock.ratio
                    isPortrait: root.isPortrait
                }
            }

            Center {
                Layout.alignment: Qt.AlignHCenter
                lock: root.lock
                lockHeight: root.lockHeight
                isPortrait: root.isPortrait
                previa: root.previa
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.largeIncreased

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.largeIncreased

                    Fetch {
                        id: fetchBox
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        rootHeight: root.height
                    }

                    Surface {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: fetchBox.height

                        radius: Tokens.rounding.extraLarge

                        NotifDock {
                            lock: root.lock
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.largeIncreased

                    Media {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: resourcesBox.height
                        lock: root.lock
                    }

                    Resources {
                        id: resourcesBox
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                    }
                }
            }
        }
    }

    // Landscape layout
    Component {
        id: landscapeComp

        RowLayout {
            spacing: Tokens.spacing.largeIncreased * 2

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.medium

                WeatherInfo {
                    Layout.fillWidth: true
                    rootHeight: root.height
                }

                Fetch {
                    Layout.fillWidth: true
                    rootHeight: root.height
                }

                Media {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    lock: root.lock
                }
            }

            Center {
                lock: root.lock
                lockHeight: root.lockHeight
                previa: root.previa
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.medium

                Resources {
                    Layout.fillWidth: true
                }

                Surface {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    radius: Tokens.rounding.extraLarge

                    NotifDock {
                        lock: root.lock
                    }
                }
            }
        }
    }
}
