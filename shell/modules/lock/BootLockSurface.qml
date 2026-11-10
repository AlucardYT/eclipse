pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import M3Shapes
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.effects
import qs.components.images
import qs.services
import qs.utils
import "center"
import qs.i18n

// Tela do primeiro boot (só o primeiro bloqueio depois de ligar; os outros usam a
// LockSurface clássica). 2D e calma, tema espacial: céu estrelado, planeta com anel e
// lua; na intro o planeta nasce no centro e depois vai pro canto. Relógio,
// balão de pensamento na foto, clima, mini fetch e botões de energia.
// Sempre escura: usa só as cores "Fixed" do tema, que não mudam entre claro/escuro.
WlSessionLockSurface {
    id: root

    required property WlSessionLock lock
    required property Pam pam
    required property bool playIntro

    readonly property alias unlocking: unlockAnim.running
    readonly property real sc: Math.max(0.6, Math.min(1.4, (root.screen?.height ?? 1080) / 1080))
    readonly property bool wide: width > 1300 * sc
    readonly property string userName: {
        const u = Quickshell.env("USER") ?? "";
        return u.length > 0 ? u[0].toUpperCase() + u.slice(1) : "";
    }
    readonly property string greeting: {
        const h = Time.hours;
        if (h >= 5 && h < 12)
            return Tr.tr("Bom dia");
        if (h >= 12 && h < 18)
            return Tr.tr("Boa tarde");
        return Tr.tr("Boa noite");
    }

    // ── Paleta escura fixa ──────────────────────────────────────────
    readonly property color cBg: Qt.tint("#0c0d11", Qt.alpha(Colours.palette.m3primaryFixedDim, 0.05))
    readonly property color cCard: Qt.alpha("#ffffff", 0.045)
    readonly property color cCardHi: Qt.alpha("#ffffff", 0.08)
    readonly property color cBorder: Qt.alpha("#ffffff", 0.07)
    readonly property color cText: "#e7e8ed"
    readonly property color cDim: Qt.alpha(cText, 0.6)
    readonly property color cFaint: Qt.alpha(cText, 0.35)
    readonly property color cAccent: Colours.palette.m3primaryFixedDim
    readonly property color cAccent2: Colours.palette.m3secondaryFixedDim
    readonly property color cAccent3: Colours.palette.m3tertiaryFixedDim
    readonly property color cOnAccent: Colours.palette.m3onPrimaryFixed
    readonly property color cError: "#f2b8b5"

    contentItem.Config.screen: screen?.name ?? ""
    contentItem.Tokens.screen: screen?.name ?? ""

    color: "transparent"

    Connections {
        function onUnlock(): void {
            introAnim.stop();
            unlockAnim.start();
        }

        target: root.lock
    }

    Component.onCompleted: {
        if (playIntro) {
            introAnim.start();
            if (root.screen === Quickshell.screens[0])
                Audio.playStartup();
        } else {
            enterAnim.start();
        }
    }

    // ── Estado da cena ──────────────────────────────────────────────
    // phase: 0 = planeta no centro (intro), 1 = planeta no canto (tela de bloqueio)
    property real starsIn: playIntro ? 0 : 1
    property real planetIn: playIntro ? 0 : 1
    property real ringIn: playIntro ? 0 : 1
    property real moonIn: playIntro ? 0 : 1
    property real words: 0
    property real phase: playIntro ? 0 : 1

    // ── Animações ───────────────────────────────────────────────────

    // Sem intro: a cena aparece direto na pose de bloqueio
    ParallelAnimation {
        id: enterAnim

        NumberAnimation {
            target: backdrop
            property: "opacity"
            to: 1
            duration: 700
            easing.type: Easing.OutCubic
        }
        ScriptAction {
            script: uiEnter.start()
        }
    }

    SequentialAnimation {
        id: introAnim

        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "starsIn"
                to: 1
                duration: 1200
                easing.type: Easing.OutCubic
            }
            SequentialAnimation {
                PauseAnimation {
                    duration: 240
                }
                NumberAnimation {
                    target: root
                    property: "planetIn"
                    to: 1
                    duration: 1080
                    easing.type: Easing.OutCubic
                }
            }
            SequentialAnimation {
                PauseAnimation {
                    duration: 660
                }
                NumberAnimation {
                    target: root
                    property: "ringIn"
                    to: 1
                    duration: 900
                    easing.type: Easing.OutCubic
                }
            }
            SequentialAnimation {
                PauseAnimation {
                    duration: 900
                }
                NumberAnimation {
                    target: root
                    property: "moonIn"
                    to: 1
                    duration: 720
                }
            }
            SequentialAnimation {
                PauseAnimation {
                    duration: 1140
                }
                NumberAnimation {
                    target: root
                    property: "words"
                    to: 1
                    duration: 720
                    easing.type: Easing.OutCubic
                }
            }
        }
        PauseAnimation {
            duration: 500
        }
        // o planeta vai pro canto e a tela de bloqueio entra
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "words"
                to: 0
                duration: 300
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                target: root
                property: "phase"
                to: 1
                duration: 1080
                easing.type: Easing.InOutCubic
            }
            SequentialAnimation {
                PauseAnimation {
                    duration: 540
                }
                ScriptAction {
                    script: uiEnter.start()
                }
            }
        }
    }

    ParallelAnimation {
        id: uiEnter

        NumberAnimation {
            target: ui
            property: "opacity"
            to: 1
            duration: 650
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: ui
            property: "slide"
            to: 0
            duration: 800
            easing.type: Easing.OutQuart
        }
    }

    SequentialAnimation {
        id: unlockAnim

        ParallelAnimation {
            NumberAnimation {
                target: ui
                property: "opacity"
                to: 0
                duration: 300
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                target: ui
                property: "scale"
                to: 1.04
                duration: 400
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                target: greetingCol
                property: "opacity"
                to: 0
                duration: 300
            }
            SequentialAnimation {
                PauseAnimation {
                    duration: 150
                }
                NumberAnimation {
                    target: backdrop
                    property: "opacity"
                    to: 0
                    duration: 700
                    easing.type: Easing.InOutCubic
                }
            }
        }
        PropertyAction {
            target: root.lock
            property: "locked"
            value: false
        }
    }

    // ── Cena: céu estrelado 2D com planeta, anel e lua ──────────────

    Item {
        id: backdrop

        anchors.fill: parent
        opacity: root.playIntro ? 1 : 0

        Rectangle {
            anchors.fill: parent
            color: root.cBg
        }

        // nebulosa: duas manchas de cor bem fracas
        Item {
            anchors.fill: parent
            opacity: root.starsIn * 0.16

            Blob {
                colour: root.cAccent3
                size: root.height * 0.9
                cx: root.width * 0.72
                cy: root.height * 0.3
                phase: 0
            }
            Blob {
                colour: root.cAccent
                size: root.height * 0.8
                cx: root.width * 0.25
                cy: root.height * 0.75
                phase: 2.5
            }
        }

        // estrelas (posições fixas, geradas com semente)
        Item {
            id: sky

            readonly property var stars: {
                let seed = 7;
                const rnd = () => {
                    seed = (seed * 16807) % 2147483647;
                    return (seed - 1) / 2147483646;
                };
                const list = [];
                for (let i = 0; i < 150; i++)
                    list.push({
                        x: rnd(),
                        y: rnd(),
                        s: 1.3 + rnd() * rnd() * 2.8,
                        a: 0.35 + rnd() * 0.6,
                        tw: rnd() < 0.35,
                        d: 2200 + rnd() * 3800,
                        warm: rnd() < 0.25
                    });
                return list;
            }

            anchors.fill: parent
            opacity: root.starsIn

            Repeater {
                model: sky.stars

                Rectangle {
                    id: star

                    required property var modelData

                    x: modelData.x * sky.width
                    y: modelData.y * sky.height
                    width: modelData.s * root.sc
                    height: width
                    radius: width / 2
                    color: modelData.warm ? Qt.tint(root.cText, Qt.alpha(root.cAccent3, 0.6)) : root.cText
                    opacity: modelData.a

                    SequentialAnimation on opacity {
                        running: star.modelData.tw && backdrop.opacity > 0
                        loops: Animation.Infinite

                        NumberAnimation {
                            to: star.modelData.a * 0.25
                            duration: star.modelData.d
                            easing.type: Easing.InOutSine
                        }
                        NumberAnimation {
                            to: star.modelData.a
                            duration: star.modelData.d
                            easing.type: Easing.InOutSine
                        }
                    }
                }
            }

            // estrela cadente de vez em quando
            Rectangle {
                id: meteor

                property real p: 0
                property real sx
                property real sy

                width: 120 * root.sc
                height: 1.6 * root.sc
                radius: height / 2
                rotation: 28
                transformOrigin: Item.Right
                x: sx + p * 260 * root.sc - width
                y: sy + p * 140 * root.sc
                opacity: Math.sin(p * Math.PI) * 0.8
                visible: p > 0 && p < 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal

                    GradientStop {
                        position: 0
                        color: "transparent"
                    }
                    GradientStop {
                        position: 1
                        color: root.cText
                    }
                }

                NumberAnimation on p {
                    id: meteorAnim

                    running: false
                    from: 0
                    to: 1
                    duration: 900
                    easing.type: Easing.InQuad
                }

                Timer {
                    running: backdrop.opacity > 0 && root.starsIn > 0.9
                    repeat: true
                    interval: 11000
                    onTriggered: {
                        meteor.sx = sky.width * (0.35 + Math.random() * 0.5);
                        meteor.sy = sky.height * Math.random() * 0.3;
                        meteorAnim.restart();
                    }
                }
            }
        }

        // planetinha distante
        Planet {
            r: root.height * 0.022
            x: root.width * 0.86 - r
            y: root.height * 0.13 - r
            bodyA: Qt.darker(root.cAccent3, 1.05)
            bodyB: Qt.darker(root.cAccent3, 1.25)
            bodyC: Qt.darker(root.cAccent3, 1.5)
            opacity: root.starsIn * 0.9
            showRing: false
        }

        // o planeta principal
        Planet {
            id: planet

            readonly property real ix: root.width * 0.5
            readonly property real iy: root.height * 0.38
            readonly property real lx: root.width * 0.15
            readonly property real ly: root.height * 0.22

            r: (root.height * 0.13 * (1 - root.phase) + root.height * 0.08 * root.phase) * (0.75 + 0.25 * root.planetIn)
            x: ix + (lx - ix) * root.phase - r
            y: iy + (ly - iy) * root.phase - r + (1 - root.planetIn) * 30 * root.sc
            opacity: root.planetIn
            bodyA: root.cAccent
            bodyB: Qt.darker(root.cAccent, 1.25)
            bodyC: root.cAccent3
            ringA: root.ringIn
            moonA: root.moonIn
            showRing: true
            showMoon: true
        }

        // vinheta
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: Qt.alpha(root.cBg, 0.3)
                }
                GradientStop {
                    position: 0.5
                    color: "transparent"
                }
                GradientStop {
                    position: 1
                    color: Qt.alpha(root.cBg, 0.6)
                }
            }
        }
    }

    // ── Saudação da intro (embaixo do planeta) ──────────────────────

    ColumnLayout {
        id: greetingCol

        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height * 0.38 + root.height * 0.13 * 1.05 + 70 * root.sc + (1 - root.words) * 18 * root.sc
        spacing: Tokens.spacing.small
        opacity: root.words
        visible: root.playIntro && opacity > 0

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: `${root.greeting}, ${root.userName}`
            color: root.cText
            font: Tokens.font.headline.builders.large.scale(1.5 * root.sc).weight(Font.DemiBold).build()
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Tr.tr("Bem-vindo de volta")
            color: root.cDim
            font: Tokens.font.title.builders.medium.scale(root.sc).build()
        }
    }


    // ── Tela de bloqueio ────────────────────────────────────────────

    Item {
        id: ui

        property real slide: 40 * root.sc

        anchors.fill: parent
        opacity: 0
        transform: Translate {
            y: ui.slide
        }

        // Data + relógio
        ColumnLayout {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.09
            spacing: 0

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: {
                    const t = Time.date.toLocaleDateString(Tr.locale, Tr.trCtx("dddd, d 'de' MMMM", "date format"));
                    return t.length > 0 ? t[0].toUpperCase() + t.slice(1) : t;
                }
                color: root.cDim
                font: Tokens.font.title.builders.large.scale(1.1 * root.sc).weight(Font.Medium).build()
            }

            Row {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: -Tokens.spacing.medium * root.sc
                spacing: Tokens.spacing.small * root.sc

                StyledText {
                    text: Time.hourStr
                    color: root.cAccent
                    font: Tokens.font.headline.builders.large.scale(5.8 * root.sc).weight(Font.Bold).width(40).build()
                }

                StyledText {
                    text: ":"
                    color: root.cAccent2
                    font: Tokens.font.headline.builders.large.scale(5.8 * root.sc).weight(Font.Bold).width(40).build()

                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        NumberAnimation {
                            from: 1
                            to: 0.35
                            duration: 1200
                            easing.type: Easing.InOutSine
                        }
                        NumberAnimation {
                            from: 0.35
                            to: 1
                            duration: 1200
                            easing.type: Easing.InOutSine
                        }
                    }
                }

                StyledText {
                    text: Time.minuteStr
                    color: root.cAccent
                    font: Tokens.font.headline.builders.large.scale(5.8 * root.sc).weight(Font.Bold).width(40).build()
                }
            }
        }

        // Clima (esquerda)
        Card {
            id: weatherCard

            visible: root.wide
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.07
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: parent.height * 0.08
            implicitWidth: 340 * root.sc
            implicitHeight: weatherCol.implicitHeight + pad * 2

            ColumnLayout {
                id: weatherCol

                anchors.fill: parent
                anchors.margins: weatherCard.pad
                spacing: Tokens.spacing.medium * root.sc

                CardTitle {
                    icon: "partly_cloudy_day"
                    text: Weather.city || Tr.tr("Clima")
                }

                RowLayout {
                    spacing: Tokens.spacing.large * root.sc

                    MaterialIcon {
                        text: Weather.icon
                        color: root.cAccent
                        fontStyle: Tokens.font.icon.size(46 * root.sc).build()
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            text: Weather.cc ? Weather.temp : "--"
                            color: root.cText
                            font: Tokens.font.headline.builders.large.scale(1.15 * root.sc).weight(Font.DemiBold).build()
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: Weather.description
                            color: root.cDim
                            elide: Text.ElideRight
                            font: Tokens.font.body.builders.medium.scale(root.sc).build()
                        }
                    }
                }

                RowLayout {
                    visible: !!Weather.cc
                    spacing: Tokens.spacing.large * root.sc

                    MiniStat {
                        icon: "thermostat"
                        text: Tr.tr("sensação %1").arg(Weather.feelsLike)
                    }
                    MiniStat {
                        icon: "humidity_percentage"
                        text: `${Weather.humidity}%`
                    }
                }

                // próximas horas
                Row {
                    Layout.topMargin: Tokens.spacing.small * root.sc
                    visible: Weather.hourlyForecast.length > 0

                    Repeater {
                        model: Math.min(5, Weather.hourlyForecast.length)

                        ColumnLayout {
                            id: hour

                            required property int index
                            readonly property var cond: Weather.hourlyForecast[index]

                            width: (weatherCard.implicitWidth - weatherCard.pad * 2) / 5
                            spacing: 2 * root.sc

                            StyledText {
                                Layout.alignment: Qt.AlignHCenter
                                text: `${hour.cond.hour}h`
                                color: root.cFaint
                                font: Tokens.font.body.builders.small.scale(root.sc).build()
                            }
                            MaterialIcon {
                                Layout.alignment: Qt.AlignHCenter
                                text: hour.cond.icon
                                color: root.cAccent2
                                fontStyle: Tokens.font.icon.size(20 * root.sc).build()
                            }
                            StyledText {
                                Layout.alignment: Qt.AlignHCenter
                                text: `${hour.cond.tempC}°`
                                color: root.cDim
                                font: Tokens.font.body.builders.small.scale(root.sc).build()
                            }
                        }
                    }
                }
            }
        }

        // Mini fetch (direita)
        Card {
            id: fetchCard

            visible: root.wide
            anchors.right: parent.right
            anchors.rightMargin: parent.width * 0.07
            anchors.verticalCenter: weatherCard.verticalCenter
            implicitWidth: 360 * root.sc
            implicitHeight: fetchCol.implicitHeight + pad * 2

            ColumnLayout {
                id: fetchCol

                anchors.fill: parent
                anchors.margins: fetchCard.pad
                spacing: Tokens.spacing.medium * root.sc

                RowLayout {
                    spacing: Tokens.spacing.medium * root.sc

                    Loader {
                        Layout.preferredWidth: 26 * root.sc
                        Layout.preferredHeight: 26 * root.sc
                        sourceComponent: SysInfo.isDefaultLogo ? eclipseLogo : distroLogo
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: `${SysInfo.user}@${SysInfo.hostname || "linux"}`
                        color: root.cText
                        elide: Text.ElideRight
                        font: Tokens.font.mono.builders.medium.scale(root.sc).weight(Font.DemiBold).build()
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: root.cBorder
                }

                Repeater {
                    model: [
                        ["SO", SysInfo.osPrettyName || SysInfo.osName],
                        ["Kernel", SysInfo.kernel],
                        ["WM", SysInfo.wm],
                        ["Shell", SysInfo.shell],
                        ["CPU", hw.cpu],
                        ["GPU", hw.gpu],
                        ["RAM", hw.ram],
                        ["Pacotes", hw.pkgs]
                    ].filter(r => !!r[1])

                    RowLayout {
                        id: fetchRow

                        required property var modelData

                        Layout.fillWidth: true
                        spacing: Tokens.spacing.medium * root.sc

                        StyledText {
                            Layout.preferredWidth: 78 * root.sc
                            text: fetchRow.modelData[0]
                            color: root.cAccent
                            font: Tokens.font.mono.builders.small.scale(root.sc).weight(Font.DemiBold).build()
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: fetchRow.modelData[1]
                            color: root.cDim
                            elide: Text.ElideRight
                            font: Tokens.font.mono.builders.small.scale(root.sc).build()
                        }
                    }
                }

                Row {
                    Layout.topMargin: Tokens.spacing.small * root.sc
                    spacing: 8 * root.sc

                    Repeater {
                        model: [root.cAccent, root.cAccent2, root.cAccent3, Colours.palette.m3primaryFixed, Colours.palette.m3secondaryFixed, Colours.palette.m3tertiaryFixed]

                        Rectangle {
                            required property color modelData

                            width: 18 * root.sc
                            height: width
                            radius: width / 2
                            color: modelData
                        }
                    }
                }
            }
        }

        // Foto + balão + nome + senha
        ColumnLayout {
            id: centerCol

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: parent.height * 0.12
            spacing: Tokens.spacing.medium * root.sc

            Item {
                id: pfpBox

                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 112 * root.sc
                implicitHeight: implicitWidth

                MaterialShape {
                    id: pfpShape

                    anchors.centerIn: parent
                    implicitSize: parent.width
                    shape: GlobalConfig.lock.profilePicShape
                    // opaco: a máscara corta onde alpha < 0.5
                    color: Qt.tint(root.cBg, root.cCardHi)
                    layer.enabled: true
                }

                MaterialIcon {
                    anchors.centerIn: parent
                    text: "person"
                    color: root.cDim
                    fontStyle: Tokens.font.icon.size(40 * root.sc).build()
                    visible: pfp.status !== Image.Ready
                }

                // .face é um GIF animado (o 1º quadro é vazio): AnimatedImage
                AnimatedImage {
                    id: pfp

                    anchors.fill: pfpShape
                    source: `file://${Paths.home}/.face`
                    fillMode: Image.PreserveAspectCrop
                    playing: true
                    cache: false

                    layer.enabled: true
                    layer.effect: Mask {
                        maskSource: pfpShape
                    }
                }

                // Balão de pensamento (igual ao do dashboard)
                Rectangle {
                    id: dot1

                    x: parent.width - 2 * root.sc
                    y: parent.height * 0.12
                    width: 10 * root.sc
                    height: width
                    radius: width / 2
                    color: bubble.color
                    visible: bubble.visible
                }

                Rectangle {
                    id: dot2

                    x: dot1.x + dot1.width + 2 * root.sc
                    y: dot1.y - height - 1 * root.sc
                    width: 15 * root.sc
                    height: width
                    radius: width / 2
                    color: bubble.color
                    visible: bubble.visible
                }

                Rectangle {
                    id: bubble

                    readonly property string quote: SysInfo.hyprlandSplashText || ""

                    visible: quote.length > 0
                    x: dot2.x - 6 * root.sc
                    y: dot2.y + dot2.height / 2 - height
                    width: Math.min(300 * root.sc, quoteText.implicitWidth + Tokens.padding.medium * 2 * root.sc)
                    height: quoteText.implicitHeight + Tokens.padding.small * 2 * root.sc
                    radius: Math.min(height / 2, 18 * root.sc)
                    color: Qt.alpha(root.cAccent2, 0.2)
                    border.width: 1
                    border.color: root.cBorder

                    StyledText {
                        id: quoteText

                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, 300 * root.sc - Tokens.padding.medium * 2 * root.sc)
                        text: bubble.quote
                        color: root.cText
                        wrapMode: Text.WordWrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                        font: Tokens.font.body.builders.small.scale(root.sc).vaxis("slnt", -4).build()
                    }
                }
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: root.userName
                color: root.cText
                font: Tokens.font.title.builders.large.scale(1.05 * root.sc).weight(Font.DemiBold).build()
            }

            // Campo de senha próprio (o PasswordInput usa a paleta do tema, que pode ser clara)
            Rectangle {
                id: field

                property real shake: 0

                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Tokens.spacing.small * root.sc
                implicitWidth: 340 * root.sc
                implicitHeight: 50 * root.sc
                radius: height / 2
                color: root.cCard
                border.width: 1
                border.color: activeFocus ? Qt.alpha(root.cAccent, 0.45) : root.cBorder
                transform: Translate {
                    x: field.shake
                }

                focus: true
                onActiveFocusChanged: {
                    if (!activeFocus)
                        forceActiveFocus();
                }
                Keys.onPressed: event => {
                    if (root.unlocking)
                        return;
                    root.pam.handleKey(event);
                }

                SequentialAnimation {
                    id: shakeAnim

                    NumberAnimation {
                        target: field
                        property: "shake"
                        to: -10 * root.sc
                        duration: 60
                    }
                    NumberAnimation {
                        target: field
                        property: "shake"
                        to: 8 * root.sc
                        duration: 80
                    }
                    NumberAnimation {
                        target: field
                        property: "shake"
                        to: -5 * root.sc
                        duration: 80
                    }
                    NumberAnimation {
                        target: field
                        property: "shake"
                        to: 0
                        duration: 90
                    }
                }

                Connections {
                    function onStateChanged(): void {
                        if (root.pam.state === Pam.Failed || root.pam.state === Pam.MaxTries)
                            shakeAnim.restart();
                    }

                    target: root.pam
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.IBeamCursor
                    onClicked: field.forceActiveFocus()
                }

                MaterialIcon {
                    id: lockIcon

                    anchors.left: parent.left
                    anchors.leftMargin: 18 * root.sc
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.pam.passwd.active ? "hourglass_top" : "lock"
                    color: root.cDim
                    fontStyle: Tokens.font.icon.size(20 * root.sc).build()
                }

                StyledText {
                    anchors.centerIn: parent
                    text: root.pam.passwd.active ? Tr.tr("Verificando...") : root.pam.state === Pam.MaxTries ? Tr.tr("Limite de tentativas atingido") : Tr.tr("Digite sua senha")
                    color: root.cFaint
                    opacity: root.pam.buffer.length > 0 ? 0 : 1
                    font: Tokens.font.body.builders.medium.scale(root.sc).build()

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 150
                        }
                    }
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 7 * root.sc

                    Repeater {
                        model: Math.min(root.pam.buffer.length, 20)

                        Rectangle {
                            width: 9 * root.sc
                            height: width
                            radius: width / 2
                            color: root.cAccent

                            NumberAnimation on scale {
                                from: 0
                                to: 1
                                duration: 160
                                easing.type: Easing.OutBack
                            }
                        }
                    }
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 7 * root.sc
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.height - 14 * root.sc
                    height: width
                    radius: width / 2
                    color: root.pam.buffer.length > 0 ? root.cAccent : "transparent"
                    scale: goMouse.pressed ? 0.9 : 1

                    Behavior on color {
                        ColorAnimation {
                            duration: 200
                        }
                    }

                    MaterialIcon {
                        anchors.centerIn: parent
                        text: "arrow_forward"
                        color: root.pam.buffer.length > 0 ? root.cOnAccent : root.cFaint
                        fontStyle: Tokens.font.icon.size(20 * root.sc).build()
                    }

                    MouseArea {
                        id: goMouse

                        anchors.fill: parent
                        cursorShape: root.pam.buffer ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: root.pam.buffer && root.pam.passwd.start()
                    }
                }
            }

            // Mensagens (senha errada, caps lock...) vêm do StateMessage escondido
            StyledText {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 520 * root.sc
                Layout.preferredHeight: implicitHeight
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: stateMsg.msg || stateMsg.stateMsg
                color: stateMsg.msg ? root.cError : root.cDim
                opacity: text ? 1 : 0
                font: Tokens.font.body.builders.small.scale(root.sc).build()

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                    }
                }
            }

            StateMessage {
                id: stateMsg

                visible: false
                pam: root.pam
            }
        }

        // Energia (canto inferior direito): clique duas vezes pra confirmar
        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 36 * root.sc
            spacing: 10 * root.sc

            PowerButton {
                icon: "logout"
                label: Tr.tr("Sair")
                onConfirmed: SessionManager.logout()
            }
            PowerButton {
                icon: "bedtime"
                label: Tr.tr("Suspender")
                onConfirmed: SessionManager.suspend()
            }
            PowerButton {
                icon: "restart_alt"
                label: Tr.tr("Reiniciar")
                onConfirmed: SessionManager.reboot()
            }
            PowerButton {
                icon: "power_settings_new"
                label: Tr.tr("Desligar")
                onConfirmed: SessionManager.poweroff()
            }
        }
    }

    // ── Dados do fetch (CPU/GPU/RAM/pacotes) ────────────────────────

    QtObject {
        id: hw

        property string cpu
        property string gpu
        property string ram
        property string pkgs
    }

    Process {
        running: true
        command: ["sh", "-c", "grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ *//; s/ [0-9]*-Core Processor//'; " + "lspci 2>/dev/null | grep -iE 'vga|3d' | head -1 | sed -E 's/.*\\[([^]]*)\\][^[]*$/\\1/; s#/.*##'; " + "awk '/MemTotal/{printf \"%.0f GB\\n\", $2/1000000}' /proc/meminfo; " + "pacman -Qq 2>/dev/null | wc -l"]
        stdout: StdioCollector {
            onStreamFinished: {
                const l = text.trim().split("\n");
                hw.cpu = l[0] ?? "";
                hw.gpu = l[1] ?? "";
                hw.ram = l[2] ?? "";
                hw.pkgs = l[3] && l[3] !== "0" ? `${l[3]} (pacman)` : "";
            }
        }
    }

    // no boot a rede pode demorar: tenta o clima de novo até chegar
    Timer {
        running: !Weather.cc
        repeat: true
        triggeredOnStart: true
        interval: 15000
        onTriggered: Weather.reload()
    }

    Component {
        id: eclipseLogo

        Logo {
            topColour: root.cAccent
            bottomColour: root.cAccent3
        }
    }

    Component {
        id: distroLogo

        ColouredIcon {
            source: SysInfo.osLogo
            implicitSize: 26 * root.sc
            colour: root.cAccent
        }
    }

    // ── Componentes ─────────────────────────────────────────────────

    component Card: Rectangle {
        readonly property real pad: 22 * root.sc

        radius: 26 * root.sc
        color: root.cCard
        border.width: 1
        border.color: root.cBorder
    }

    component CardTitle: RowLayout {
        id: cardTitle

        property string icon
        property string text

        spacing: Tokens.spacing.small * root.sc

        MaterialIcon {
            text: cardTitle.icon
            color: root.cAccent2
            fontStyle: Tokens.font.icon.size(18 * root.sc).build()
        }

        StyledText {
            Layout.fillWidth: true
            text: cardTitle.text
            color: root.cDim
            elide: Text.ElideRight
            font: Tokens.font.body.builders.medium.scale(root.sc).weight(Font.Medium).build()
        }
    }

    component MiniStat: Row {
        id: stat

        property string icon
        property string text

        spacing: 4 * root.sc

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            text: stat.icon
            color: root.cFaint
            fontStyle: Tokens.font.icon.size(16 * root.sc).build()
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: stat.text
            color: root.cDim
            font: Tokens.font.body.builders.small.scale(root.sc).build()
        }
    }

    // Item por fora (sem clip) segura a dica; o fundo com clip anima a largura.
    // Antes a dica era filha do Row e virava mais um item dele, empurrando os botões.
    component PowerButton: Item {
        id: pbtn

        property string icon
        property string label
        property bool armed: false

        signal confirmed

        implicitHeight: 46 * root.sc
        implicitWidth: bg.implicitWidth

        Rectangle {
            id: bg

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: parent.implicitHeight
            width: implicitWidth
            implicitWidth: pbtn.armed ? pRow.implicitWidth + 32 * root.sc : height
            radius: height / 2
            color: pbtn.armed ? root.cAccent : pMouse.containsMouse ? root.cCardHi : root.cCard
            border.width: 1
            border.color: pbtn.armed ? "transparent" : root.cBorder
            clip: true

            Behavior on implicitWidth {
                NumberAnimation {
                    duration: 220
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on color {
                ColorAnimation {
                    duration: 180
                }
            }

            Row {
                id: pRow

                anchors.centerIn: parent
                spacing: 6 * root.sc

                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: pbtn.icon
                    color: pbtn.armed ? root.cOnAccent : root.cDim
                    fontStyle: Tokens.font.icon.size(21 * root.sc).build()
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: pbtn.armed
                    text: Tr.tr("%1?").arg(pbtn.label)
                    color: root.cOnAccent
                    font: Tokens.font.body.builders.medium.scale(root.sc).weight(Font.Medium).build()
                }
            }

            MouseArea {
                id: pMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (pbtn.armed) {
                        pbtn.armed = false;
                        pbtn.confirmed();
                    } else {
                        pbtn.armed = true;
                    }
                }
            }
        }

        Timer {
            running: pbtn.armed
            interval: 3000
            onTriggered: pbtn.armed = false
        }

        // dica com o nome ao passar o mouse
        StyledText {
            x: bg.x + bg.width / 2 - width / 2
            y: bg.y - height - 8 * root.sc
            text: pbtn.label
            color: root.cDim
            opacity: pMouse.containsMouse && !pbtn.armed ? 1 : 0
            font: Tokens.font.body.builders.small.scale(root.sc).build()

            Behavior on opacity {
                NumberAnimation {
                    duration: 150
                }
            }
        }
    }

    // mancha redonda com degradê radial (borda some sozinha, sem blur)
    component Blob: Shape {
        id: blob

        required property color colour
        required property real size
        required property real cx
        required property real cy
        required property real phase
        property real t: 0

        width: size
        height: size
        preferredRendererType: Shape.CurveRenderer
        x: cx - size / 2 + Math.cos(t + phase) * size * 0.08
        y: cy - size / 2 + Math.sin(t * 1.3 + phase) * size * 0.06

        NumberAnimation on t {
            running: backdrop.opacity > 0
            loops: Animation.Infinite
            from: 0
            to: Math.PI * 2
            duration: 40000
        }

        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: blob.size / 2
                centerY: blob.size / 2
                centerRadius: blob.size / 2
                focalX: centerX
                focalY: centerY

                GradientStop {
                    position: 0
                    color: blob.colour
                }
                GradientStop {
                    position: 0.45
                    color: Qt.alpha(blob.colour, 0.4)
                }
                GradientStop {
                    position: 1
                    color: Qt.alpha(blob.colour, 0)
                }
            }

            PathAngleArc {
                centerX: blob.size / 2
                centerY: blob.size / 2
                radiusX: blob.size / 2
                radiusY: blob.size / 2
                startAngle: 0
                sweepAngle: 360
            }
        }
    }

    // Planeta 2D chapado: faixas de cor, sombra em crescente, anel inclinado
    // (metade de trás atrás do corpo, metade da frente na frente) e lua em órbita.
    // O item tem tamanho 2r x 2r; anel e órbita vazam para fora.
    component Planet: Item {
        id: pl

        property real r: 50
        property color bodyA
        property color bodyB
        property color bodyC
        property real ringA: 1
        property real moonA: 1
        property bool showRing: false
        property bool showMoon: false
        property real moonAngle: 0
        readonly property real moonBehind: Math.sin(moonAngle * Math.PI / 180) < 0

        width: r * 2
        height: r * 2

        NumberAnimation on moonAngle {
            running: pl.showMoon && backdrop.opacity > 0
            loops: Animation.Infinite
            from: 0
            to: 360
            duration: 60000
        }

        // órbita da lua (linha bem fraca)
        PlanetEllipse {
            visible: pl.showMoon
            z: -2
            rx: pl.r * 2.7
            ry: pl.r * 0.75
            rotation: -12
            from: 0
            sweep: 360
            stroke: Qt.alpha(root.cText, 0.07 * pl.moonA)
            lineW: 1
        }

        // anel: metade de trás
        PlanetEllipse {
            visible: pl.showRing
            z: -1
            rx: pl.r * 1.75 * (0.7 + 0.3 * pl.ringA)
            ry: pl.r * 0.42 * (0.7 + 0.3 * pl.ringA)
            rotation: -12
            from: 180
            sweep: 180 * pl.ringA
            stroke: Qt.alpha(pl.bodyC, 0.75)
            lineW: pl.r * 0.11
        }

        PlanetMoon {
            host: pl
            visible: pl.showMoon && pl.moonBehind
            z: -1
        }

        // corpo: faixas chapadas (paradas de cor duplicadas = borda dura)
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: -1
                fillGradient: LinearGradient {
                    x1: 0
                    y1: 0
                    x2: pl.r * 0.5
                    y2: pl.r * 2

                    GradientStop {
                        position: 0
                        color: pl.bodyA
                    }
                    GradientStop {
                        position: 0.34
                        color: pl.bodyA
                    }
                    GradientStop {
                        position: 0.345
                        color: pl.bodyC
                    }
                    GradientStop {
                        position: 0.44
                        color: pl.bodyC
                    }
                    GradientStop {
                        position: 0.445
                        color: pl.bodyA
                    }
                    GradientStop {
                        position: 0.62
                        color: pl.bodyA
                    }
                    GradientStop {
                        position: 0.625
                        color: pl.bodyB
                    }
                    GradientStop {
                        position: 1
                        color: pl.bodyB
                    }
                }

                PathAngleArc {
                    centerX: pl.r
                    centerY: pl.r
                    radiusX: pl.r
                    radiusY: pl.r
                    startAngle: 0
                    sweepAngle: 360
                }
            }

            // sombra em crescente: escurece a borda de baixo/direita
            ShapePath {
                strokeWidth: -1
                fillGradient: RadialGradient {
                    centerX: pl.r * 0.7
                    centerY: pl.r * 0.65
                    centerRadius: pl.r * 1.55
                    focalX: centerX
                    focalY: centerY

                    GradientStop {
                        position: 0
                        color: "transparent"
                    }
                    GradientStop {
                        position: 0.62
                        color: "transparent"
                    }
                    GradientStop {
                        position: 0.63
                        color: Qt.alpha(root.cBg, 0.35)
                    }
                    GradientStop {
                        position: 1
                        color: Qt.alpha(root.cBg, 0.35)
                    }
                }

                PathAngleArc {
                    centerX: pl.r
                    centerY: pl.r
                    radiusX: pl.r
                    radiusY: pl.r
                    startAngle: 0
                    sweepAngle: 360
                }
            }
        }

        // anel: metade da frente
        PlanetEllipse {
            visible: pl.showRing
            z: 1
            rx: pl.r * 1.75 * (0.7 + 0.3 * pl.ringA)
            ry: pl.r * 0.42 * (0.7 + 0.3 * pl.ringA)
            rotation: -12
            from: 0
            sweep: 180 * pl.ringA
            stroke: Qt.alpha(pl.bodyC, 0.9)
            lineW: pl.r * 0.11
        }

        PlanetMoon {
            host: pl
            visible: pl.showMoon && !pl.moonBehind
            z: 2
        }
    }

    // lua do Planet (componente inline não pode ficar aninhado)
    component PlanetMoon: Rectangle {
        required property Planet host

        readonly property real a: host.moonAngle * Math.PI / 180
        readonly property real ox: Math.cos(a) * host.r * 2.7
        readonly property real oy: Math.sin(a) * host.r * 0.75

        // mesma inclinação da órbita (-12°)
        x: host.r + ox * Math.cos(-12 * Math.PI / 180) - oy * Math.sin(-12 * Math.PI / 180) - width / 2
        y: host.r + ox * Math.sin(-12 * Math.PI / 180) + oy * Math.cos(-12 * Math.PI / 180) - height / 2
        width: host.r * 0.26
        height: width
        radius: width / 2
        opacity: host.moonA
        // luz de cima, sombra embaixo
        gradient: Gradient {
            GradientStop {
                position: 0.2
                color: Qt.tint(root.cText, Qt.alpha(host.bodyC, 0.25))
            }
            GradientStop {
                position: 1
                color: Qt.tint(Qt.darker(root.cText, 1.8), Qt.alpha(host.bodyC, 0.25))
            }
        }
    }

    // elipse (ou arco dela) centrada no planeta
    component PlanetEllipse: Shape {
        id: el

        property real rx
        property real ry
        property real from
        property real sweep
        property color stroke
        property real lineW

        x: (parent?.width ?? 0) / 2 - rx
        y: (parent?.height ?? 0) / 2 - ry
        width: rx * 2
        height: ry * 2
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: el.stroke
            strokeWidth: el.lineW
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: el.rx
                centerY: el.ry
                radiusX: el.rx
                radiusY: el.ry
                startAngle: el.from
                sweepAngle: Math.max(0.1, el.sweep)
            }
        }
    }
}
