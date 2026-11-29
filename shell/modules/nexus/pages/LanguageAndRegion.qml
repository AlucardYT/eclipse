pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    // Temperature units (there must be one for each value of the TemperatureUnit enum)
    readonly property list<MenuItem> tempItems: [
        MenuItem {
            text: Tr.tr("Auto")
            value: TemperatureUnit.Auto
        },
        MenuItem {
            text: Tr.tr("°C")
            value: TemperatureUnit.Celsius
        },
        MenuItem {
            text: Tr.tr("°F")
            value: TemperatureUnit.Fahrenheit
        },
        MenuItem {
            text: Tr.tr("K")
            value: TemperatureUnit.Kelvin
        }
    ]

    // Data size units (there must be one for each value of the DataUnit enum)
    readonly property list<MenuItem> dataItems: [
        MenuItem {
            text: Tr.tr("Binary (KiB, MiB)")
            value: DataUnit.Binary
        },
        MenuItem {
            text: Tr.tr("Decimal (KB, MB)")
            value: DataUnit.Decimal
        }
    ]

    // Clock formats (there must be one for each value of the ClockFormat enum)
    readonly property list<MenuItem> clockItems: [
        MenuItem {
            text: Tr.tr("Auto")
            value: ClockFormat.Auto
        },
        MenuItem {
            text: Tr.tr("12-hour")
            value: ClockFormat.TwelveHour
        },
        MenuItem {
            text: Tr.tr("24-hour")
            value: ClockFormat.TwentyFourHour
        }
    ]

    // Idiomas com catálogo (o português é o idioma-fonte); nomes sempre no próprio idioma
    readonly property list<MenuItem> langItems: [
        MenuItem {
            text: Tr.tr("Automatic (system)")
            value: ""
        },
        MenuItem {
            text: "Português (Brasil)"
            value: "pt_BR"
        },
        MenuItem {
            text: "English"
            value: "en"
        }
    ]

    // Atalho pra trocar de layout do teclado (opção grp: do xkb)
    readonly property list<MenuItem> switchKeyItems: [
        MenuItem {
            text: Tr.tr("Alt + Shift")
            value: "grp:alt_shift_toggle"
        },
        MenuItem {
            text: Tr.tr("Super + Space")
            value: "grp:win_space_toggle"
        },
        MenuItem {
            text: Tr.tr("Ctrl + Shift")
            value: "grp:ctrl_shift_toggle"
        },
        MenuItem {
            text: Tr.tr("Caps Lock")
            value: "grp:caps_toggle"
        },
        MenuItem {
            text: Tr.tr("None")
            value: ""
        }
    ]

    // Regiões: o locale define formato de hora e unidades automáticas (e a ordem das datas)
    readonly property list<MenuItem> regionItems: [
        MenuItem {
            text: Tr.tr("Automatic (system)")
            value: ""
        },
        MenuItem {
            text: "Brasil"
            value: "pt_BR"
        },
        MenuItem {
            text: "Portugal"
            value: "pt_PT"
        },
        MenuItem {
            text: "United States"
            value: "en_US"
        },
        MenuItem {
            text: "United Kingdom"
            value: "en_GB"
        },
        MenuItem {
            text: "Canada"
            value: "en_CA"
        },
        MenuItem {
            text: "Australia"
            value: "en_AU"
        },
        MenuItem {
            text: "Deutschland"
            value: "de_DE"
        },
        MenuItem {
            text: "España"
            value: "es_ES"
        },
        MenuItem {
            text: "México"
            value: "es_MX"
        },
        MenuItem {
            text: "Argentina"
            value: "es_AR"
        },
        MenuItem {
            text: "France"
            value: "fr_FR"
        },
        MenuItem {
            text: "Italia"
            value: "it_IT"
        },
        MenuItem {
            text: "日本"
            value: "ja_JP"
        }
    ]

    // Localização do clima: "lat,lon" salvo, ou a detectada pelo IP quando automático
    readonly property bool autoLocation: !GlobalConfig.services.weatherLocation
    readonly property var currentCoords: {
        const parts = (Weather.loc || "").split(",").map(Number);
        return parts.length === 2 && parts.every(isFinite) ? parts : null;
    }

    property var searchResults: []
    property bool searching

    function setLocation(lat: real, lon: real): void {
        GlobalConfig.services.weatherLocation = `${lat.toFixed(4)},${lon.toFixed(4)}`;
    }

    function search(query: string): void {
        query = query.trim();
        if (query.length < 2) {
            searchResults = [];
            searching = false;
            return;
        }
        searching = true;
        const lang = Tr.language.split("_")[0];
        const url = `https://geocoding-api.open-meteo.com/v1/search?name=${encodeURIComponent(query)}&count=8&language=${lang}&format=json`;
        Requests.get(url, text => {
            searching = false;
            try {
                searchResults = JSON.parse(text).results ?? [];
            } catch (e) {
                searchResults = [];
            }
        }, () => {
            searching = false;
            searchResults = [];
        });
    }

    title: Tr.tr("Language & region")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        Timer {
            id: searchDebounce

            property string query

            interval: 400
            onTriggered: root.search(query)
        }

        // Language
        SectionHeader {
            first: true
            text: Tr.tr("Language")
        }

        SelectRow {
            first: true
            label: Tr.tr("UI language")
            subtext: Tr.tr("The language used in the shell UI")
            menuItems: root.langItems
            active: root.langItems.find(i => i.value === Tr.languageSetting) ?? root.langItems[0]
            onSelected: item => Tr.languageSetting = item.value
        }

        SelectRow {
            last: true
            label: Tr.tr("Region")
            subtext: Tr.tr("Date and time format and automatic units")
            menuItems: root.regionItems
            active: root.regionItems.find(i => i.value === Tr.regionSetting) ?? root.regionItems[0]
            onSelected: item => Tr.regionSetting = item.value
        }

        // Keyboard
        SectionHeader {
            text: Tr.tr("Keyboard")
        }

        ListEditor {
            function labelFor(item: var): string {
                return Teclado.nameFor(item);
            }

            z: 1
            first: true
            showToggle: false
            values: Teclado.layouts
            onItemMoved: (from, to) => Teclado.move(from, to)
            onItemRemoved: index => Teclado.remove(index)
        }

        DialogSelectButton {
            rootParent: root.flickable
            icon: "add"
            label: Tr.tr("Add layout")
            header: Tr.tr("Add keyboard layout")
            acceptLabel: Tr.trCtx("Add", "button")
            model: Teclado.presets.filter(p => !Teclado.layouts.some(l => l.layout === p.layout && (l.variant ?? "") === p.variant)).map(p => ({
                        id: `${p.layout}|${p.variant}`,
                        label: p.name
                    }))
            onAccepted: {
                if (!selectedItem)
                    return;
                const [layout, variant] = selectedItem.split("|");
                Teclado.add(layout, variant);
            }
        }

        SelectRow {
            label: Tr.tr("Switch shortcut")
            subtext: Tr.tr("Cycles through the layouts in the list (the first one is the default)")
            menuItems: root.switchKeyItems
            active: root.switchKeyItems.find(i => i.value === Teclado.switchKey) ?? root.switchKeyItems[0]
            onSelected: item => Teclado.setSwitchKey(item.value)
        }

        RowButton {
            last: true
            icon: "keyboard"
            text: Tr.tr("Current layout")
            subtext: Teclado.active || Tr.tr("Loading…")
            trailingIcon: Teclado.layouts.length > 1 ? "swap_horiz" : ""
            disabled: Teclado.layouts.length < 2
            onClicked: Teclado.next()
        }

        // Weather
        SectionHeader {
            text: Tr.tr("Weather location")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Automatic location")
            subtext: Tr.tr("Detects your city from your IP")
            checked: root.autoLocation
            onToggled: {
                if (checked)
                    GlobalConfig.services.weatherLocation = "";
                else if (root.currentCoords)
                    root.setLocation(root.currentCoords[0], root.currentCoords[1]);
            }
        }

        InfoRow {
            icon: "location_on"
            label: Tr.tr("Current location")
            value: {
                const city = Weather.city || Tr.tr("Loading…");
                if (!root.currentCoords)
                    return city;
                return `${city} (${root.currentCoords[0].toFixed(2)}, ${root.currentCoords[1].toFixed(2)})`;
            }
        }

        TextFieldRow {
            id: searchRow

            // O mapa saiu (escolher clicando era inútil): o local é só pela busca
            last: root.searchResults.length === 0
            label: Tr.tr("Search city")
            subtext: root.searching ? Tr.tr("Searching…") : Tr.tr("Type the name and pick from the list")
            placeholderText: Tr.tr("e.g. Santo André")
            onValueEdited: v => {
                searchDebounce.query = v;
                searchDebounce.restart();
            }
        }

        Repeater {
            model: root.searchResults

            RowButton {
                id: result

                required property var modelData
                required property int index

                last: index === root.searchResults.length - 1
                icon: "location_city"
                text: modelData.name
                subtext: [modelData.admin1, modelData.country].filter(s => s).join(", ")
                trailingIcon: "chevron_right"
                onClicked: {
                    root.setLocation(modelData.latitude, modelData.longitude);
                    root.searchResults = [];
                    searchRow.clear();
                }
            }
        }

        // Units
        SectionHeader {
            text: Tr.tr("Units")
        }

        SelectRow {
            first: true
            label: Tr.tr("Temperature")
            subtext: Tr.tr("Units for weather temperatures")
            menuItems: root.tempItems
            active: root.tempItems.find(i => i.value === GlobalConfig.services.weatherUnits)
            onSelected: item => GlobalConfig.services.weatherUnits = item.value
        }

        SelectRow {
            label: Tr.tr("System temperatures")
            subtext: Tr.tr("Units for CPU and GPU temperatures")
            menuItems: root.tempItems
            active: root.tempItems.find(i => i.value === GlobalConfig.services.sensorUnits)
            onSelected: item => GlobalConfig.services.sensorUnits = item.value
        }

        SelectRow {
            last: true
            label: Tr.tr("Data sizes")
            subtext: Tr.tr("Units for data sizes and network speeds")
            menuItems: root.dataItems
            active: root.dataItems.find(i => i.value === GlobalConfig.services.dataUnits)
            onSelected: item => GlobalConfig.services.dataUnits = item.value
        }

        // Time & date
        SectionHeader {
            text: Tr.tr("Time & date")
        }

        SelectRow {
            first: true
            last: true
            label: Tr.tr("Clock format")
            subtext: Tr.tr("How times are shown across the shell")
            menuOnTop: true
            menuItems: root.clockItems
            active: root.clockItems.find(i => i.value === GlobalConfig.services.clockFormat)
            onSelected: item => GlobalConfig.services.clockFormat = item.value
        }
    }
}
