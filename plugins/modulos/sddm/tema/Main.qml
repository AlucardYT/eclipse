pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Shapes
import M3Shapes

// Login do SDDM no visual do lock do primeiro boot do Caelestia
// (modules/lock/BootLockSurface.qml): 2D e calmo, céu estrelado, planeta com anel e
// lua; na intro o planeta nasce no centro e depois vai pro canto. Relógio, foto com
// balão de pensamento, sessão, mini fetch e botões de energia.
// Sem Quickshell aqui: as cores e os dados do fetch vêm do theme.conf.user, escrito
// pelo hook ~/.config/caelestia/hooks.d/sddm a cada troca de wallpaper.
Rectangle {
    id: root

    readonly property real sc: Math.max(0.6, Math.min(1.4, height / 1080))
    readonly property bool wide: width > 1300 * sc

    // ── Fontes (mesmos tamanhos dos tokens do Caelestia) ────────────
    readonly property string fSans: "Rubik"
    readonly property string fMono: "CaskaydiaCove Nerd Font Mono"
    readonly property string fIcon: "Material Symbols Rounded"
    readonly property real szHeadline: 32
    readonly property real szTitleL: 22
    readonly property real szTitleM: 16
    readonly property real szBody: 14
    readonly property real szSmall: 12

    // ── Paleta escura fixa (cores "Fixed" do tema) ──────────────────
    function cfg(key, fallback) {
        const v = config[key];
        return v !== undefined && v !== null && String(v).length > 0 ? String(v) : fallback;
    }

    readonly property color cAccent: cfg("accent", "#bdddb3")
    readonly property color cAccent2: cfg("accent2", "#c8dac0")
    readonly property color cAccent3: cfg("accent3", "#e6e6a3")
    readonly property color cOnAccent: cfg("onAccent", "#2b4626")
    readonly property color cBg: Qt.tint("#0c0d11", Qt.alpha(cAccent, 0.05))
    readonly property color cCard: Qt.alpha("#ffffff", 0.045)
    readonly property color cCardHi: Qt.alpha("#ffffff", 0.08)
    readonly property color cBorder: Qt.alpha("#ffffff", 0.07)
    readonly property color cText: "#e7e8ed"
    readonly property color cDim: Qt.alpha(cText, 0.6)
    readonly property color cFaint: Qt.alpha(cText, 0.35)
    readonly property color cError: "#f2b8b5"

    // ── Usuário e sessão escolhidos ─────────────────────────────────
    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string userLogin: ""
    property string userReal: ""
    property string userIcon: ""
    property string sessionName: ""
    readonly property string userName: {
        const u = userReal || userLogin;
        return u.length > 0 ? u[0].toUpperCase() + u.slice(1) : "";
    }

    property date now: new Date()
    readonly property string greeting: {
        const h = now.getHours();
        if (h >= 5 && h < 12)
            return "Bom dia";
        if (h >= 12 && h < 18)
            return "Boa tarde";
        return "Boa noite";
    }

    property bool busy: false
    property string message: ""

    width: 1920
    height: 1080
    color: cBg

    Timer {
        running: true
        repeat: true
        interval: 1000
        onTriggered: root.now = new Date()
    }

    Connections {
        function onLoginFailed(): void {
            root.busy = false;
            root.message = "Senha incorreta";
            password.text = "";
            shakeAnim.restart();
            password.forceActiveFocus();
        }

        function onLoginSucceeded(): void {
            root.message = "";
            introAnim.stop();
            unlockAnim.start();
        }

        function onInformationMessage(message: string): void {
            root.message = message;
        }

        target: sddm
    }

    function login(): void {
        if (busy || password.text.length === 0)
            return;
        busy = true;
        message = "";
        sddm.login(userLogin, password.text, sessionIndex);
    }

    Component.onCompleted: {
        introAnim.start();
        password.forceActiveFocus();
    }

    // Repeaters invisíveis só pra ler nome/foto do usuário e nome da sessão
    Repeater {
        model: userModel

        Item {
            id: uItem

            required property int index
            required property string name
            required property string realName
            required property string icon

            visible: false
            Component.onCompleted: sync()
            onIndexChanged: sync()

            function sync(): void {
                if (index === root.userIndex) {
                    root.userLogin = name;
                    root.userReal = realName;
                    root.userIcon = icon;
                }
            }

            Connections {
                function onUserIndexChanged(): void {
                    uItem.sync();
                }

                target: root
            }
        }
    }

    Repeater {
        model: sessionModel

        Item {
            id: sessItem

            required property int index
            required property string name

            visible: false
            Component.onCompleted: if (index === root.sessionIndex) root.sessionName = name

            Connections {
                function onSessionIndexChanged(): void {
                    if (sessItem.index === root.sessionIndex)
                        root.sessionName = sessItem.name;
                }

                target: root
            }
        }
    }

    // ── Estado da cena ──────────────────────────────────────────────
    // phase: 0 = planeta no centro (intro), 1 = planeta no canto (tela de login)
    property real starsIn: 0
    property real planetIn: 0
    property real ringIn: 0
    property real moonIn: 0
    property real words: 0
    property real phase: 0

    // ── Animações ───────────────────────────────────────────────────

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
        // o planeta vai pro canto e a tela de login entra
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

    ParallelAnimation {
        id: unlockAnim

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

    // ── Cena: céu estrelado 2D com planeta, anel e lua ──────────────

    Item {
        id: backdrop

        anchors.fill: parent

        // nebulosa: duas manchas de cor bem fracas (camada em float: sem ela o
        // degradê fraco vira anéis coloridos no X11 do greeter)
        Item {
            anchors.fill: parent
            opacity: root.starsIn * 0.16
            layer.enabled: true
            layer.format: ShaderEffectSource.RGBA16F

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

    Column {
        id: greetingCol

        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height * 0.38 + root.height * 0.13 * 1.05 + 70 * root.sc + (1 - root.words) * 18 * root.sc
        spacing: 7 * root.sc
        opacity: root.words
        visible: opacity > 0

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.userName ? `${root.greeting}, ${root.userName}` : root.greeting
            size: root.szHeadline * 1.5
            font.weight: Font.DemiBold
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Bem-vindo de volta"
            color: root.cDim
            size: root.szTitleM
        }
    }

    // ── Tela de login ───────────────────────────────────────────────

    Item {
        id: ui

        property real slide: 40 * root.sc

        anchors.fill: parent
        opacity: 0
        transform: Translate {
            y: ui.slide
        }

        // Data + relógio
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.09
            spacing: -10 * root.sc

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: {
                    const t = root.now.toLocaleDateString(Qt.locale("pt_BR"), "dddd, d 'de' MMMM");
                    return t.length > 0 ? t[0].toUpperCase() + t.slice(1) : t;
                }
                color: root.cDim
                size: root.szTitleL * 1.1
                font.weight: Font.Medium
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 7 * root.sc

                Label {
                    text: Qt.formatTime(root.now, "hh")
                    color: root.cAccent
                    size: root.szHeadline * 5.8
                    font.weight: Font.Bold
                }

                Label {
                    text: ":"
                    color: root.cAccent2
                    size: root.szHeadline * 5.8
                    font.weight: Font.Bold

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

                Label {
                    text: Qt.formatTime(root.now, "mm")
                    color: root.cAccent
                    size: root.szHeadline * 5.8
                    font.weight: Font.Bold
                }
            }
        }

        // Sessão + usuário (esquerda; no lock aqui fica o clima)
        Card {
            id: sessionCard

            visible: root.wide
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.07
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: parent.height * 0.08
            implicitWidth: 340 * root.sc
            implicitHeight: sessionCol.implicitHeight + pad * 2

            ColumnLayout {
                id: sessionCol

                anchors.fill: parent
                anchors.margins: sessionCard.pad
                spacing: 12 * root.sc

                CardTitle {
                    icon: "desktop_windows"
                    text: "Sessão"
                }

                Repeater {
                    model: sessionModel

                    Choice {
                        required property int index
                        required property string name

                        Layout.fillWidth: true
                        icon: name.toLowerCase().includes("uwsm") ? "deployed_code" : "grid_view"
                        text: name
                        selected: index === root.sessionIndex
                        onClicked: root.sessionIndex = index
                    }
                }

                CardTitle {
                    Layout.topMargin: 6 * root.sc
                    visible: userModel.count > 1
                    icon: "group"
                    text: "Usuário"
                }

                Repeater {
                    model: userModel.count > 1 ? userModel : 0

                    Choice {
                        required property int index
                        required property string name
                        required property string realName

                        Layout.fillWidth: true
                        icon: "person"
                        text: realName || name
                        selected: index === root.userIndex
                        onClicked: {
                            root.userIndex = index;
                            password.forceActiveFocus();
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
            anchors.verticalCenter: sessionCard.verticalCenter
            implicitWidth: 360 * root.sc
            implicitHeight: fetchCol.implicitHeight + pad * 2

            ColumnLayout {
                id: fetchCol

                anchors.fill: parent
                anchors.margins: fetchCard.pad
                spacing: 12 * root.sc

                RowLayout {
                    spacing: 12 * root.sc

                    Icon {
                        text: "rocket_launch"
                        color: root.cAccent
                        size: 24
                    }

                    Label {
                        Layout.fillWidth: true
                        text: `${root.userLogin || "user"}@${sddm.hostName || root.cfg("host", "linux")}`
                        elide: Text.ElideRight
                        font.family: root.fMono
                        size: root.szBody
                        font.weight: Font.DemiBold
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: root.cBorder
                }

                Repeater {
                    model: [
                        ["SO", root.cfg("os", "")],
                        ["Kernel", root.cfg("kernel", "")],
                        ["WM", root.cfg("wm", "")],
                        ["Shell", root.cfg("shell", "")],
                        ["CPU", root.cfg("cpu", "")],
                        ["GPU", root.cfg("gpu", "")],
                        ["RAM", root.cfg("ram", "")],
                        ["Pacotes", root.cfg("pkgs", "")]
                    ].filter(r => !!r[1])

                    RowLayout {
                        id: fetchRow

                        required property var modelData

                        Layout.fillWidth: true
                        spacing: 12 * root.sc

                        Label {
                            Layout.preferredWidth: 78 * root.sc
                            text: fetchRow.modelData[0]
                            color: root.cAccent
                            font.family: root.fMono
                            size: root.szSmall
                            font.weight: Font.DemiBold
                        }

                        Label {
                            Layout.fillWidth: true
                            text: fetchRow.modelData[1]
                            color: root.cDim
                            elide: Text.ElideRight
                            font.family: root.fMono
                            size: root.szSmall
                        }
                    }
                }

                Row {
                    Layout.topMargin: 7 * root.sc
                    spacing: 8 * root.sc

                    Repeater {
                        model: [root.cAccent, root.cAccent2, root.cAccent3, root.cfg("accentFixed", "#cbecc0"), root.cfg("accent2Fixed", "#d6e8ce"), root.cfg("accent3Fixed", "#f5f5b0")]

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
            spacing: 12 * root.sc

            Item {
                id: pfpBox

                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 112 * root.sc
                implicitHeight: implicitWidth

                MaterialShape {
                    id: pfpShape

                    anchors.centerIn: parent
                    implicitSize: parent.width
                    shape: parseInt(root.cfg("pfpShape", "17"))
                    // opaco: a máscara corta onde alpha < 0.5
                    color: Qt.tint(root.cBg, root.cCardHi)
                    layer.enabled: true
                }

                Icon {
                    anchors.centerIn: parent
                    text: "person"
                    color: root.cDim
                    size: 40
                    visible: pfp.status !== Image.Ready
                }

                // .face é um GIF animado (o 1º quadro é vazio): AnimatedImage
                AnimatedImage {
                    id: pfp

                    anchors.fill: pfpShape
                    source: root.userIcon ? (root.userIcon.startsWith("/") ? `file://${root.userIcon}` : root.userIcon) : ""
                    fillMode: Image.PreserveAspectCrop
                    playing: true
                    cache: false

                    layer.enabled: true
                    layer.effect: MultiEffect {
                        maskEnabled: true
                        maskSpreadAtMin: 1
                        maskThresholdMin: 0.5
                        maskSource: pfpShape
                    }
                }

                // Balão de pensamento (frase do hyprctl splash, igual ao dashboard)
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

                    readonly property string quote: root.cfg("splash", "")

                    visible: quote.length > 0
                    x: dot2.x - 6 * root.sc
                    y: dot2.y + dot2.height / 2 - height
                    width: Math.min(300 * root.sc, quoteText.implicitWidth + 30 * root.sc)
                    height: quoteText.implicitHeight + 16 * root.sc
                    radius: Math.min(height / 2, 18 * root.sc)
                    color: Qt.alpha(root.cAccent2, 0.2)
                    border.width: 1
                    border.color: root.cBorder

                    Label {
                        id: quoteText

                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, 270 * root.sc)
                        text: bubble.quote
                        wrapMode: Text.WordWrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                        size: root.szSmall
                        font.italic: true
                    }
                }
            }

            Label {
                Layout.alignment: Qt.AlignHCenter
                text: root.userName
                size: root.szTitleL * 1.05
                font.weight: Font.DemiBold
            }

            // Campo de senha
            Rectangle {
                id: field

                property real shake: 0

                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 7 * root.sc
                implicitWidth: 340 * root.sc
                implicitHeight: 50 * root.sc
                radius: height / 2
                color: root.cCard
                border.width: 1
                border.color: password.activeFocus ? Qt.alpha(root.cAccent, 0.45) : root.cBorder
                transform: Translate {
                    x: field.shake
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

                // entrada de verdade, invisível: os pontinhos abaixo mostram o tamanho
                TextInput {
                    id: password

                    anchors.fill: parent
                    opacity: 0
                    echoMode: TextInput.Password
                    focus: true
                    enabled: !root.busy
                    onTextChanged: if (text.length > 0) root.message = ""
                    onAccepted: root.login()
                    onActiveFocusChanged: if (!activeFocus && !root.busy) forceActiveFocus()
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.IBeamCursor
                    onClicked: password.forceActiveFocus()
                }

                Icon {
                    anchors.left: parent.left
                    anchors.leftMargin: 18 * root.sc
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.busy ? "hourglass_top" : "lock"
                    color: root.cDim
                    size: 20
                }

                Label {
                    anchors.centerIn: parent
                    text: root.busy ? "Verificando..." : "Digite sua senha"
                    color: root.cFaint
                    opacity: password.text.length > 0 ? 0 : 1
                    size: root.szBody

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
                        model: Math.min(password.text.length, 20)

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
                    color: password.text.length > 0 ? root.cAccent : "transparent"
                    scale: goMouse.pressed ? 0.9 : 1

                    Behavior on color {
                        ColorAnimation {
                            duration: 200
                        }
                    }

                    Icon {
                        anchors.centerIn: parent
                        text: "arrow_forward"
                        color: password.text.length > 0 ? root.cOnAccent : root.cFaint
                        size: 20
                    }

                    MouseArea {
                        id: goMouse

                        anchors.fill: parent
                        cursorShape: password.text.length > 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: root.login()
                    }
                }
            }

            // Mensagens (senha errada, caps lock...)
            Label {
                readonly property bool caps: keyboard.capsLock

                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 520 * root.sc
                Layout.preferredHeight: implicitHeight
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: root.message || (caps ? "Caps Lock ligado" : "")
                color: root.message ? root.cError : root.cDim
                opacity: text ? 1 : 0
                size: root.szSmall

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                    }
                }
            }
        }

        // Energia (canto inferior direito): clique duas vezes pra confirmar
        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 36 * root.sc
            spacing: 10 * root.sc

            PowerButton {
                visible: sddm.canSuspend
                icon: "bedtime"
                label: "Suspender"
                onConfirmed: sddm.suspend()
            }
            PowerButton {
                visible: sddm.canReboot
                icon: "restart_alt"
                label: "Reiniciar"
                onConfirmed: sddm.reboot()
            }
            PowerButton {
                visible: sddm.canPowerOff
                icon: "power_settings_new"
                label: "Desligar"
                onConfirmed: sddm.powerOff()
            }
        }
    }

    // ── Componentes ─────────────────────────────────────────────────

    component Label: Text {
        property real size: root.szBody

        color: root.cText
        font.family: root.fSans
        font.pixelSize: size * root.sc
        renderType: Text.NativeRendering
    }

    component Icon: Text {
        property real size: 20

        font.family: root.fIcon
        font.pixelSize: size * root.sc
    }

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

        spacing: 7 * root.sc

        Icon {
            text: cardTitle.icon
            color: root.cAccent2
            size: 18
        }

        Label {
            Layout.fillWidth: true
            text: cardTitle.text
            color: root.cDim
            elide: Text.ElideRight
            font.weight: Font.Medium
        }
    }

    // linha clicável da sessão/usuário: pílula cheia quando escolhida
    component Choice: Rectangle {
        id: choice

        property string icon
        property string text
        property bool selected

        signal clicked

        implicitHeight: 44 * root.sc
        radius: height / 2
        color: selected ? Qt.alpha(root.cAccent, 0.18) : cMouse.containsMouse ? root.cCardHi : "transparent"
        border.width: 1
        border.color: selected ? Qt.alpha(root.cAccent, 0.35) : root.cBorder

        Behavior on color {
            ColorAnimation {
                duration: 180
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16 * root.sc
            anchors.rightMargin: 16 * root.sc
            spacing: 10 * root.sc

            Icon {
                text: choice.icon
                color: choice.selected ? root.cAccent : root.cDim
                size: 20
            }

            Label {
                Layout.fillWidth: true
                text: choice.text
                color: choice.selected ? root.cText : root.cDim
                elide: Text.ElideRight
                font.weight: choice.selected ? Font.Medium : Font.Normal
            }

            Icon {
                visible: choice.selected
                text: "check"
                color: root.cAccent
                size: 18
            }
        }

        MouseArea {
            id: cMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: choice.clicked()
        }
    }

    // Item por fora (sem clip) segura a dica; o fundo com clip anima a largura.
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

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: pbtn.icon
                    color: pbtn.armed ? root.cOnAccent : root.cDim
                    size: 21
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: pbtn.armed
                    text: `${pbtn.label}?`
                    color: root.cOnAccent
                    font.weight: Font.Medium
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
        Label {
            x: bg.x + bg.width / 2 - width / 2
            y: bg.y - height - 8 * root.sc
            text: pbtn.label
            color: root.cDim
            opacity: pMouse.containsMouse && !pbtn.armed ? 1 : 0
            size: root.szSmall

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
