pragma Singleton

import QtQuick
import Quickshell
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.services
import qs.modules.nexus
import qs.i18n

Singleton {
    id: root

    // última janela aberta (para o IPC abrir página / fechar)
    property var current: null

    function create(parent: Item, props: var): void {
        current = nexusComp.createObject(parent ?? dummy, props);
    }

    // página p, subpágina s (0 = raiz), na janela já aberta ou numa nova
    function openPage(p: int, s: int): void {
        if (!current)
            create();
        current.nState.openSearchResult(p, s);
    }

    function close(): void {
        current?.destroy();
        current = null;
    }

    QtObject {
        id: dummy
    }

    Component {
        id: nexusComp

        FloatingWindow {
            id: win

            readonly property alias nState: nexus.nState

            Component.onDestruction: if (root.current === win) root.current = null

            color: Colours.tPalette.m3surface
            surfaceFormat.opaque: false

            onVisibleChanged: {
                if (!visible)
                    destroy();
            }

            implicitWidth: nexus.implicitWidth
            implicitHeight: nexus.implicitHeight

            minimumSize.width: contentItem.Tokens.sizes.nexus.minWidth
            minimumSize.height: contentItem.Tokens.sizes.nexus.minHeight

            contentItem.Config.screen: screen.name
            contentItem.Tokens.screen: screen.name

            title: Tr.tr("Nexus — %1").arg(PageRegistry.pages[nexus.nState.currentPageIdx].label)

            Nexus {
                id: nexus

                anchors.fill: parent
                nState.screen: win.screen
                nState.isWindow: true
                onClose: win.destroy()
            }

            Behavior on color {
                CAnim {}
            }
        }
    }
}
