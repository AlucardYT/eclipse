pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n
import qs.modules.editor.parts

InspectorPage {
    id: root

    property string card: ""

    readonly property var cards: ({
            background: [Tr.tr("Background"), ["Background"]],
            clock: [Tr.tr("Clock"), ["Clock"]],
            weather: [Tr.tr("Weather"), ["Weather"]],
            fetch: [Tr.tr("System info"), ["System info"]],
            media: [Tr.tr("Media"), ["Media"]],
            resources: [Tr.tr("Resources"), ["Resources"]],
            photo: [Tr.tr("Photo"), ["Photo"]],
            password: [Tr.tr("Password"), ["Unlock", "Session"]],
            notifications: [Tr.tr("Notifications"), ["Notifications"]]
        })
    readonly property var groupNames: ["Background", "Clock", "Weather", "System info", "Media", "Photo", "Resources", "Notifications", "Session", "Unlock"]

    function pick(id: string): void {
        card = card === id ? "" : id;
    }

    StyledRect {
        Layout.fillWidth: true
        implicitHeight: width * 0.56
        radius: Tokens.rounding.large
        color: root.card === "background" ? Qt.alpha(Colours.palette.m3primary, 0.18) : Colours.tPalette.m3surfaceContainerHigh
        border.width: root.card === "background" ? 2 : 0
        border.color: Colours.palette.m3primary

        StateLayer {
            radius: parent.radius
            onClicked: root.pick("background")
        }

        StyledRect {
            anchors.fill: parent
            anchors.margins: parent.width * 0.06
            radius: Tokens.rounding.medium
            color: Colours.tPalette.m3surfaceContainer

            RowLayout {
                anchors.fill: parent
                anchors.margins: 6
                spacing: 6

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    spacing: 6

                    LockCard {
                        cardId: "weather"
                        hidden: !ShellExtras.lockWeather
                        text: Tr.tr("Weather")
                        icon: "partly_cloudy_day"
                    }

                    LockCard {
                        cardId: "fetch"
                        hidden: !ShellExtras.lockFetch
                        text: Tr.tr("System info")
                        icon: "terminal"
                    }

                    LockCard {
                        cardId: "media"
                        hidden: !ShellExtras.lockMedia
                        text: Tr.tr("Media")
                        icon: "music_note"
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1.3
                    spacing: 6

                    LockCard {
                        cardId: "clock"
                        text: Tr.tr("Clock")
                        icon: "schedule"
                    }

                    LockCard {
                        cardId: "photo"
                        text: Tr.tr("Photo")
                        icon: "account_circle"
                    }

                    LockCard {
                        cardId: "password"
                        text: Tr.tr("Password")
                        icon: "password"
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    spacing: 6

                    LockCard {
                        cardId: "resources"
                        hidden: !ShellExtras.lockResources
                        text: Tr.tr("Resources")
                        icon: "memory"
                    }

                    LockCard {
                        Layout.preferredHeight: 2
                        cardId: "notifications"
                        hidden: !ShellExtras.lockNotifs
                        text: Tr.tr("Notifications")
                        icon: "notifications"
                    }
                }
            }
        }
    }

    Repeater {
        model: root.card ? root.cards[root.card][1] : root.groupNames

        Group {
            id: lockGroup

            required property string modelData

            title: Tr.tr(modelData)

            SchemaRows {
                feature: "lock"
                groups: [lockGroup.modelData]
            }
        }
    }

    component LockCard: StyledRect {
        id: lockCard

        property string cardId
        property bool hidden
        property string text
        property string icon
        readonly property bool chosen: cardId !== "" && root.card === cardId

        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredHeight: 1
        radius: Tokens.rounding.small
        color: chosen ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainerHighest
        border.width: chosen ? 2 : 0
        border.color: Colours.palette.m3primary
        opacity: hidden ? 0.3 : cardId ? 1 : 0.55

        StateLayer {
            visible: lockCard.cardId !== ""
            radius: lockCard.radius
            onClicked: root.pick(lockCard.cardId)
        }

        ColumnLayout {
            anchors.centerIn: parent
            width: parent.width - 6
            spacing: 0

            MaterialIcon {
                Layout.alignment: Qt.AlignHCenter
                text: lockCard.icon
                color: lockCard.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.small
            }

            StyledText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: lockCard.text
                color: lockCard.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.small
                elide: Text.ElideRight
            }
        }
    }
}
