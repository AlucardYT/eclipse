pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

StyledRect {
    id: root

    required property ShellScreen screen

    radius: Tokens.rounding.extraLarge
    color: Colours.palette.m3surface
    border.width: 1
    border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.7)
    focus: true

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            if (SettingsUi.query !== "")
                SettingsUi.query = "";
            else if (SettingsUi.confirmFeature !== "")
                SettingsUi.confirmFeature = "";
            else
                SettingsUi.close();
            event.accepted = true;
        } else if (event.key === Qt.Key_Slash || (event.key === Qt.Key_F && event.modifiers & Qt.ControlModifier)) {
            search.forceActiveFocus();
            event.accepted = true;
        } else if (event.text.length === 1 && event.text.trim() !== "" && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            search.forceActiveFocus();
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

        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
    }

    StyledRect {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: rail.right
        implicitWidth: 1
        color: Qt.alpha(Colours.palette.m3outlineVariant, 0.5)
    }

    Item {
        id: body

        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: rail.right
        anchors.right: parent.right
        anchors.leftMargin: 1
        clip: true

        RowLayout {
            id: top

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
            }

            SearchField {
                id: search

                Layout.alignment: Qt.AlignVCenter
                Layout.preferredWidth: Math.min(560, body.width * 0.42)
            }
        }

        Loader {
            id: page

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
