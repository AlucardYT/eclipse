import QtQuick
import Quickshell
import Eclipse

QtObject {
    id: root

    readonly property string configPath: Quickshell.env("HOME") + "/.config/eclipse/hypr-vars.lua"
    readonly property string defaultsPath: Quickshell.env("HOME") + "/.config/hypr/variables.lua"
    property var vars: ({})
    property var defaults: ({})

    Component.onCompleted: load()

    function parseVarLine(line) {
        const m = line.match(/^\s*([a-zA-Z0-9_]+)\s*=\s*(.*)$/);
        if (!m || m[1] === "return" || m[1] === "local") return null;
        const rest = m[2];
        let quote = "", i = 0;
        for (; i < rest.length; i++) {
            const ch = rest[i];
            if (quote) {
                if (ch === "\\") i++;
                else if (ch === quote) quote = "";
            } else if (ch === '"' || ch === "'") {
                quote = ch;
            } else if (ch === "-" && rest[i + 1] === "-") {
                break;
            }
        }
        const raw = rest.substring(0, i).trim().replace(/,$/, "").trim();
        if (raw === "") return null;
        const comment = rest.substring(i).replace(/^--\s*/, "").replace(/,\s*$/, "").trim();
        return { key: m[1], raw: raw, comment: comment };
    }

    function decodeRaw(raw) {
        if (raw === "true") return true;
        if (raw === "false") return false;
        const sm = raw.match(/^"((?:[^"\\]|\\.)*)"$/);
        if (sm) return sm[1].replace(/\\(.)/g, "$1");
        if (raw !== "" && !isNaN(Number(raw))) return Number(raw);
        return raw;
    }

    function bindText(v) {
        const s = String(v);
        if (!/^\{.*\}$/.test(s.trim()))
            return s;
        const keys = [];
        const re = /"((?:[^"\\]|\\.)*)"/g;
        let m;
        while ((m = re.exec(s)) !== null)
            keys.push(m[1]);
        return keys.join("  ·  ");
    }

    function luaString(s) {
        return '"' + String(s).replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"';
    }

    function read(path) {
        const content = CUtils.fileExists(path) ? CUtils.readFile(path) : "";
        const lines = (content || "").split("\n");
        let raws = {}, comments = {};
        for (let i = 0; i < lines.length; i++) {
            const p = parseVarLine(lines[i]);
            if (!p) continue;
            raws[p.key] = p.raw;
            if (p.comment) comments[p.key] = p.comment;
        }
        return { lines: lines, raws: raws, comments: comments };
    }

    function save(key, val) {
        if (typeof val === "boolean") val = val ? "true" : "false";
        else if (typeof val === "string" && !val.startsWith("rgba")) val = luaString(val);
        else val = String(val);
        const f = read(configPath);
        f.raws[key] = val;
        write(f);
    }

    function remove(key) {
        if (!CUtils.fileExists(configPath)) return;
        const f = read(configPath);
        if (f.raws[key] === undefined) return;
        delete f.raws[key];
        delete f.comments[key];
        write(f);
    }

    function write(f) {
        const currentVars = f.raws;
        let needsScheme = false;
        for (let k in currentVars) {
            if (String(currentVars[k]).includes("scheme.")) needsScheme = true;
        }

        let newContent = needsScheme ? 'local scheme = require("scheme.current")\n\nreturn {\n' : 'return {\n';
        const preamble = f.lines.filter(l => /^\s*require\(/.test(l)).join("\n");
        if (preamble) newContent = preamble + "\n\n" + newContent;
        let written = {};
        const line = k => "    " + k.padEnd(26) + " = " + currentVars[k] + "," + (f.comments[k] ? " -- " + f.comments[k] : "") + "\n";

        let schema = [
            { cat: "Apps", keys: ["terminal", "browser", "editor", "fileExplorer", "audioSettings"] },
            { cat: "Touchpad", keys: ["touchpadDisableTyping", "touchScrollFactor", "gestureFingers", "workspaceSwipeFingers", "gestureFingersMore"] },
            { cat: "Blur", keys: ["blurEnabled", "blurSpecialWs", "blurPopups", "blurInputMethods", "blurSize", "blurPasses", "blurXray"] },
            { cat: "Shadow", keys: ["shadowEnabled", "shadowRange", "shadowRenderPower", "shadowColour"] },
            { cat: "Gaps", keys: ["workspaceGaps", "windowGapsIn", "windowGapsOut", "singleWindowGapsOut"] },
            { cat: "Window styling", keys: ["windowOpacity", "windowRounding", "windowBorderSize", "activeWindowBorderColour", "inactiveWindowBorderColour"] },
            { cat: "Misc", keys: ["volumeStep", "cursorTheme", "cursorSize", "sleepGestureCmd"] },

            { cat: "Workspaces", keys: ["kbMoveWinToWs", "kbMoveWinToWsGroup", "kbGoToWs", "kbGoToWsGroup", "kbNextWs", "kbPrevWs"] },
            { cat: "Window Group", keys: ["kbWindowGroupCycleNext", "kbWindowGroupCyclePrev", "kbUngroup", "kbToggleGroup"] },
            { cat: "Window Action", keys: ["kbMoveWindow", "kbResizeWindow", "kbWindowPip", "kbPinWindow", "kbWindowFullscreen", "kbWindowBorderedFullscreen", "kbToggleWindowFloating", "kbCloseWindow"] },
            { cat: "Special workspaces toggles", keys: ["kbSpecialWs", "kbSystemMonitorWs", "kbMusicWs", "kbCommunicationWs", "kbTodoWs"] },
            { cat: "Apps (Keybinds)", keys: ["kbTerminal", "kbBrowser", "kbEditor", "kbFileExplorer"] },
            { cat: "Misc (Keybinds)", keys: ["kbSession", "kbShowSidebar", "kbClearNotifs", "kbShowPanels", "kbLock", "kbRestoreLock"] }
        ];

        for (let c = 0; c < schema.length; c++) {
            let cat = schema[c];
            let catHasVars = false;
            for (let k = 0; k < cat.keys.length; k++) {
                let kName = cat.keys[k];
                if (currentVars[kName] !== undefined) {
                    if (!catHasVars) {
                        newContent += "    -- " + cat.cat + "\n";
                        catHasVars = true;
                    }
                    newContent += line(kName);
                    written[kName] = true;
                }
            }
            if (catHasVars) newContent += "\n";
        }

        let customHasVars = false;
        for (let kName in currentVars) {
            if (!written[kName]) {
                if (!customHasVars) {
                    newContent += "    -- Custom\n";
                    customHasVars = true;
                }
                newContent += line(kName);
            }
        }

        newContent = newContent.replace(/\s+$/, "") + "\n}\n";

        if (!CUtils.writeFile(configPath, newContent))
            console.warn("Couldn't write", configPath);
        load();
    }

    function load() {
        let dVars = {};
        const d = read(defaultsPath);
        for (let k in d.raws) dVars[k] = decodeRaw(d.raws[k]);
        root.defaults = dVars;

        let newVars = {};
        const f = read(configPath);
        for (let k in f.raws) newVars[k] = decodeRaw(f.raws[k]);
        root.vars = newVars;
    }
}
