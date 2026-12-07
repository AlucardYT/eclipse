import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services

Item {
    id: root

    required property var lock
    required property bool isPortrait
    required property real lockHeight

    Loader {
        anchors.fill: parent
        focus: true
        sourceComponent: root.isPortrait ? portraitComp : landscapeComp
    }

    Component {
        id: portraitComp

        ColumnLayout {
            spacing: Tokens.spacing.medium

            RowLayout {
                Layout.fillWidth: true
                visible: ShellExtras.lockWeather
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
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.largeIncreased

                RowLayout {
                    Layout.fillWidth: true
                    visible: ShellExtras.lockFetch || ShellExtras.lockNotifs
                    spacing: Tokens.spacing.largeIncreased

                    Fetch {
                        id: fetchBox
                        visible: ShellExtras.lockFetch
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        rootHeight: root.height
                    }

                    Surface {
                        visible: ShellExtras.lockNotifs
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: fetchBox.visible ? fetchBox.height : fetchBox.implicitHeight

                        radius: Tokens.rounding.extraLarge

                        NotifDock {
                            lock: root.lock
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: ShellExtras.lockMedia || ShellExtras.lockResources
                    spacing: Tokens.spacing.largeIncreased

                    Media {
                        visible: ShellExtras.lockMedia
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: resourcesBox.visible ? resourcesBox.height : resourcesBox.implicitHeight
                        lock: root.lock
                    }

                    Resources {
                        id: resourcesBox
                        visible: ShellExtras.lockResources
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                    }
                }
            }
        }
    }

    Component {
        id: landscapeComp

        RowLayout {
            id: landscapeRow

            readonly property bool balanced: leftColumn.empty || rightColumn.empty
            readonly property real sideWidth: Math.max(0, (width - lockCenter.width - spacing * 2) / 2)

            spacing: Tokens.spacing.largeIncreased * 2

            ColumnLayout {
                id: leftColumn

                readonly property bool empty: !ShellExtras.lockWeather && !ShellExtras.lockFetch && !ShellExtras.lockMedia

                Layout.fillWidth: !landscapeRow.balanced
                Layout.preferredWidth: landscapeRow.balanced ? landscapeRow.sideWidth : -1
                spacing: Tokens.spacing.medium

                WeatherInfo {
                    visible: ShellExtras.lockWeather
                    Layout.fillWidth: true
                    rootHeight: root.height
                }

                Fetch {
                    visible: ShellExtras.lockFetch
                    Layout.fillWidth: true
                    rootHeight: root.height
                }

                Media {
                    visible: ShellExtras.lockMedia
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    lock: root.lock
                }

                Item {
                    visible: !ShellExtras.lockMedia
                    Layout.fillHeight: true
                }
            }

            Center {
                id: lockCenter

                lock: root.lock
                lockHeight: root.lockHeight
            }

            ColumnLayout {
                id: rightColumn

                readonly property bool empty: !ShellExtras.lockResources && !ShellExtras.lockNotifs

                Layout.fillWidth: !landscapeRow.balanced
                Layout.preferredWidth: landscapeRow.balanced ? landscapeRow.sideWidth : -1
                spacing: Tokens.spacing.medium

                Resources {
                    visible: ShellExtras.lockResources
                    Layout.fillWidth: true
                }

                Surface {
                    visible: ShellExtras.lockNotifs
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    radius: Tokens.rounding.extraLarge

                    NotifDock {
                        lock: root.lock
                    }
                }

                Item {
                    visible: !ShellExtras.lockNotifs
                    Layout.fillHeight: true
                }
            }
        }
    }
}
