pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Opções extras do shell que não cabem no schema compilado do GlobalConfig.
// Ficam em ~/.config/eclipse/extras.json (mesmo esquema do DockSettings).
Singleton {
    id: root

    // Primeiro bloqueio depois de ligar o PC usa a tela de boot (os outros, a clássica)
    property alias firstBootLock: adapter.firstBootLock
    // Intro animada (anéis + saudação) antes dessa tela
    property alias introEnabled: adapter.introEnabled
    // Sons do primeiro boot (intro e ao desbloquear)
    property alias introSound: adapter.introSound
    // Sons novos também nos bloqueios normais
    property alias modernSounds: adapter.modernSounds
    // Apps abertos ao iniciar a sessão: [{ name, id?, command?, enabled }]
    property alias autostart: adapter.autostart
    // Painel: aba do Elo e o que aparece nela
    property alias dashElo: adapter.dashElo
    property alias eloBattery: adapter.eloBattery
    property alias eloNotifs: adapter.eloNotifs
    property alias eloMaxNotifs: adapter.eloMaxNotifs
    property alias eloShareButton: adapter.eloShareButton
    property alias eloMirrorButton: adapter.eloMirrorButton
    property alias eloOpenButton: adapter.eloOpenButton
    property alias eloWallpaper: adapter.eloWallpaper
    // Cheatsheet (Super+/): aba de comandos, categorias de atalhos escondidas e
    // encolher pra caber tudo na tela sem rolar
    property alias cheatsheetCommands: adapter.cheatsheetCommands
    property alias cheatsheetHidden: adapter.cheatsheetHidden
    property alias cheatsheetFit: adapter.cheatsheetFit
    // Aba Mídia do painel: efeitos opcionais (desligados = mais leve)
    property alias mediaBgShapes: adapter.mediaBgShapes
    property alias mediaVisualiser: adapter.mediaVisualiser
    property alias mediaVisualiserBars: adapter.mediaVisualiserBars
    property alias mediaCoverRotate: adapter.mediaCoverRotate
    property alias mediaWavyProgress: adapter.mediaWavyProgress
    property alias mediaLyricGlow: adapter.mediaLyricGlow
    property alias mediaShowLyrics: adapter.mediaShowLyrics
    property alias mediaFullTitle: adapter.mediaFullTitle
    // Wallpaper no ritmo (services/WallBeat.qml): modo pulsar | balancar | ambos;
    // wallBeatApps vazio = som de todos os apps
    property alias wallBeat: adapter.wallBeat
    property alias wallBeatMode: adapter.wallBeatMode
    property alias wallBeatIntensity: adapter.wallBeatIntensity
    property alias wallBeatOnlyPlaying: adapter.wallBeatOnlyPlaying
    // Paralaxe (Nexus › Elementos do plano de fundo › Paralaxe): zoom fixo e o wallpaper
    // desliza com o workspace (services/Parallax.qml). parallaxDirection = horizontal |
    // vertical (próximo workspace = vista para a direita / para baixo; parallaxInvert troca).
    // parallaxWorkspaces 0 = Parallax.maxWorkspaces (20); trava no fim, não dá a volta. parallaxWidgets = relógio,
    // clima e letras andam junto (parallaxWidgetsFactor × o deslocamento do wallpaper)
    property alias parallax: adapter.parallax
    property alias parallaxZoom: adapter.parallaxZoom
    property alias parallaxDirection: adapter.parallaxDirection
    property alias parallaxInvert: adapter.parallaxInvert
    property alias parallaxWidgets: adapter.parallaxWidgets
    property alias parallaxWidgetsFactor: adapter.parallaxWidgetsFactor
    property alias parallaxWorkspaces: adapter.parallaxWorkspaces
    property alias parallaxSidebar: adapter.parallaxSidebar
    property alias parallaxDuration: adapter.parallaxDuration
    // Plugins (Nexus › Plugins)
    property alias pluginTailscale: adapter.pluginTailscale
    property alias wallBeatApps: adapter.wallBeatApps
    // Launcher: abas Recentes / A–Z / categorias (Nexus › Painéis › Launcher)
    property alias launcherTabs: adapter.launcherTabs
    property alias launcherTabNames: adapter.launcherTabNames
    property alias launcherTabOrder: adapter.launcherTabOrder
    property alias launcherTabsHidden: adapter.launcherTabsHidden
    // Tema de sons (Nexus › Áudio › Tema de sons): pasta em ~/.local/share/sounds ou
    // /usr/share/sounds; vazio = sons padrão do Eclipse. soundGen = parâmetros do gerador
    property alias soundTheme: adapter.soundTheme
    property alias soundGen: adapter.soundGen
    // Som das notificações (os outros sons têm toggle no GlobalConfig.audio.sounds)
    property alias notifSound: adapter.notifSound
    // Barra lateral (estilo ii): banner = "wallpaper" | "custom" (imagem/gif/vídeo em
    // sidebarBannerPath; gif/vídeo viram um mp4 pequeno em ~/.cache/eclipse/banner);
    // sidebarQuick = sliders + blocos + atalhos; sidebarCalendar = calendário embaixo
    property alias sidebarBanner: adapter.sidebarBanner
    property alias sidebarBannerPath: adapter.sidebarBannerPath
    property alias sidebarQuick: adapter.sidebarQuick
    property alias sidebarCalendar: adapter.sidebarCalendar
    // controles recolhidos (só o cabeçalho) e a página aberta (0 = blocos, 1 = atalhos)
    property alias sidebarControlesRecolhido: adapter.sidebarControlesRecolhido
    property alias sidebarControlesPagina: adapter.sidebarControlesPagina
    property alias sidebarBannerBlur: adapter.sidebarBannerBlur
    // mês aberto no cartão do calendário da gaveta de baixo (a agenda aparece sempre)
    property alias utilitiesMes: adapter.utilitiesMes
    property alias utilitiesPagina: adapter.utilitiesPagina
    // Clima: previsão por hora começa recolhida
    // Não salvo: segura o wallpaper escondido no começo da sessão até o Lock decidir
    // se é o primeiro boot, pra ele não aparecer antes da intro
    property bool bootHold: true

    Timer {
        running: root.bootHold
        interval: 10000
        onTriggered: root.bootHold = false
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.config/eclipse/extras.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property bool firstBootLock: true
            property bool introEnabled: true
            property bool introSound: true
            property bool modernSounds: false
            property var autostart: []
            property bool dashElo: true
            property bool eloBattery: true
            property bool eloNotifs: true
            property int eloMaxNotifs: 4
            property bool eloShareButton: true
            property bool eloMirrorButton: true
            property bool eloOpenButton: true
            property bool eloWallpaper: true
            property bool cheatsheetCommands: true
            property var cheatsheetHidden: []
            property bool cheatsheetFit: true
            property bool mediaBgShapes: false
            property bool mediaVisualiser: true
            property int mediaVisualiserBars: 16
            property bool mediaCoverRotate: false
            property bool mediaWavyProgress: false
            property bool mediaLyricGlow: false
            property bool mediaShowLyrics: true
            property bool mediaFullTitle: false
            property bool wallBeat: false
            property string wallBeatMode: "ambos"
            property real wallBeatIntensity: 1.0
            property bool wallBeatOnlyPlaying: true
            property bool parallax: false
            property real parallaxZoom: 1.3
            property string parallaxDirection: "horizontal"
            property bool parallaxInvert: false
            property bool parallaxWidgets: false
            property real parallaxWidgetsFactor: 1.2
            property int parallaxWorkspaces: 0
            property bool parallaxSidebar: true
            property int parallaxDuration: 600
            property bool pluginTailscale: true
            property var wallBeatApps: []
            property bool launcherTabs: true
            property bool launcherTabNames: true
            property var launcherTabOrder: []
            property var launcherTabsHidden: []
            property string soundTheme: ""
            property bool notifSound: true
            property string sidebarBanner: "wallpaper"
            property string sidebarBannerPath: ""
            property bool sidebarQuick: true
            property bool sidebarCalendar: true
            property bool sidebarControlesRecolhido: false
            property int sidebarControlesPagina: 0
            property real sidebarBannerBlur: 0.6
            property bool utilitiesMes: false
            property int utilitiesPagina: 0
            property var soundGen: ({ estilo: "gota", tom: -7, eco: 0.4, cauda: 0.6, volume: 1.0, ritmo: 1.0 })
        }
    }
}
