pragma Singleton

import QtQuick
import QtCore
import Quickshell
import Quickshell.Io
import Eclipse
import Eclipse.Config
import Eclipse.Models
import qs.services
import qs.utils

Searcher {
    id: root

    readonly property string currentNamePath: `${Paths.state}/wallpaper/path.txt`
    readonly property list<string> smartArg: GlobalConfig.services.smartScheme ? [] : ["--no-smart"]
    readonly property string fallback: Quickshell.shellPath("assets/wallpaper.webp")

    property bool showPreview: false
    property bool enableAnimation: true
    readonly property string current: showPreview ? previewPath : actualCurrent
    property string previewPath
    property string actualCurrent
    property bool previewColourLock
    property bool pendingPreviewClear

    readonly property list<string> validVideoExtensions: ["mp4", "webm", "mkv"]
    property string wallpaperMode: "static"
    property string cacheBuster: ""
    property string rollbackPath: ""
    property string rollbackMode: ""
    property bool isTrackingRollback: false
    
    // Track and restore the last used wallpaper per mode using low-overhead execution
    property string lastStatic: ""
    property string lastAnimated: ""

    property var _hashCache: ({})

    Timer {
        id: colorReleaseTimer
        interval: 180 
        repeat: false
        onTriggered: {
            // Safety check: only clear the preview if no new lock has been engaged
            if (!previewColourLock && pendingPreviewClear) {
                Colours.showPreview = false;
                pendingPreviewClear = false;
            }
        }
    }

    function djb2_hash(s) {
        if (!s) return "0";
        if (_hashCache[s] !== undefined) return _hashCache[s];

        let h = 5381;
        for (let i = 0; i < s.length; i++) {
            h = ((h << 5) + h) + s.charCodeAt(i);
            h |= 0;
        }
        const res = (h >>> 0).toString(10);
        _hashCache[s] = res;
        return res;
    }

    function getWallpaperThumb(path, buster) {
        let clean = String(path || "").split(/[?#]/)[0];
        if (clean.indexOf("file://") === 0) clean = clean.substring(7);
        let b = buster !== undefined ? buster : cacheBuster;
        return Paths.cache + "/videothumbs/" + djb2_hash(clean) + ".jpg" + (b ? "?v=" + b : "");
    }

    function isVideo(path: string): bool {
        if (!path) return false;
        const clean = String(path).split(/[?#]/)[0].toLowerCase();
        const index = clean.lastIndexOf(".");
        const ext = index >= 0 ? clean.slice(index + 1) : "";
        return validVideoExtensions.includes(ext);
    }

    // Launcher: só duas abas. As pastas de cor do Main viram filtros (bolinhas) via colorFolders
    readonly property var categories: ["Main", "Wallpaper Engine"]

    readonly property var colorFolders: {
        let cats = [];
        for (let i = 0; i < root.list.length; i++) {
            const cat = root.colorFolderFor(root.list[i]);
            if (cat && !cats.includes(cat))
                cats.push(cat);
        }
        return cats.sort((a, b) => a.localeCompare(b, undefined, { sensitivity: "base" }));
    }

    // vídeos/imagens adicionados pelo app Wallpaper Engine (~/Projetos/wallpaper-engine-gui)
    readonly property string localDir: Quickshell.env("HOME") + "/.local/share/wallpaper-engine-gui/local"

    readonly property var grouped: {
        let grp = { "Main": [], "Wallpaper Engine": [] };
        for (let i = 0; i < root.list.length; i++) {
            const w = root.list[i];
            if (w.parentDir.includes("steamapps/workshop/content/431960"))
                grp["Wallpaper Engine"].push(w);
            else if (w.parentDir === root.localDir && root.isVideo(w.path))
                grp["Wallpaper Engine"].push(w);  // vídeo local vai pros Animados
            else
                grp["Main"].push(w);
        }
        return grp;
    }

    // Pasta de primeiro nível dentro de wallsdir ("" se estiver na raiz ou for da Workshop)
    function colorFolderFor(w: FileSystemEntry): string {
        const baseDir = Paths.wallsdir;
        const p = w.parentDir;
        if (p.includes("steamapps/workshop/content/431960") || !p.startsWith(baseDir + "/"))
            return "";
        let cat = p.slice(baseDir.length + 1);
        if (cat.includes("/"))
            cat = cat.slice(0, cat.indexOf("/"));
        return cat;
    }

    function getCategoryFor(w: FileSystemEntry): string {
        if (w.parentDir.includes("steamapps/workshop/content/431960")) {
            return "Wallpaper Engine";
        }
        if (w.parentDir === root.localDir)
            return "Locais";
        let category = w.parentDir.slice(Paths.wallsdir.length + 1);
        if (category.includes("/"))
            category = category.slice(0, category.indexOf("/"));
        return category;
    }

    function setWallpaperMode(mode) {
        wallpaperMode = mode;
    }

    function captureRollbackState() {
        if (!isTrackingRollback) {
            rollbackPath = actualCurrent;
            rollbackMode = wallpaperMode;
            isTrackingRollback = true;
        }
    }

    onWallpaperModeChanged: {
        captureRollbackState();
        
        const target = wallpaperMode === "animated" ? lastAnimated : lastStatic;

        if (target !== "") {
            actualCurrent = target;
            if (showPreview) {
                previewPath = target;
                if (String(Colours.scheme).startsWith("dynamic")) {
                    if (!getPreviewColoursProc.running) {
                        getPreviewColoursProc.startFor(target);
                    }
                }
            } else {
                Quickshell.execDetached(["eclipse", "wallpaper", "-f", target, ...smartArg]);
            }
        }
    }

    // Gravação direta (antes era `sh -c "echo '<caminho>'"`: um nome de arquivo com aspas,
    // como o "preview" de um project.json do Workshop, executava comandos)
    function writeState(name: string, value: string): void {
        CUtils.mkdirp(`${Paths.state}/wallpaper`);
        CUtils.writeFile(`${Paths.state}/wallpaper/${name}`, value + "\n");
    }

    onEnableAnimationChanged: writeState("enable_animation.txt", enableAnimation ? "1" : "0")

    function setRandom(): void {
        Quickshell.execDetached(["eclipse", "wallpaper", "-r", ...smartArg]);
    }

    function setWallpaper(path: string): void {
        let clean = String(path || "").split(/[?#]/)[0];
        if (clean.indexOf("file://") === 0) clean = clean.substring(7);
        if (!clean) return;

        let targetPath = clean;
        if (path.endsWith("project.json")) {
            let content = CUtils.readFile(path);
            try {
                let json = JSON.parse(content);
                if (json.preview) {
                    targetPath = path.substring(0, path.length - 12) + json.preview;
                }
            } catch (e) {
                console.warn("Failed to parse project.json:", e);
            }
        }

        actualCurrent = targetPath;
        isTrackingRollback = false;

        previewColourLock = true;
        pendingPreviewClear = false;

        if (isVideo(targetPath)) {
            lastAnimated = targetPath;
            wallpaperMode = "animated";
            writeState("last_animated.txt", targetPath);
        } else {
            lastStatic = targetPath;
            wallpaperMode = "static";
            writeState("last_static.txt", targetPath);
        }

        stopPreview();

        Quickshell.execDetached(["eclipse", "wallpaper", "-f", targetPath, ...smartArg]);
    }

    function preview(path: string): void {
        captureRollbackState();

        let clean = String(path || "").split(/[?#]/)[0];
        if (clean.indexOf("file://") === 0) clean = clean.substring(7);
        if (!clean) return;

        if (previewPath === clean && showPreview) return;

        previewPath = clean;
        showPreview = true;

        if (String(Colours.scheme).startsWith("dynamic")) {
            if (!getPreviewColoursProc.running) {
                getPreviewColoursProc.startFor(clean);
            }
        }
    }

    function stopPreview(): void {
        showPreview = false;
        
        if (getPreviewColoursProc.running) {
            getPreviewColoursProc.running = false;
        }

        if (isTrackingRollback) {
            wallpaperMode = rollbackMode;
            actualCurrent = rollbackPath;
            isTrackingRollback = false;
            
            Quickshell.execDetached(["eclipse", "wallpaper", "-f", rollbackPath, ...smartArg]);
        }

        if (previewColourLock) {
            pendingPreviewClear = true;
        } else {
            Colours.showPreview = false;
            pendingPreviewClear = false;
        }
    }

    function getThumbnailPath(path: string): string {
        if (path.endsWith("project.json")) {
            let content = CUtils.readFile(path);
            try {
                let json = JSON.parse(content);
                if (json.preview) {
                    return path.substring(0, path.length - 12) + json.preview;
                }
            } catch (e) {
                console.warn("Failed to parse project.json:", e);
            }
            return path;
        }
        if (isVideo(path)) {
            return getWallpaperThumb(path);
        }
        return path;
    }

    onPreviewColourLockChanged: {
        if (!previewColourLock && pendingPreviewClear) {
            colorReleaseTimer.restart();
        }
    }

    list: wallpapers.entries
    key: "relativePath"
    useFuzzy: GlobalConfig.launcher.useFuzzy.wallpapers
    extraOpts: useFuzzy ? ({}) : ({
            forward: false
        })

    // cena nativa reconvertida (ajustes no editor): o fundo recarrega se for a atual
    signal nativoMudou(string dir)

    IpcHandler {
        function get(): string {
            return root.actualCurrent;
        }

        function nativoRecarregar(dir: string): void {
            root.nativoMudou(dir);
        }

        function set(path: string): void {
            root.setWallpaper(path);
        }

        function list(): string {
            return root.list.map(w => w.path).join("\n");
        }

        target: "wallpaper"
    }

    FileView {
        path: `${Paths.state}/wallpaper/enable_animation.txt`
        printErrors: false
        onLoaded: {
            const val = text().trim();
            if (val === "0") root.enableAnimation = false;
            else if (val === "1") root.enableAnimation = true;
        }
    }

    FileView {
        path: root.currentNamePath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            let wall = text().trim();
            if (!wall) {
                wall = root.fallback;
                Quickshell.execDetached(["eclipse", "wallpaper", "-f", root.fallback, ...root.smartArg]);
            }
            root.actualCurrent = wall;
            root.previewColourLock = false;

            if (root.isVideo(root.actualCurrent)) {
                wallpaperMode = "animated";
                if (!root.lastAnimated) root.lastAnimated = wall;
            } else {
                wallpaperMode = "static";
                if (!root.lastStatic) root.lastStatic = wall;
            }
        }
        onLoadFailed: {
            root.actualCurrent = root.fallback;
            root.previewColourLock = false;
            Quickshell.execDetached(["eclipse", "wallpaper", "-f", root.fallback, ...root.smartArg]);
        }
    }

    FileView {
        path: `${Paths.state}/wallpaper/last_static.txt`
        printErrors: false
        onLoaded: {
            const val = text().trim();
            if (val) root.lastStatic = val;
        }
    }

    FileView {
        path: `${Paths.state}/wallpaper/last_animated.txt`
        printErrors: false
        onLoaded: {
            const val = text().trim();
            if (val) root.lastAnimated = val;
        }
    }

    function updateCombinedList() {
        let arr = [];
        for (let i = 0; i < wallpapers.entries.length; i++) {
            arr.push(wallpapers.entries[i]);
        }
        for (let i = 0; i < weWallpapers.entries.length; i++) {
            arr.push(weWallpapers.entries[i]);
        }
        for (let i = 0; i < localWallpapers.entries.length; i++) {
            arr.push(localWallpapers.entries[i]);
        }
        root.list = arr;
    }

    property alias weVolume: weAdapter.volume
    property alias weSilent: weAdapter.silent
    // Slider é percentual; ganho real em curva cúbica (como o PulseAudio): 50% ≈ -18 dB, 1% ≈ mudo
    readonly property real weGain: Math.pow(weVolume, 3)
    property alias weAutomute: weAdapter.automute
    property alias weFps: weAdapter.fps
    // cenas do WE convertidas para QML (eclipse-we-nativo) em vez do linux-wallpaperengine
    property alias weNativo: weAdapter.nativo

    // Ajustes por wallpaper do app Wallpaper Engine (per-wallpaper.json):
    // { "<pasta do projeto WE ou arquivo local>": { fps, speed, video } }
    //   fps   = --fps do linux-wallpaperengine (cenas)
    //   speed = velocidade do vídeo (playbackRate)
    //   video = versão reduzida (resolução/fps) que toca no lugar do original
    property var perWall: ({})

    function wallOpts(key: string): var {
        return (key && root.perWall[key]) || ({});
    }

    // Vídeo que toca de fato: a versão reduzida, se existir
    function optimizedVideo(key: string): string {
        const v = root.wallOpts(key).video;
        return v && CUtils.fileExists(v) ? v : "";
    }
    onWeVolumeChanged: weStore.writeAdapter()
    onWeSilentChanged: weStore.writeAdapter()
    
    Component.onCompleted: CUtils.mkdirp(Paths.state + "/wallpaper")

    FileView {
        path: `${Paths.state}/wallpaper/per-wallpaper.json`
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const data = JSON.parse(text() || "{}");
                root.perWall = (data && typeof data === "object") ? data : {};
            } catch (e) {
                console.warn("Wallpapers: per-wallpaper.json inválido:", e);
            }
        }
        onLoadFailed: root.perWall = {}
    }

    FileView {
        id: weStore

        path: `${Paths.state}/wallpaper/wallpaper-engine.json`
        printErrors: false
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: weAdapter

            property real volume: 0.15
            property bool silent: false
            // o linux-wallpaperengine se cala sozinho quando outro app toca som
            // (Discord/navegador abertos = wallpaper sempre mudo); false passa --noautomute
            property bool automute: false
            // limite de FPS do linux-wallpaperengine (o padrão dele é 30)
            property int fps: 90
            property bool nativo: true
        }
    }

    FileSystemModel {
        id: wallpapers
        recursive: true
        path: Paths.wallsdir
        filter: FileSystemModel.Files
        nameFilters: Array.from(Images.validImageExtensions).concat(Array.from(Images.validVideoExtensions)).map(e => `*.${e}`).concat(["project.json"])
        onEntriesChanged: root.updateCombinedList()
    }

    FileSystemModel {
        id: weWallpapers
        recursive: true
        path: Quickshell.env("HOME") + "/.local/share/Steam/steamapps/workshop/content/431960"
        filter: FileSystemModel.Files
        nameFilters: ["project.json"]
        onEntriesChanged: root.updateCombinedList()
    }

    FileSystemModel {
        id: localWallpapers
        path: root.localDir
        filter: FileSystemModel.Files
        nameFilters: Array.from(Images.validImageExtensions).concat(Array.from(Images.validVideoExtensions)).map(e => `*.${e}`)
        onEntriesChanged: root.updateCombinedList()
    }

    Process {
        id: getPreviewColoursProc

        property string currentProcessingPath: ""

        // project.json do Wallpaper Engine: as cores saem da imagem de prévia dele
        command: ["eclipse", "wallpaper", "-p", currentProcessingPath.endsWith("project.json") ? root.getThumbnailPath(currentProcessingPath) : currentProcessingPath, ...root.smartArg]

        function startFor(path) {
            if (!path) return;
            currentProcessingPath = path;
            running = true;
        }

        stdout: StdioCollector {
            onStreamFinished: {
                if (!root.showPreview) return;

                const raw = text ? text.trim() : "";
                if (raw) {
                    try {
                        JSON.parse(raw);
                        Colours.load(raw, true);
                        Colours.showPreview = true;
                    } catch (e) {
                        // Ignore incomplete or invalid output
                    }
                }

                if (root.showPreview && root.previewPath !== "" && root.previewPath !== getPreviewColoursProc.currentProcessingPath) {
                    getPreviewColoursProc.startFor(root.previewPath);
                }
            }
        }
    }

    property bool _refreshing: false
    property bool restoreWallpaperMode: false
    property var itemBusters: ({})

    FileView {
        path: "/tmp/eclipse_thumb_ready.txt"
        watchChanges: true
        printErrors: false
        onLoaded: {
            const raw = text().trim();
            if (!raw) return;
            
            const lines = raw.split("\n");
            let busters = Object.assign({}, root.itemBusters);
            let changed = false;
            const now = Date.now().toString();

            for (let i = 0; i < lines.length; i++) {
                let line = lines[i].trim();
                if (line.indexOf("file://") === 0) line = line.substring(7);
                if (line && !busters[line]) {
                    busters[line] = now;
                    busters["file://" + line] = now;
                    changed = true;
                }
            }
            if (changed) {
                root.itemBusters = busters;
            }
        }
    }

    function refreshAnimatedThumbs() {
        if (_refreshing) return;
        itemBusters = {};
        _refreshing = true;
        _extractThumbsProc.running = true;
    }

    Process {
        id: _extractThumbsProc

        command: ["eclipse", "wallpaper", "--extract-thumbs"]
        onExited: (exitCode, exitStatus) => {
            root._refreshing = false;
            root.cacheBuster = Date.now().toString();
            root.restoreWallpaperMode = true;
        }
    }
}
