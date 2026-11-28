pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.services
import qs.modules.nexus
import "../SearchIndex.js" as SearchIndex
import qs.i18n

VerticalFadeFlickable {
    id: root

    required property NexusState nState

    // fade curto e a lista começa abaixo do seletor de monitor (antes ela passava por
    // baixo dele e deixava um item "fantasma" aparecendo atrás do cartão)
    fadeAmount: 0.06
    clip: true
    bottomMargin: Tokens.padding.large
    contentHeight: searching ? results.implicitHeight : content.implicitHeight

    // busca: páginas (nome/descrição) + todos os textos das páginas (SearchIndex.js, gerado por
    // utils/scripts/gerar-busca-nexus.py). Todas as palavras precisam aparecer, sem ligar pra acento.
    readonly property bool searching: query.length > 0
    readonly property string query: norm(nState.searchText.trim())
    readonly property var searchResults: {
        if (!searching)
            return [];
        const words = query.split(/\s+/);
        const matches = t => words.every(w => t.includes(w));
        const allowed = p => !PageRegistry.pages[p].developerOnly || GlobalConfig.general.developerMode;
        const out = [];
        for (let i = 0; i < PageRegistry.pages.length; i++) {
            const page = PageRegistry.pages[i];
            if (allowed(i) && matches(norm(page.label + " " + page.description)))
                out.push({ p: i, s: 0, t: page.label, isPage: true });
        }
        for (const e of SearchIndex.entries) {
            if (out.length >= 80)
                break;
            if (!allowed(e.p))
                continue;
            // procura no texto original (pt) e no traduzido para o idioma atual
            const t = Tr.tr(e.t);
            if (matches(e.n) || (t !== e.t && matches(norm(t))))
                out.push({ p: e.p, s: e.s, t, isPage: false });
        }
        return out;
    }

    // páginas que agora ficam no editor do visual (busca e lista levam para lá)
    function secaoDoEditor(p: int, s: int): string {
        if (p === 0)
            return "estilo";
        if (p === 1)
            return "papel";
        if (p === 6 && (s === 2 || (s >= 6 && s <= 14)))
            return "barra";
        if (p === 6 && s === 15)
            return "dock";
        return "";
    }

    function abrirEditor(secao: string): void {
        Editor.abrir(secao, "");
        Qt.callLater(() => WindowFactory.close());
    }

    function norm(t: string): string {
        t = t.toLowerCase();
        try {
            return t.normalize("NFD").replace(/[\u0300-\u036f]/g, "");
        } catch (e) {
            return t;
        }
    }

    function openFirstResult(): void {
        if (searchResults.length > 0)
            nState.openSearchResult(searchResults[0].p, searchResults[0].s);
    }

    onSearchingChanged: contentY = 0

    TapHandler {
        onTapped: root.focus = true
    }

    ColumnLayout {
        id: results

        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Tokens.spacing.extraSmall
        visible: root.searching

        StyledText {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.padding.large
            visible: root.searchResults.length === 0
            horizontalAlignment: Text.AlignHCenter
            text: Tr.tr("Nada encontrado")
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.body.medium
        }

        Repeater {
            model: root.searchResults

            StyledRect {
                id: result

                required property var modelData
                required property int index

                readonly property var page: PageRegistry.pages[modelData.p]
                readonly property bool isFirst: index === 0
                readonly property bool isLast: index === root.searchResults.length - 1

                Layout.fillWidth: true
                implicitHeight: resultLayout.implicitHeight + Tokens.padding.large * 2
                clip: true

                color: Colours.layer(Colours.palette.m3surfaceContainerHigh, 2)
                topLeftRadius: isFirst ? Tokens.rounding.extraLarge : Tokens.rounding.extraSmall
                topRightRadius: topLeftRadius
                bottomLeftRadius: isLast ? Tokens.rounding.extraLarge : Tokens.rounding.extraSmall
                bottomRightRadius: bottomLeftRadius

                StateLayer {
                    anchors.fill: parent
                    topLeftRadius: parent.topLeftRadius
                    topRightRadius: parent.topRightRadius
                    bottomLeftRadius: parent.bottomLeftRadius
                    bottomRightRadius: parent.bottomRightRadius

                    onClicked: {
                        const secao = root.secaoDoEditor(result.modelData.p, result.modelData.s);
                        if (secao)
                            root.abrirEditor(secao);
                        else
                            root.nState.openSearchResult(result.modelData.p, result.modelData.s);
                    }
                }

                RowLayout {
                    id: resultLayout

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: Tokens.padding.large
                    spacing: Tokens.spacing.medium

                    StyledRect {
                        implicitWidth: resultIcon.implicitHeight + Tokens.padding.small * 2
                        implicitHeight: implicitWidth
                        radius: Tokens.rounding.full
                        color: result.modelData.isPage ? Colours.palette.m3primary : Colours.palette.m3secondaryContainer

                        MaterialIcon {
                            id: resultIcon

                            anchors.centerIn: parent
                            text: result.page.icon
                            color: result.modelData.isPage ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                            fontStyle: Tokens.font.icon.builders.medium.weight(Font.Medium).build()
                            fill: result.page.noFill ? 0 : 1
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: result.modelData.t
                            font: Tokens.font.body.medium
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: result.modelData.isPage ? result.page.description : result.page.label
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.label.small
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }

    ColumnLayout {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        visible: !root.searching
        spacing: Tokens.spacing.extraSmall

        Repeater {
            id: list

            model: {
                const arr = [];
                for (let i = 0; i < PageRegistry.pages.length; i++) {
                    const page = PageRegistry.pages[i];
                    if ((!page.developerOnly || GlobalConfig.general.developerMode) && !page.oculta) {
                        arr.push({
                            originalIndex: i,
                            label: page.label,
                            icon: page.icon,
                            description: page.description,
                            category: page.category,
                            noFill: page.noFill ?? false
                        });
                    }
                }
                // "primeiro" vai para o topo da lista (sem mudar os índices)
                for (const item of arr.filter(a => PageRegistry.pages[a.originalIndex].primeiro)) {
                    arr.splice(arr.indexOf(item), 1);
                    arr.unshift(item);
                }
                // páginas com "after" vão para logo depois da página indicada (sem mudar os índices)
                for (const item of arr.filter(a => PageRegistry.pages[a.originalIndex].after !== undefined)) {
                    arr.splice(arr.indexOf(item), 1);
                    const at = arr.findIndex(a => a.originalIndex === PageRegistry.pages[item.originalIndex].after);
                    arr.splice(at + 1, 0, item);
                }
                return arr;
            }

            StyledRect {
                id: item

                required property var modelData
                required property int index

                clip: true

                readonly property bool isCurrentPage: modelData.originalIndex === root.nState.currentPageIdx
                readonly property bool isCategoryStart: index === 0 || list.model[index - 1].category !== modelData.category
                readonly property bool isCategoryEnd: index === list.model.length - 1 || list.model[index + 1].category !== modelData.category

                property real animHeight: 1
                property real animSlide: 1
                property bool isUnlocking: false

                Component.onCompleted: {
                    if (modelData.originalIndex === 2 && root.nState.justUnlockedDevMode) {
                        animHeight = 0;
                        animSlide = 0;
                        heightAnim.start();
                        slideAnim.start();
                        isUnlocking = true;
                        unlockTimer.start();
                    } else if (modelData.originalIndex === 1 && root.nState.justUnlockedDevMode) {
                        isUnlocking = true;
                        unlockTimer.start();
                    }
                }

                Timer {
                    id: unlockTimer
                    interval: 20
                    onTriggered: item.isUnlocking = false
                }

                Anim {
                    id: heightAnim
                    target: item
                    property: "animHeight"
                    to: 1
                    type: Anim.DefaultSpatial
                    onFinished: root.nState.justUnlockedDevMode = false
                }

                Anim {
                    id: slideAnim
                    target: item
                    property: "animSlide"
                    to: 1
                    type: Anim.DefaultSpatial
                }

                Layout.fillWidth: true
                Layout.topMargin: (index !== 0 && isCategoryStart ? Tokens.spacing.medium : 0) * animHeight
                implicitHeight: {
                    const h = layout.implicitHeight + layout.anchors.margins * 2;
                    const targetH = h % 2 === 0 ? h : h + 1;
                    return targetH * animHeight;
                }
                opacity: modelData.originalIndex === 2 ? animSlide : 1.0

                transform: Translate {
                    y: modelData.originalIndex === 2 ? (1 - item.animSlide) * -40 : 0
                }

                color: isCurrentPage ? Colours.palette.m3secondaryContainer : Colours.layer(Colours.palette.m3surfaceContainerHigh, 2)

                topLeftRadius: stateLayer.pressed ? Tokens.rounding.medium : isCurrentPage ? Tokens.rounding.extraLargeIncreased : (isUnlocking && modelData.originalIndex === 2) ? Tokens.rounding.extraLarge : isCategoryStart ? Tokens.rounding.extraLarge : Tokens.rounding.extraSmall
                topRightRadius: stateLayer.pressed ? Tokens.rounding.medium : isCurrentPage ? Tokens.rounding.extraLargeIncreased : (isUnlocking && modelData.originalIndex === 2) ? Tokens.rounding.extraLarge : isCategoryStart ? Tokens.rounding.extraLarge : Tokens.rounding.extraSmall
                bottomLeftRadius: stateLayer.pressed ? Tokens.rounding.medium : isCurrentPage ? Tokens.rounding.extraLargeIncreased : (isUnlocking && modelData.originalIndex === 1) ? Tokens.rounding.extraLarge : isCategoryEnd ? Tokens.rounding.extraLarge : Tokens.rounding.extraSmall
                bottomRightRadius: stateLayer.pressed ? Tokens.rounding.medium : isCurrentPage ? Tokens.rounding.extraLargeIncreased : (isUnlocking && modelData.originalIndex === 1) ? Tokens.rounding.extraLarge : isCategoryEnd ? Tokens.rounding.extraLarge : Tokens.rounding.extraSmall

                RadiusBehavior on topLeftRadius {}
                RadiusBehavior on topRightRadius {}
                RadiusBehavior on bottomLeftRadius {}
                RadiusBehavior on bottomRightRadius {}

                StateLayer {
                    id: stateLayer

                    anchors.fill: parent
                    topLeftRadius: parent.topLeftRadius
                    topRightRadius: parent.topRightRadius
                    bottomLeftRadius: parent.bottomLeftRadius
                    bottomRightRadius: parent.bottomRightRadius

                    onClicked: {
                        const pagina = PageRegistry.pages[item.modelData.originalIndex];
                        if (pagina.editor)
                            root.abrirEditor(pagina.editor);
                        else
                            root.nState.currentPageIdx = item.modelData.originalIndex;
                    }
                }

                RowLayout {
                    id: layout

                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: Tokens.padding.large
                    spacing: Tokens.spacing.medium

                    opacity: modelData.originalIndex === 2 ? item.animSlide : 1.0

                    StyledRect {
                        Layout.fillHeight: true
                        Layout.topMargin: -1
                        Layout.bottomMargin: -1
                        implicitWidth: height

                        radius: Tokens.rounding.full
                        color: item.isCurrentPage ? Colours.palette.m3primary : Colours.palette.m3secondaryContainer

                        MaterialIcon {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: 1

                            text: item.modelData.icon
                            color: item.isCurrentPage ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                            fontStyle: Tokens.font.icon.builders.medium.weight(Font.Medium).build()
                            grade: 25
                            fill: item.modelData.noFill ? 0 : 1
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: item.modelData.label
                            font: Tokens.font.body.medium
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: item.modelData.description
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.label.small
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }

    component RadiusBehavior: Behavior {
        Anim {
            type: Anim.DefaultEffects
        }
    }
}
