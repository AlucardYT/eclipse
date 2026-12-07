pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Blobs
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

StyledRect {
    id: root

    required property ShellScreen screen

    radius: Tokens.rounding.extraLarge
    color: Colours.tPalette.m3surface
    border.width: 1
    border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.7)
    focus: true

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            if (SettingsUi.query !== "")
                SettingsUi.query = "";
            else if (SettingsUi.stack.length > 0)
                SettingsUi.pop();
            else if (SettingsUi.confirmFeature !== "")
                SettingsUi.confirmFeature = "";
            else
                SettingsUi.close();
            event.accepted = true;
        } else if (event.key === Qt.Key_Slash || (event.key === Qt.Key_F && event.modifiers & Qt.ControlModifier)) {
            rail.focusSearch();
            event.accepted = true;
        } else if (event.text.length === 1 && event.text.trim() !== "" && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            rail.focusSearch();
            SettingsUi.query += event.text;
            event.accepted = true;
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.forceActiveFocus()
    }

    Rail {
        id: rail

        narrow: root.width < 1000
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
    }

    BlobGroup {
        id: frame

        smoothing: Tokens.rounding.medium
        color: Colours.tPalette.m3surfaceContainerLow
    }

    BlobInvertedRect {
        z: -1
        anchors.fill: parent
        group: frame
        opacity: frame.color.a
        radius: Tokens.rounding.large
        borderLeft: rail.width
        borderRight: Tokens.padding.medium
        borderTop: Tokens.padding.medium
        borderBottom: Tokens.padding.medium
    }

    BlobRect {
        id: closeTab

        z: -1

        anchors.right: parent.right
        anchors.top: parent.top
        group: frame
        opacity: frame.color.a
        radius: Tokens.rounding.medium
        implicitWidth: closeBtn.implicitWidth + Tokens.padding.extraSmall * 2
        implicitHeight: closeBtn.implicitHeight + Tokens.padding.extraSmall
    }

    IconButton {
        id: closeBtn

        z: 2

        anchors.centerIn: closeTab
        icon: "close"
        type: IconButton.Text
        label.fill: 0
        inactiveOnColour: hovered ? Colours.palette.m3error : Colours.palette.m3onSurfaceVariant
        stateLayer.opacity: 0
        label.scale: pressed ? 0.8 : 1
        onClicked: SettingsUi.close()

        Behavior on label.scale {
            Anim {}
        }
    }

    Item {
        id: body

        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: rail.right
        anchors.right: parent.right
        anchors.margins: Tokens.padding.medium
        anchors.leftMargin: 0
        clip: true

        RowLayout {
            id: top

            visible: !sub.visible
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: Tokens.padding.extraLarge
            anchors.leftMargin: Tokens.padding.extraLarge + Tokens.padding.large
            anchors.rightMargin: Tokens.padding.extraLarge
            spacing: Tokens.spacing.extraLarge

            PageHeader {
                eyebrow: page.item?.eyebrow ?? ""
                title: page.item?.title ?? ""

                MonitorTarget {
                    visible: Screens.screens.length > 1 && SettingsUi.query.trim() === "" && ["appearance", "desktop", "bar", "panels"].includes(SettingsUi.page)
                }
            }
        }

        Loader {
            id: page

            visible: !sub.visible
            anchors.top: top.bottom
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: Tokens.padding.large
            clip: true
            opacity: 1
            transform: Translate {
                id: shift
            }

            sourceComponent: SettingsUi.query.trim() !== "" ? resultsPage : SettingsUi.page === "home" ? homePage : SettingsUi.page === "modules" ? modulesPage : categoryPage

            onSourceComponentChanged: enter.restart()

            Connections {
                target: SettingsUi

                function onPageChanged(): void {
                    enter.restart();
                }
            }

            ParallelAnimation {
                id: enter

                Anim {
                    target: page
                    property: "opacity"
                    from: 0
                    to: 1
                    type: Anim.DefaultEffects
                }
                Anim {
                    target: shift
                    property: "y"
                    from: 16
                    to: 0
                    type: Anim.DefaultSpatial
                }
            }
        }
    }

    SubPageView {
        id: sub

        z: 1
        anchors.fill: body
        visible: SettingsUi.stack.length > 0 && SettingsUi.query.trim() === ""
    }

    Component {
        id: homePage

        HomePage {
            screen: root.screen
        }
    }

    Component {
        id: modulesPage

        ModulesPage {}
    }

    Component {
        id: categoryPage

        CategoryPage {
            category: SettingsUi.page
        }
    }

    Component {
        id: resultsPage

        SearchResults {
            onPicked: root.forceActiveFocus()
        }
    }
}
