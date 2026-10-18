import "navpane"
import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus
import qs.i18n

ColumnLayout {
    id: root

    required property NexusState nState

    spacing: Tokens.spacing.large

    SearchBar {
        id: searchField

        z: 3
        Layout.fillWidth: true

        placeholderText: Tr.tr("Buscar nas configurações")
        font: Tokens.font.body.large

        bg.color: Colours.tPalette.m3surfaceContainerLowest
        bg.border.color: Colours.palette.m3outlineVariant
        searchIcon.fontStyle: Tokens.font.icon.medium
        searchIcon.anchors.leftMargin: Tokens.padding.largeIncreased
        clearIcon.font: Tokens.font.icon.medium
        clearIcon.padding: Tokens.padding.extraSmall

        Behavior on bg.border.color {
            CAnim {}
        }

        Binding {
            target: root.nState
            property: "searchOpen"
            value: searchField.text.length > 0
        }

        Binding {
            target: root.nState
            property: "searchText"
            value: searchField.text
        }

        Keys.onReturnPressed: navLocations.openFirstResult()
        Keys.onEnterPressed: navLocations.openFirstResult()
        Keys.onEscapePressed: event => {
            if (searchField.text) {
                searchField.text = "";
                event.accepted = true;
            } else {
                event.accepted = false;
            }
        }

        Connections {
            function onClearSearch(): void {
                searchField.text = "";
                searchField.focus = false;
            }

            target: root.nState
        }
    }

    MonitorTargetSelector {
        z: 2
        Layout.fillWidth: true
        nState: root.nState
    }

    NavLocations {
        id: navLocations

        z: 1
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.bottomMargin: -bottomMargin
        nState: root.nState
    }
}
