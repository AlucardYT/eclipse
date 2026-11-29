pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Eclipse
import Eclipse.Config
import QtQuick.Effects
import M3Shapes
import qs.components
import qs.components.images
import qs.services
import qs.utils

Item {
    id: root

    property string source: Wallpapers.current
    property Item current: null
    property bool completed
    property string settledSource: ""
    property var screen: null
    property bool weActive: false
    property string weDir: ""

    readonly property int transitionMs: 250
    readonly property bool useMask: false
    readonly property bool transitioning: !!current && current.revealing

    property var _weCache: ({})
    property var _coverRequested: ({})

    function weProject(path: string): var {
        if (!path)
            return null;
        const dir = path.substring(0, path.lastIndexOf('/'));
        if (dir in _weCache)
            return weSceneVideo(_weCache[dir]);
        let info = null;
        const projJson = dir + "/project.json";
        if (CUtils.fileExists(projJson)) {
            info = { dir: dir, video: "", cena: false };
            try {
                const json = JSON.parse(CUtils.readFile(projJson));
                const file = json.file ? dir + "/" + json.file : "";
                if (String(json.type || "").toLowerCase() === "video" && file && CUtils.fileExists(file))
                    info.video = file;
                info.cena = String(json.type || "").toLowerCase() === "scene";
            } catch (e) {
                console.warn("Wallpaper: project.json inválido:", projJson, e);
            }
        }
        _weCache[dir] = info;
        return weSceneVideo(info);
    }

    readonly property string weVideoCache: Paths.cache + "/wevideo"

    function weSceneVideo(info): var {
        if (!info || !info.cena)
            return info;
        const motor = Wallpapers.wallOpts(info.dir).motor;
        const base = weVideoCache + "/" + info.dir.substring(info.dir.lastIndexOf('/') + 1);
        const arq = CUtils.fileExists(base + ".mp4") ? base + ".mp4" : CUtils.fileExists(base + ".mkv") ? base + ".mkv" : "";
        info.video = (motor !== "nativo" && motor !== "we" && arq) ? arq : "";
        return info;
    }

    function weVideoFor(path: string): string {
        const info = weProject(path);
        return info ? info.video : "";
    }

    function weCoverFor(path: string): string {
        const info = weProject(path);
        if (!info)
            return "";
        const cover = Paths.cache + "/wecovers/" + info.dir.substring(info.dir.lastIndexOf('/') + 1) + ".jpg";
        if (CUtils.fileExists(cover))
            return cover;
        if (!_coverRequested[info.dir]) {
            _coverRequested[info.dir] = true;
            Quickshell.execDetached(["eclipse-we-capas", info.dir]);
        }
        return "";
    }

    readonly property string nativeCache: Paths.cache + "/wenativo"
    property var _nativeFailed: ({})
    property int nativeGeneration: 0
    readonly property int nativeVersion: 4

    function nativeWants(info): bool {
        return !!info && info.cena && Wallpapers.weNative && Wallpapers.wallOpts(info.dir).motor !== "we" && !_nativeFailed[info.dir];
    }

    function nativeDir(path: string): string {
        nativeGeneration;
        const info = weProject(path);
        if (!nativeWants(info))
            return "";
        const pasta = nativeCache + "/" + info.dir.substring(info.dir.lastIndexOf('/') + 1);
        if (!CUtils.fileExists(pasta + "/cena.qml"))
            return "";
        try {
            if ((JSON.parse(CUtils.readFile(pasta + "/info.json")).versao || 0) < root.nativeVersion)
                return "";
        } catch (e) {
            return "";
        }
        return pasta;
    }

    function checkWE(path: string): void {
        const info = weProject(path);
        if (info && !info.video) {
            weDir = info.dir;
            if (nativeWants(info)) {
                weActive = false;
                if (nativeDir(path) === "" && !converter.running) {
                    converter.dir = info.dir;
                    converter.running = true;
                }
            } else {
                weActive = true;
            }
        } else {
            weActive = false;
        }
    }

    Process {
        id: converter
        property string dir: ""
        command: ["eclipse-we-nativo", dir]
        stdout: StdioCollector {}
        stderr: StdioCollector {}
        onExited: code => {
            const pasta = root.nativeCache + "/" + dir.substring(dir.lastIndexOf('/') + 1);
            if (code !== 0 || !CUtils.fileExists(pasta + "/cena.qml")) {
                console.warn("Wallpaper: conversão nativa falhou, usando linux-wallpaperengine:", dir, stderr.text);
                const f = root._nativeFailed;
                f[dir] = true;
                root._nativeFailed = f;
            }
            root.nativeGeneration++;
            if (root.weDir === dir) {
                root.checkWE(root.source);
                root.settledSource = "";
                root.applySourceChange();
            }
        }
    }

    Connections {
        target: Wallpapers
        function onNativeChanged(dir: string): void {
            const d = dir.replace(/\/+$/, "");
            if (root.weDir !== d && !root.weDir.endsWith("/" + d))
                return;
            root.nativeGeneration++;
            root.settledSource = "";
            root.applySourceChange();
        }
    }

    function nativeError(dir: string): void {
        const f = _nativeFailed;
        f[dir] = true;
        _nativeFailed = f;
        nativeGeneration++;
        if (weDir === dir)
            checkWE(source);
    }

    readonly property string currentSchemeName: (Colours.showPreview ? Colours["previewScheme"] : Colours.scheme) || ""
    readonly property string currentVariantName: (Colours.showPreview ? Colours["previewVariant"] : Colours.variant) || ""
    readonly property string currentFlavourName: (Colours.showPreview ? Colours["previewFlavour"] : Colours.flavour) || ""
    readonly property bool isDynamicScheme: root.currentSchemeName.startsWith("dynamic")
    readonly property bool isDynamicMonochrome: root.isDynamicScheme && root.currentVariantName === "monochrome"
    readonly property bool shouldRecolor: !!(Config.background && Config.background["wallpaperRecolor"]) && (!root.isDynamicScheme || root.isDynamicMonochrome)

    readonly property var shapes: [MaterialShape.Circle, MaterialShape.Square, MaterialShape.Diamond, MaterialShape.ClamShell, MaterialShape.Pentagon, MaterialShape.Gem, MaterialShape.Clover4Leaf, MaterialShape.SoftBurst, MaterialShape.Cookie6Sided]

    function toFileUrl(path) {
        if (!path)
            return "";
        const clean = String(path).trim();
        if (clean.indexOf("file://") === 0)
            return clean;
        if (clean[0] === "/")
            return "file://" + clean;
        return Qt.resolvedUrl(clean);
    }

    Timer {
        id: coalesceTimer
        interval: 80
        repeat: false
        onTriggered: root.applySourceChange()
    }

    onSourceChanged: {
        checkWE(source);
        coalesceTimer.restart();
    }

    function applySourceChange() {
        if (source === settledSource && root.current && root.current.state === "active") {
            return;
        }

        settledSource = source;

        if (!settledSource) {
            one.state = "inactive";
            two.state = "inactive";
            current = null;
            return;
        }

        let nextLayer = null;
        let prevLayer = null;

        if (one.state === "active") {
            prevLayer = one;
            nextLayer = two;
        } else if (two.state === "active") {
            prevLayer = two;
            nextLayer = one;
        } else {
            prevLayer = null;
            nextLayer = one;
        }

        if (nextLayer.state === "background") {
            nextLayer.state = "inactive";
        }

        if (prevLayer) {
            prevLayer.state = "background";
        }

        nextLayer.videoPath = weVideoFor(settledSource);
        nextLayer.scenePath = nativeDir(settledSource);
        nextLayer.coverPath = weCoverFor(settledSource);
        nextLayer.path = settledSource;
        nextLayer.state = "active";
        root.current = nextLayer;
    }

    Component.onCompleted: {
        if (source) {
            checkWE(source);
            settledSource = source;
            one.videoPath = weVideoFor(settledSource);
            one.scenePath = nativeDir(settledSource);
            one.coverPath = weCoverFor(settledSource);
            one.path = settledSource;
            one.state = "active";
            root.current = one;
            completed = true;
        } else {
            completed = true;
        }
    }

    Loader {
        asynchronous: true
        anchors.fill: parent
        active: root.completed && !root.source
        sourceComponent: StyledRect {
            color: (Colours.palette && Colours.palette.m3surfaceContainer) || "transparent"
        }
    }

    Img {
        id: one
    }
    Img {
        id: two
    }

    component Img: Item {
        id: img

        property string path: ""
        property string videoPath: ""
        property string coverPath: ""
        property string scenePath: ""
        state: "inactive"

        readonly property bool isWeVideo: videoPath !== ""
        readonly property bool isGif: !isWeVideo && !coverPath && img.verifiedPath.toLowerCase().endsWith(".gif")
        readonly property bool isVideo: isWeVideo || Wallpapers.isVideo(path)
        readonly property string playbackPath: videoPath || verifiedPath
        readonly property string optsKey: isVideo ? (root.weProject(path)?.dir ?? path) : ""
        readonly property string playSource: Wallpapers.optimizedVideo(optsKey) || playbackPath
        readonly property real playbackRate: Math.max(0.1, Number(Wallpapers.wallOpts(optsKey).speed) || 1)
        readonly property bool maskRunning: maskAnim.running
        property real reveal: 1
        readonly property bool revealing: maskAnim.running || revealAnim.running || (state === "active" && (reveal < 1 || maskPending))
        property bool maskPending: false
        readonly property bool useMask: animsEnabled && root.useMask

        NumberAnimation {
            id: revealAnim
            target: img
            property: "reveal"
            to: 1
            duration: root.transitionMs
            easing.type: Easing.OutCubic
        }

        function startReveal(): void {
            if (state !== "active" || !hasReadyContent)
                return;
            if (maskPending) {
                maskPending = false;
                maskAnim.restart();
            }
            if (reveal < 1 && !revealAnim.running)
                revealAnim.restart();
        }
        onHasReadyContentChanged: startReveal()
        readonly property bool shouldPause: {
            if (WallpaperPauser.manualPause || WallpaperPauser.cfgVideoPaused)
                return true;
            if (!isWeVideo && WallpaperPauser.paused)
                return true;
            const t = Hypr.activeToplevel;
            return !!(t && t.lastIpcObject && t.lastIpcObject.fullscreen && t.monitor && root.screen && t.monitor.name === root.screen.name);
        }
        readonly property bool animsEnabled: !!Wallpapers.enableAnimation
        readonly property string verifiedPath: path || ""
        readonly property int fadeMs: 400

        property bool renderActive: false

        readonly property bool videoHasFrame: !!(videoChannelLoader.item && videoChannelLoader.item["hasFrame"])
        property bool videoStarted: false
        onVideoHasFrameChanged: if (videoHasFrame) videoStarted = true
        onPlaybackPathChanged: videoStarted = false
        onRenderActiveChanged: if (!renderActive) videoStarted = false

        property bool videoWaitExpired: false
        Timer {
            id: videoWaitTimer
            interval: 2500
            running: img.isVideo && img.state === "active" && !img.videoStarted && !img.videoWaitExpired
            onTriggered: img.videoWaitExpired = true
        }
        onPathChanged: videoWaitExpired = false

        anchors.fill: parent
        opacity: 0

        Timer {
            id: cleanupTimer
            interval: root.transitionMs + 100
            repeat: false
            onTriggered: {
                if (root.current && root.current !== img && root.current.revealing)
                    restart();
                else
                    img.state = "inactive";
            }
        }

        states: [
            State {
                name: "active"
                PropertyChanges {
                    img.opacity: 1
                    img.z: 1
                    img.renderActive: true
                }
            },
            State {
                name: "background"
                PropertyChanges {
                    img.opacity: 1
                    img.z: 0
                    img.renderActive: true
                }
            },
            State {
                name: "inactive"
                PropertyChanges {
                    img.opacity: 0
                    img.z: 0
                    img.renderActive: false
                }
            }
        ]

        transitions: [
            Transition {
                from: "inactive"
                to: "active"
                enabled: false
                NumberAnimation {
                    property: "opacity"
                    duration: img.fadeMs
                    easing.type: Easing.InOutQuad
                }
            }
        ]

        onStateChanged: {
            if (state === "active") {
                cleanupTimer.stop();
                revealAnim.stop();
                videoWaitExpired = false;
                reveal = (animsEnabled && root.completed && !useMask) ? 0 : 1;
                if (useMask && root.completed) {
                    maskRadius = 0;
                    maskPending = true;
                } else {
                    maskPending = false;
                    maskRadius = maxRadius;
                }
                startReveal();
            } else if (state === "background") {
                maskPending = false;
                cleanupTimer.restart();
                revealAnim.stop();
                reveal = 1;
                if (useMask) {
                    maskRadius = maxRadius;
                    currentShape = root.shapes[Math.floor(Math.random() * root.shapes.length)];
                }
            } else {
                cleanupTimer.stop();
            }
        }

        Loader {
            id: maskLoader
            anchors.fill: parent
            active: img.useMask

            sourceComponent: Item {
                id: maskContainer
                anchors.fill: parent

                readonly property Item maskSource: maskSourceItem

                Item {
                    id: maskWrapper
                    anchors.fill: parent
                    visible: img.needsMask
                    MaterialShape {
                        anchors.centerIn: parent
                        width: img.maxRadius * 2
                        height: img.maxRadius * 2
                        shape: img.currentShape
                        color: "white"
                        scale: img.maxRadius > 0 ? (img.maskRadius / img.maxRadius) : 0
                    }
                }

                ShaderEffectSource {
                    id: maskSourceItem
                    sourceItem: maskWrapper
                    anchors.fill: parent
                    hideSource: true
                    live: img.needsMask
                    visible: false
                }
            }
        }

        readonly property real maxRadius: Math.sqrt(width * width + height * height)
        property real maskRadius: 0
        property int currentShape: MaterialShape.Circle

        onMaxRadiusChanged: {
            if (!root.completed || (!maskAnim.running && (state === "active" || state === "background"))) {
                maskRadius = maxRadius;
            }
        }
        
        readonly property bool hasReadyContent: isVideo
            ? (videoStarted || (videoWaitExpired && thumbImg.status === Image.Ready))
            : (thumbImg.status === Image.Ready || gifImg.status === Image.Ready || (sceneLoader.item !== null && sceneLoader.item.ready))
        readonly property bool needsMask: useMask && img.z === 1 && hasReadyContent && img.maskRadius < (img.maxRadius - 1.5) && !!maskLoader.item

        Component.onCompleted: maskRadius = maxRadius

        Item {
            id: contentItem
            anchors.fill: parent
            opacity: img.maskPending ? 0 : img.reveal

            layer.enabled: img.needsMask || (root.shouldRecolor && img.renderActive)
            layer.effect: MultiEffect {
                maskEnabled: img.needsMask

                maskSource: maskLoader.item ? maskLoader.item.maskSource : null


                saturation: (root.shouldRecolor && root.isDynamicMonochrome) ? -1 : 0
                colorization: (root.shouldRecolor && !root.isDynamicMonochrome) ? (Config.background ? Config.background["wallpaperRecolorStrength"] : 0) : 0
                colorizationColor: (Colours.palette && Colours.palette.m3primary) || "transparent"

                contrast: (root.shouldRecolor && root.currentFlavourName === "hard") ? 0.45 : 0.0

                Behavior on saturation {
                    enabled: img.animsEnabled && img.state === "active"
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
                Behavior on colorization {
                    enabled: img.animsEnabled && img.state === "active"
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
                Behavior on contrast {
                    enabled: img.animsEnabled && img.state === "active"
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
                Behavior on colorizationColor {
                    enabled: img.animsEnabled && img.state === "active"
                    CAnim {}
                }
            }

            CachingAnimatedImage {
                id: gifImg
                anchors.fill: parent
                path: img.isGif ? img.verifiedPath : ""
                playing: !WallpaperPauser.paused
                visible: img.isGif && !img.isVideo
                asynchronous: true

                onStatusChanged: {
                    if (status === Image.Ready && img.isGif && img.verifiedPath === root.settledSource)
                        root.current = img;
                }
            }

            CachingImage {
                id: thumbImg
                anchors.fill: parent
                path: img.verifiedPath
                source: {
                    if (!img.verifiedPath)
                        return "";
                    if (img.coverPath)
                        return img.coverPath;
                    if (img.isWeVideo)
                        return img.verifiedPath;
                    if (img.isVideo) {
                        const thumb = Wallpapers.getWallpaperThumb(img.verifiedPath, Wallpapers.cacheBuster);
                        return typeof thumb === "string" ? thumb : "";
                    }
                    return img.verifiedPath;
                }

                visible: (!img.isVideo && !img.isGif) || (img.isVideo && videoChannelLoader.opacity < 1)
                asynchronous: true

                onStatusChanged: {
                    if (status === Image.Ready && !img.isGif && img.verifiedPath === root.settledSource && (!img.isVideo || img.isWeVideo))
                        root.current = img;
                }
            }

            Loader {
                id: sceneLoader
                anchors.fill: parent
                active: img.scenePath !== "" && img.renderActive
                opacity: item && item.ready ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: 450
                        easing.type: Easing.OutCubic
                    }
                }
                sourceComponent: NativeScene {
                    pasta: img.scenePath
                    versao: root.nativeGeneration
                    pausado: img.shouldPause || img.state !== "active"
                    onFalhouChanged: if (falhou) root.nativeError(root.weProject(img.path)?.dir ?? "")
                }
            }

            Loader {
                id: videoChannelLoader
                anchors.fill: parent
                asynchronous: true

                active: img.isVideo && img.verifiedPath !== "" && img.renderActive
                source: "VideoWallpaper.qml"
                opacity: img.videoStarted ? 1 : 0

                Behavior on opacity {
                    enabled: img.state === "active" && !img.maskPending && img.reveal >= 1 && !img.maskRunning
                    NumberAnimation {
                        duration: 450
                        easing.type: Easing.OutCubic
                    }
                }

                Timer {
                    id: resumeTimer
                    interval: 150
                    repeat: false
                    onTriggered: {
                        if (videoChannelLoader.item && img.isVideo && !img.shouldPause && img.state === "active") {
                            videoChannelLoader.item["stop"]();
                            videoChannelLoader.item["play"]();
                        }
                    }
                }

                Connections {
                    target: img
                    enabled: img.isVideo && videoChannelLoader.active

                    function onShouldPauseChanged() {
                        if (videoChannelLoader.item && img.isVideo) {
                            if (img.shouldPause) {
                                resumeTimer.stop();
                                videoChannelLoader.item["pause"]();
                            } else {
                                if (img.state === "active") {
                                    resumeTimer.restart();
                                }
                            }
                        }
                    }
                }

                Binding {
                    when: videoChannelLoader.item !== null
                    target: videoChannelLoader.item
                    property: "audioMuted"
                    value: !img.isWeVideo || Wallpapers.weSilent || img.state !== "active"
                }
                Binding {
                    when: videoChannelLoader.item !== null
                    target: videoChannelLoader.item
                    property: "audioVolume"
                    value: Wallpapers.weGain
                }

                Binding {
                    when: videoChannelLoader.item !== null
                    target: videoChannelLoader.item
                    property: "playbackRate"
                    value: img.playbackRate
                }
                Connections {
                    target: img
                    enabled: videoChannelLoader.item !== null
                    function onPlaySourceChanged() {
                        if (img.playSource !== "")
                            videoChannelLoader.item.videoSource = root.toFileUrl(img.playSource);
                    }
                }

                onLoaded: {
                    if (item && img.playSource !== "") {
                        item.videoSource = root.toFileUrl(img.playSource);
                        item.autoStart = !img.shouldPause;
                    }
                }
            }
        }

        NumberAnimation {
            id: maskAnim
            target: img
            property: "maskRadius"
            from: 0
            to: img.maxRadius
            duration: root.transitionMs
            easing.type: Easing.InOutCubic
        }
    }
}
