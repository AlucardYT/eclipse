import "center"
import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

Item {
    id: root

    required property var lock
    required property real lockHeight
    property bool isPortrait: false

    readonly property real centerScale: Math.min(1, root.lockHeight / 1440)
    readonly property int centerWidth: Tokens.sizes.lock.centerWidth * centerScale

    Layout.preferredWidth: isPortrait ? implicitWidth : centerWidth
    Layout.fillWidth: false
    Layout.fillHeight: true

    implicitWidth: layoutLoader.item?.implicitWidth ?? 0
    implicitHeight: layoutLoader.item?.implicitHeight ?? 0

    Loader {
        id: layoutLoader

        anchors.fill: parent
        focus: true
        sourceComponent: root.isPortrait ? portraitComp : landscapeComp
    }

    Component {
        id: landscapeComp

        ColumnLayout {
            spacing: Tokens.spacing.largeIncreased

            Clock {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Tokens.padding.large
                centerScale: root.centerScale
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: Time.format(Tr.trCtx("dddd • d MMM", "date format")).toUpperCase()
                color: Colours.palette.m3onSurface
                font: Tokens.font.title.builders.medium.weight(Font.DemiBold).build()
            }

            ProfilePic {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Tokens.spacing.extraExtraLarge * root.centerScale
                Layout.bottomMargin: Tokens.spacing.extraLarge * root.centerScale
                centerWidth: root.centerWidth
            }

            PasswordInput {
                Layout.alignment: Qt.AlignHCenter
                centerScale: Math.max(0.8, root.centerScale)
                centerWidth: root.centerWidth
                lock: root.lock
            }

            StateMessage {
                Layout.fillWidth: true
                pam: root.lock.pam
            }
        }
    }

    Component {
        id: portraitComp

        Item {
            implicitWidth: grid.implicitWidth
            implicitHeight: grid.implicitHeight

            GridLayout {
                id: grid
                anchors.centerIn: parent
                columns: 2
                columnSpacing: Tokens.spacing.largeIncreased * 3
                rowSpacing: Tokens.spacing.largeIncreased

                ProfilePic {
                    id: pPic
                    Layout.alignment: Qt.AlignHCenter
                    Layout.bottomMargin: Tokens.spacing.extraLarge * root.centerScale
                    centerWidth: root.centerWidth
                }

                ColumnLayout {
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter
                    spacing: Tokens.spacing.largeIncreased

                    Clock {
                        Layout.alignment: Qt.AlignHCenter
                        centerScale: root.centerScale
                    }

                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: Time.format(Tr.trCtx("dddd • d MMM", "date format")).toUpperCase()
                        color: Colours.palette.m3onSurface
                        font: Tokens.font.title.builders.medium.weight(Font.DemiBold).build()
                    }
                }

                Item {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: pPic.width
                    implicitHeight: pInput.implicitHeight

                    PasswordInput {
                        id: pInput
                        anchors.horizontalCenter: parent.horizontalCenter
                        centerScale: Math.max(0.8, root.centerScale)
                        centerWidth: root.centerWidth
                        lock: root.lock
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                StateMessage {
                    Layout.columnSpan: 2
                    Layout.fillWidth: true
                    pam: root.lock.pam
                }
            }
        }
    }
}
