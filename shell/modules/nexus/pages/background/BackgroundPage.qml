import QtQuick.Layouts
import Eclipse.Config
import qs.services
import qs.modules.nexus
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Elementos do plano de fundo")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // Widgets da área de trabalho (modules/widgets): abre o modo de edição com a galeria
        NavRow {
            first: true
            visible: Plugins.ativo("widgets")
            icon: "widgets"
            text: Tr.tr("Widgets")
            subtext: Widgets.instancias.length === 0 ? Tr.tr("Adicionar widgets à área de trabalho · Super+Alt+W") : Widgets.instancias.length === 1 ? Tr.tr("1 widget na área de trabalho · Super+Alt+W") : Tr.tr("%1 widgets na área de trabalho · Super+Alt+W").arg(Widgets.instancias.length)
            onClicked: {
                Widgets.abrirGaleria("");
                Qt.callLater(() => WindowFactory.close());
            }
        }

        // Relógio único: estilos Eclipse, cookie e digital (página do end-4, índice 4).
        // A página antiga do relógio do Eclipse (índice 1) fica sem atalho
        NavRow {
            first: !Plugins.ativo("widgets")
            icon: "schedule"
            text: Tr.tr("Relógio na área de trabalho")
            subtext: Tr.tr("Eclipse, cookie ou digital")
            onClicked: root.nState.openSubPage(4)
        }

        NavRow {
            icon: "lyrics"
            text: Tr.tr("Letras na área de trabalho")
            subtext: root.targetConfig.background.desktopLyrics.enabled ? Tr.tr("Ativado") : Tr.tr("Desativado")
            onClicked: root.nState.openSubPage(2)
        }

        NavRow {
            icon: "equalizer"
            text: Tr.tr("Visualizador no plano de fundo")
            subtext: root.targetConfig.background.visualiser.enabled ? Tr.tr("Ativado") : Tr.tr("Desativado")
            onClicked: root.nState.openSubPage(3)
        }

        NavRow {
            icon: "graphic_eq"
            text: Tr.tr("Wallpaper no ritmo")
            subtext: ShellExtras.wallBeat ? Tr.tr("Ativado") : Tr.tr("Desativado")
            onClicked: root.nState.openSubPage(5)
        }

        NavRow {
            last: true
            icon: "3d_rotation"
            text: Tr.tr("Paralaxe")
            subtext: ShellExtras.parallax ? Tr.tr("Ativado") : Tr.tr("Desativado")
            onClicked: root.nState.openSubPage(6)
        }

    }
}
