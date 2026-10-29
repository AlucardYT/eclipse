pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia
import Caelestia.Config
import Caelestia.I18n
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
            text: Tr.tr("Automático")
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
            text: Tr.tr("Binário (KiB, MiB)")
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
            text: Tr.tr("Automático")
            value: ClockFormat.Auto
        },
        MenuItem {
            text: Tr.tr("12 horas")
            value: ClockFormat.TwelveHour
        },
        MenuItem {
            text: Tr.tr("24 horas")
            value: ClockFormat.TwentyFourHour
        }
    ]

    // Idiomas com catálogo (o português é o idioma-fonte); nomes sempre no próprio idioma
    readonly property list<MenuItem> langItems: [
        MenuItem {
            text: Tr.tr("Automático (sistema)")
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
            text: Tr.tr("Super + Espaço")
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
            text: Tr.tr("Nenhum")
            value: ""
        }
    ]

    // Regiões: o locale define formato de hora e unidades automáticas (e a ordem das datas)
    readonly property list<MenuItem> regionItems: [
        MenuItem {
            text: Tr.tr("Automático (sistema)")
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

    title: Tr.tr("Idioma e região")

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
            text: Tr.tr("Idioma")
        }

        SelectRow {
            first: true
            label: Tr.tr("Idioma da interface")
            subtext: Tr.tr("O idioma da interface do shell")
            menuItems: root.langItems
            active: root.langItems.find(i => i.value === Tr.languageSetting) ?? root.langItems[0]
            onSelected: item => Tr.languageSetting = item.value
        }

        SelectRow {
            last: true
            label: Tr.tr("Região")
            subtext: Tr.tr("Formato de data e hora e unidades automáticas")
            menuItems: root.regionItems
            active: root.regionItems.find(i => i.value === Tr.regionSetting) ?? root.regionItems[0]
            onSelected: item => Tr.regionSetting = item.value
        }

        // Keyboard
        SectionHeader {
            text: Tr.tr("Teclado")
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
            label: Tr.tr("Adicionar layout")
            header: Tr.tr("Adicionar layout do teclado")
            acceptLabel: Tr.trCtx("Adicionar", "button")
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
            label: Tr.tr("Atalho para trocar")
            subtext: Tr.tr("Alterna entre os layouts da lista (o primeiro é o padrão)")
            menuItems: root.switchKeyItems
            active: root.switchKeyItems.find(i => i.value === Teclado.switchKey) ?? root.switchKeyItems[0]
            onSelected: item => Teclado.setSwitchKey(item.value)
        }

        ToggleRow {
            visible: Teclado.hasAbnt2
            text: Tr.tr("ABNT2: tecla ; digita / e ?")
            subtext: Tr.tr("Troca as teclas ;: e /? de lugar (o / fica onde ele está no teclado americano)")
            checked: Teclado.abntSlash
            onToggled: Teclado.setAbntSlash(checked)
        }

        RowButton {
            last: true
            icon: "keyboard"
            text: Tr.tr("Layout em uso")
            subtext: Teclado.active || Tr.tr("Carregando...")
            trailingIcon: Teclado.layouts.length > 1 ? "swap_horiz" : ""
            disabled: Teclado.layouts.length < 2
            onClicked: Teclado.next()
        }

        // Weather
        SectionHeader {
            text: Tr.tr("Local do clima")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Localização automática")
            subtext: Tr.tr("Detecta a cidade pelo seu IP")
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
            label: Tr.tr("Local atual")
            value: {
                const city = Weather.city || Tr.tr("Carregando...");
                if (!root.currentCoords)
                    return city;
                return `${city} (${root.currentCoords[0].toFixed(2)}, ${root.currentCoords[1].toFixed(2)})`;
            }
        }

        TextFieldRow {
            id: searchRow

            label: Tr.tr("Buscar cidade")
            subtext: root.searching ? Tr.tr("Buscando...") : Tr.tr("Digite o nome e escolha na lista")
            placeholderText: Tr.tr("ex.: Santo André")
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

                icon: "location_city"
                text: modelData.name
                subtext: [modelData.admin1, modelData.country].filter(s => s).join(", ")
                trailingIcon: "chevron_right"
                onClicked: {
                    root.setLocation(modelData.latitude, modelData.longitude);
                    map.centerLat = modelData.latitude;
                    map.centerLon = modelData.longitude;
                    map.zoom = 10;
                    root.searchResults = [];
                    searchRow.clear();
                }
            }
        }

        LocationMap {
            id: map

            Layout.fillWidth: true
            last: true
            pinLat: root.currentCoords ? root.currentCoords[0] : NaN
            pinLon: root.currentCoords ? root.currentCoords[1] : NaN
            onPicked: (lat, lon) => root.setLocation(lat, lon)

            Component.onCompleted: {
                if (root.currentCoords) {
                    centerLat = root.currentCoords[0];
                    centerLon = root.currentCoords[1];
                }
            }
        }

        StyledText {
            Layout.fillWidth: true
            Layout.leftMargin: Tokens.padding.largeIncreased
            Layout.topMargin: Tokens.spacing.extraSmall
            text: Tr.tr("Arraste para mover, role para dar zoom e clique para escolher o local")
            color: Colours.palette.m3outline
            font: Tokens.font.label.small
            wrapMode: Text.WordWrap
        }

        // Units
        SectionHeader {
            text: Tr.tr("Unidades")
        }

        SelectRow {
            first: true
            label: Tr.tr("Temperatura")
            subtext: Tr.tr("Unidade da temperatura do clima")
            menuItems: root.tempItems
            active: root.tempItems.find(i => i.value === GlobalConfig.services.weatherUnits)
            onSelected: item => GlobalConfig.services.weatherUnits = item.value
        }

        SelectRow {
            label: Tr.tr("Temperaturas do sistema")
            subtext: Tr.tr("Unidade das temperaturas de CPU e GPU")
            menuItems: root.tempItems
            active: root.tempItems.find(i => i.value === GlobalConfig.services.sensorUnits)
            onSelected: item => GlobalConfig.services.sensorUnits = item.value
        }

        SelectRow {
            last: true
            label: Tr.tr("Tamanhos de dados")
            subtext: Tr.tr("Unidade de tamanhos de dados e velocidade de rede")
            menuItems: root.dataItems
            active: root.dataItems.find(i => i.value === GlobalConfig.services.dataUnits)
            onSelected: item => GlobalConfig.services.dataUnits = item.value
        }

        // Time & date
        SectionHeader {
            text: Tr.tr("Data e hora")
        }

        SelectRow {
            first: true
            last: true
            label: Tr.tr("Formato do relógio")
            subtext: Tr.tr("Como os horários aparecem no shell")
            menuOnTop: true
            menuItems: root.clockItems
            active: root.clockItems.find(i => i.value === GlobalConfig.services.clockFormat)
            onSelected: item => GlobalConfig.services.clockFormat = item.value
        }
    }
}
