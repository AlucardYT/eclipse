pragma Singleton

import QtQuick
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

    property string lastStatic: ""
    property string lastAnimated: ""

    property var _hashCache: ({})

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

    readonly property string localDir: Quickshell.env("HOME") + "/.local/share/wallpaper-engine-gui/local"

    readonly property var grouped: {
        let grp = { "Main": [], "Wallpaper Engine": [] };
        for (let i = 0; i < root.list.length; i++) {
            const w = root.list[i];
            if (w.parentDir.includes("steamapps/workshop/content/431960"))
                grp["Wallpaper Engine"].push(w);
            else if (w.parentDir === root.localDir && root.isVideo(w.path))
                grp["Wallpaper Engine"].push(w);
            else
                grp["Main"].push(w);
        }
        return grp;
    }

    property alias weVolume: weAdapter.volume
    property alias weSilent: weAdapter.silent
    readonly property real weGain: Math.pow(weVolume, 3)
    property alias weAutomute: weAdapter.automute
    property alias weFps: weAdapter.fps
    property alias weNative: weAdapter.nativo

    property var perWall: ({})

    property bool _refreshing: false
    property bool restoreWallpaperMode: false
    property var itemBusters: ({})

    signal nativeChanged(string dir)

    list: wallpapers.entries
    key: "relativePath"
    useFuzzy: GlobalConfig.launcher.useFuzzy.wallpapers
    extraOpts: useFuzzy ? ({}) : ({
            forward: false
        })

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

    onEnableAnimationChanged: writeState("enable_animation.txt", enableAnimation ? "1" : "0")

    onPreviewColourLockChanged: {
        if (!previewColourLock && pendingPreviewClear) {
            colorReleaseTimer.restart();
        }
    }
    onWeVolumeChanged: weStore.writeAdapter()
    onWeSilentChanged: weStore.writeAdapter()

    Component.onCompleted: CUtils.mkdirp(Paths.state + "/wallpaper")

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

    readonly property var tagAliases: ({
            "WE": ["we", "wallpaper engine", "wallpaperengine", "workshop", "oficina"],
            "KNCHAN": ["knchan", "konachan", "kc"],
            "WHAVEN": ["whaven", "wallhaven", "wh"],
            "LOCAL": ["local"],
            "red": ["vermelho"],
            "blue": ["azul"],
            "green": ["verde"],
            "orange": ["laranja"],
            "pink": ["rosa"],
            "purple": ["roxo"],
            "black and white": ["preto e branco", "bw", "pb", "black", "white", "preto", "branco"],
            "video": ["vídeo", "animated", "animado", "animada"],
            "image": ["imagem", "static", "estático", "estatico"],
            "scene": ["cena"]
        })
    property var _tagCache: ({})

    function originOf(w: FileSystemEntry): string {
        const dir = String(w.parentDir).toLowerCase();
        const name = String(w.name).toLowerCase();
        if (dir.includes("steamapps/workshop/content/431960"))
            return "WE";
        if (dir.includes("/konachan") || name.startsWith("konachan"))
            return "KNCHAN";
        if (dir.includes("/wallhaven") || name.startsWith("wallhaven-"))
            return "WHAVEN";
        return "LOCAL";
    }

    function tagsFor(w: FileSystemEntry): var {
        const cached = _tagCache[w.path];
        if (cached)
            return cached;
        const base = [originOf(w), colorFolderFor(w)];
        let title = w.name;
        if (w.name === "project.json") {
            let type = "";
            try {
                const p = JSON.parse(CUtils.readFile(w.path)) || {};
                title = p.title || w.parentDir.split("/").pop();
                type = String(p.type || "").toLowerCase();
            } catch (e) {}
            base.push(type, type === "scene" ? "video" : "");
        } else {
            const ext = String(w.name).split(".").pop().toLowerCase();
            base.push(ext, ext === "jpeg" ? "jpg" : "", isVideo(w.name) || ext === "gif" ? "video" : "image");
        }
        const tags = new Set();
        for (const t of base) {
            if (!t)
                continue;
            const k = t.toLowerCase();
            tags.add(k);
            for (const [main, alts] of Object.entries(tagAliases))
                if (main.toLowerCase() === k)
                    alts.forEach(a => tags.add(a));
        }
        return _tagCache[w.path] = { tags: [...tags], title: String(title).toLowerCase() };
    }

    function isTag(term: string): bool {
        const t = term.toLowerCase();
        return Object.entries(tagAliases).some(([m, alts]) => m.toLowerCase() === t || alts.includes(t))
            || colorFolders.some(c => c.toLowerCase() === t) || ["mp4", "webm", "mkv", "jpg", "jpeg", "png", "gif", "webp"].includes(t);
    }

    function matchesGroup(w: FileSystemEntry, group: string): bool {
        const info = tagsFor(w);
        let rest = ` ${group} `;
        for (const t of info.tags)
            if (t.includes(" ") && rest.includes(` ${t} `))
                rest = rest.replace(` ${t} `, " ");
        return rest.trim().split(" ").filter(x => x).every(word => info.tags.includes(word) || info.title.includes(word));
    }

    function tagQuery(walls: var, search: string): var {
        const groups = search.toLowerCase().split(/[,;|]/).map(g => g.trim().replace(/\s+/g, " ")).filter(g => g);
        return walls.filter(w => groups.some(g => matchesGroup(w, g)));
    }

    function usesTags(search: string): bool {
        if (/[,;|]/.test(search))
            return true;
        const s = search.toLowerCase().trim().replace(/\s+/g, " ");
        return s.split(" ").some(isTag) || Object.values(tagAliases).some(alts => alts.some(a => a.includes(" ") && s.includes(a)));
    }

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

    function captureRollbackState() {
        if (!isTrackingRollback) {
            rollbackPath = actualCurrent;
            rollbackMode = wallpaperMode;
            isTrackingRollback = true;
        }
    }

    function writeState(name: string, value: string): void {
        CUtils.mkdirp(`${Paths.state}/wallpaper`);
        CUtils.writeFile(`${Paths.state}/wallpaper/${name}`, value + "\n");
    }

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

    onListChanged: _tagCache = {}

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

    function wallOpts(key: string): var {
        return (key && root.perWall[key]) || ({});
    }

    function optimizedVideo(key: string): string {
        const v = root.wallOpts(key).video;
        return v && CUtils.fileExists(v) ? v : "";
    }

    Timer {
        id: colorReleaseTimer
        interval: 180
        repeat: false
        onTriggered: {
            if (!previewColourLock && pendingPreviewClear) {
                Colours.showPreview = false;
                pendingPreviewClear = false;
            }
        }
    }

    IpcHandler {
        target: "wallpaper"

        function get(): string {
            return root.actualCurrent;
        }

        function nativoRecarregar(dir: string): void {
            root.nativeChanged(dir);
        }

        function set(path: string): void {
            root.setWallpaper(path);
        }

        function list(): string {
            return root.list.map(w => w.path).join("\n");
        }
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
                console.warn("Wallpapers: invalid per-wallpaper.json:", e);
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
            property bool automute: false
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

        command: ["eclipse", "wallpaper", "-p", currentProcessingPath.endsWith("project.json") ? root.getThumbnailPath(currentProcessingPath) : currentProcessingPath, ...root.smartArg]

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
                    }
                }

                if (root.showPreview && root.previewPath !== "" && root.previewPath !== getPreviewColoursProc.currentProcessingPath) {
                    getPreviewColoursProc.startFor(root.previewPath);
                }
            }
        }

        function startFor(path) {
            if (!path) return;
            currentProcessingPath = path;
            running = true;
        }
    }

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

    Process {
        command: ["eclipse", "wallpaper", "--extract-thumbs"]
        onExited: (exitCode, exitStatus) => {
            root._refreshing = false;
            root.cacheBuster = Date.now().toString();
            root.restoreWallpaperMode = true;
        }
    }
}
