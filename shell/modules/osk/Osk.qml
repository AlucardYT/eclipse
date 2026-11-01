pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.components.misc
import qs.services
import qs.utils
import qs.i18n
import qs.modules.emojikb as Emoji
import "dict.js" as Dict

// Teclado virtual (estilo end-4). Abre sozinho quando um campo de texto ganha o foco
// (o eclipse-osk é o "input method" do seat e avisa) ou com Super+Ctrl+/.
// Não pega o foco do teclado: o texto vai pro app focado pelo próprio input method
// (commit_string), e o controle chega pelo controle-xbox → socket do eclipse-osk.
Singleton {
    id: root

    property bool open
    property bool autoOpened
    property string screenName
    property bool hovered

    // preferências (guardadas em osk.json)
    property string mode: "nunca" // sempre | controle | nunca
    property bool pinned
    property string lang: "pt" // dicionário das sugestões: pt | en (independe do idioma do shell)
    property var userWords: ({})
    // posição (analógico direito arrasta; RS volta pro meio), em px a partir do centro de baixo
    property real offsetX
    property real offsetY

    // campo de texto focado (vem do eclipse-osk)
    property bool daemonOk
    property string daemonError
    property bool fieldActive
    property int purpose
    property int hint
    property string before
    property bool knownText
    property bool sensitive
    property real padAge: -1

    // estado do teclado
    property bool shift
    property bool caps
    property int layer // 0 letras, 1 símbolos
    property string deadKey
    property string localWord
    property bool padUsed
    // seleção do controle: linha -1 = barra de sugestões
    property int selRow: 2
    property int selCol: 5

    // tecla apertada pelo controle (a tecla pisca)
    signal padActionDone(int r, int c)

    readonly property bool terminal: purpose === 13
    readonly property string currentWord: {
        if (sensitive)
            return "";
        const src = fieldActive && knownText ? before : localWord;
        const m = src.match(/[A-Za-zÀ-ÖØ-öø-ÿ'-]+$/);
        return m ? m[0] : "";
    }
    property bool dictLoaded
    readonly property var suggestions: dictLoaded || Object.keys(userWords).length ? Dict.suggest(currentWord, userWords, 3) : []
    readonly property bool upper: shift || caps

    readonly property var compose: ({
            "´": { a: "á", e: "é", i: "í", o: "ó", u: "ú", c: "ç" },
            "~": { a: "ã", o: "õ", n: "ñ" },
            "^": { a: "â", e: "ê", i: "î", o: "ô", u: "û" },
            "`": { a: "à", e: "è", o: "ò" }
        })

    // w = largura em unidades (cada linha soma 12)
    readonly property var layers: [
        [
            [k("1"), k("2"), k("3"), k("4"), k("5"), k("6"), k("7"), k("8"), k("9"), k("0"), s("back", 2)],
            [k("q"), k("w"), k("e"), k("r"), k("t"), k("y"), k("u"), k("i"), k("o"), k("p"), d("´"), d("~")],
            [k("a"), k("s"), k("d"), k("f"), k("g"), k("h"), k("j"), k("k"), k("l"), k("ç"), d("^"), d("`")],
            [s("shift", 1.5), k("z"), k("x"), k("c"), k("v"), k("b"), k("n"), k("m"), k(","), k("."), s("enter", 1.5)],
            [s("layer", 1.5), s("left"), k("-"), s("space", 5), k("?"), s("right"), s("hide", 1.5)]
        ],
        [
            [k("1"), k("2"), k("3"), k("4"), k("5"), k("6"), k("7"), k("8"), k("9"), k("0"), s("back", 2)],
            [k("@"), k("#"), k("$"), k("%"), k("&"), k("*"), k("("), k(")"), k("-"), k("+"), k("="), k("/")],
            [k("!"), k("?"), k("\""), k("'"), k(":"), k(";"), k("_"), k("\\"), k("|"), k("{"), k("}"), k("€")],
            [s("tab", 1.5), k("["), k("]"), k("<"), k(">"), k("^"), k("`"), k("~"), k("°"), k("º"), s("enter", 1.5)],
            [s("layer", 1.5), s("left"), k(","), s("space", 5), k("."), s("right"), s("hide", 1.5)]
        ]
    ]
    readonly property var rows: layers[layer]

    function k(c: string): var {
        return { t: "char", c: c, w: 1 };
    }
    function d(c: string): var {
        return { t: "dead", c: c, w: 1 };
    }
    function s(t: string, w: real): var {
        return { t: t, c: "", w: w || 1 };
    }

    // ---- abrir/fechar ------------------------------------------------------

    function show(auto: bool): void {
        hideTimer.stop();
        if (!open) {
            screenName = Hypr.focusedMonitor?.name ?? "";
            shift = false;
            caps = false;
            layer = 0;
            deadKey = "";
            localWord = "";
            selRow = 2;
            selCol = 5;
        }
        autoOpened = auto && (autoOpened || !open);
        open = true;
    }

    function hide(): void {
        open = false;
        autoOpened = false;
    }

    function toggle(): void {
        if (open)
            hide();
        else
            show(false);
    }

    function wantsAuto(): bool {
        if (mode === "nunca")
            return false;
        if (mode === "controle" && (padAge < 0 || padAge > 120))
            return false;
        // os campos do próprio shell (launcher, busca de emoji) ficam no mesmo lugar
        if (ShellState.forActive()?.launcher || Emoji.EmojiKb.open)
            return false;
        return true;
    }

    onOpenChanged: send(`open ${open ? 1 : 0}`)

    // ---- digitar -----------------------------------------------------------

    function send(cmd: string): void {
        if (proc.running)
            proc.write(cmd + "\n");
    }

    function typeText(t: string): void {
        send(`text ${t}`);
        if (/^[A-Za-zÀ-ÖØ-öø-ÿ'-]+$/.test(t))
            localWord += t;
        else {
            learn(localWord);
            localWord = "";
        }
        // texto conhecido só chega depois do commit: adianta pra sugestão não piscar
        if (fieldActive && knownText)
            before += t;
    }

    function backspace(): void {
        send("key BackSpace");
        deadKey = "";
        localWord = localWord.slice(0, -1);
        if (fieldActive && knownText)
            before = before.slice(0, -1);
    }

    function enter(): void {
        learn(currentWord);
        localWord = "";
        send("key Return");
    }

    function space(): void {
        learn(currentWord);
        typeText(" ");
    }

    function pressShift(): void {
        if (caps) {
            caps = false;
            shift = false;
        } else if (shift && shiftTimer.running) {
            caps = true;
        } else {
            shift = !shift;
            shiftTimer.restart();
        }
    }

    function pressChar(c: string): void {
        let out = upper ? c.toUpperCase() : c;
        if (deadKey) {
            const map = compose[deadKey] ?? {};
            const low = c.toLowerCase();
            out = map[low] ? (upper ? map[low].toUpperCase() : map[low]) : deadKey + out;
            deadKey = "";
        }
        typeText(out);
        if (shift && !caps)
            shift = false;
    }

    function press(key: var): void {
        switch (key.t) {
        case "char":
            pressChar(key.c);
            break;
        case "dead":
            if (deadKey === key.c) {
                deadKey = "";
                typeText(key.c);
            } else {
                deadKey = key.c;
            }
            break;
        case "back":
            backspace();
            break;
        case "enter":
            enter();
            break;
        case "space":
            space();
            break;
        case "shift":
            pressShift();
            break;
        case "layer":
            layer = layer ? 0 : 1;
            deadKey = "";
            break;
        case "tab":
            localWord = "";
            send("key Tab");
            break;
        case "left":
        case "right":
            localWord = "";
            send(`key ${key.t === "left" ? "Left" : "Right"}`);
            break;
        case "hide":
            hide();
            break;
        }
    }

    function accept(word: string): void {
        const typed = currentWord;
        const text = word + (terminal ? "" : " ");
        send(`replace ${Dict.utf8len(typed)} ${[...typed].length} ${text}`);
        learn(word);
        localWord = "";
        deadKey = "";
        if (fieldActive && knownText)
            before = before.slice(0, before.length - typed.length) + text;
        if (shift && !caps)
            shift = false;
    }

    function learn(w: string): void {
        if (sensitive || !w || w.length < 2 || !/[A-Za-zÀ-ÖØ-öø-ÿ]/.test(w))
            return;
        const key = w.toLowerCase();
        const u = Object.assign({}, userWords);
        u[key] = (u[key] ?? 0) + 1;
        userWords = u;
        saveTimer.restart();
    }

    // ---- controle ----------------------------------------------------------

    function keyCenter(row: int, col: int): real {
        const r = rows[row];
        let x = 0;
        for (let i = 0; i < col; i++)
            x += r[i].w;
        return x + r[col].w / 2;
    }

    function colAt(row: int, x: real): int {
        const r = rows[row];
        let acc = 0;
        for (let i = 0; i < r.length; i++) {
            acc += r[i].w;
            if (x < acc)
                return i;
        }
        return r.length - 1;
    }

    function moveSel(dx: int, dy: int): void {
        padUsed = true;
        const nSug = suggestions.length;
        if (dy !== 0) {
            const x = selRow < 0 ? (selCol + 0.5) * 4 : keyCenter(selRow, selCol);
            let row = selRow + dy;
            if (row < 0 && nSug === 0)
                row = rows.length - 1;
            if (row < -1)
                row = rows.length - 1;
            if (row >= rows.length)
                row = nSug ? -1 : 0;
            selRow = row;
            selCol = row < 0 ? Math.min(nSug - 1, Math.floor(x / 4)) : colAt(row, x);
            return;
        }
        // LB/RB e ←/→: anda na ordem das teclas, passando de uma linha pra outra
        if (selRow < 0) {
            selCol = (selCol + dx + nSug) % nSug;
            return;
        }
        let col = selCol + dx, row = selRow;
        if (col < 0) {
            row = (row - 1 + rows.length) % rows.length;
            col = rows[row].length - 1;
        } else if (col >= rows[row].length) {
            row = (row + 1) % rows.length;
            col = 0;
        }
        selRow = row;
        selCol = col;
    }

    function flashType(t: string): void {
        for (let r = 0; r < rows.length; r++)
            for (let c = 0; c < rows[r].length; c++)
                if (rows[r][c].t === t)
                    padActionDone(r, c);
    }

    function padAction(b: string): void {
        padUsed = true;
        switch (b) {
        case "A":
            if (selRow < 0) {
                if (suggestions[selCol])
                    accept(suggestions[selCol]);
                selRow = 0;
                selCol = Math.min(selCol * 4, rows[0].length - 1);
            } else {
                padActionDone(selRow, selCol);
                press(rows[selRow][selCol]);
            }
            break;
        case "B":
            flashType("back");
            backspace();
            break;
        case "X":
            flashType("space");
            space();
            break;
        case "Y":
            flashType("shift");
            pressShift();
            break;
        // LB/RB andam com o cursor no texto (uma letra pra trás/pra frente)
        case "LB":
        case "RB":
            flashType(b === "LB" ? "left" : "right");
            press({ t: b === "LB" ? "left" : "right" });
            break;
        case "Esquerda":
            moveSel(-1, 0);
            break;
        case "Direita":
            moveSel(1, 0);
            break;
        case "Cima":
            moveSel(0, -1);
            break;
        case "Baixo":
            moveSel(0, 1);
            break;
        case "Menu":
            flashType("enter");
            enter();
            break;
        case "View":
            layer = layer ? 0 : 1;
            break;
        case "LS":
            hide();
            break;
        case "RS":
            offsetX = 0;
            offsetY = 0;
            saveTimer.restart();
            break;
        }
    }

    onSuggestionsChanged: {
        if (selRow < 0 && suggestions.length === 0)
            selRow = 0;
        else if (selRow < 0)
            selCol = Math.min(selCol, suggestions.length - 1);
    }
    onLayerChanged: selCol = Math.min(selCol, rows[Math.max(0, selRow)].length - 1)

    readonly property var repeatable: ["B", "LB", "RB", "Esquerda", "Direita", "Cima", "Baixo"]
    property string repeating

    function handle(m: var): void {
        if (m.ev === "ativo") {
            daemonOk = true;
            purpose = m.purpose;
            hint = m.hint;
            padAge = m.pad;
            if (m.v && !fieldActive) {
                fieldActive = true;
                localWord = "";
                hideTimer.stop();
                if (!open && wantsAuto())
                    showTimer.restart();
            } else if (!m.v && fieldActive) {
                fieldActive = false;
                knownText = false;
                before = "";
                showTimer.stop();
                if (open && autoOpened)
                    hideTimer.restart();
            }
            sensitive = (hint & 0x80) !== 0 || purpose === 8 || purpose === 9;
            // auto_capitalization: maiúscula no começo de frase
            if ((hint & 0x4) && fieldActive && !caps)
                shift = /(^|[.!?]\s+)$/.test(before);
        } else if (m.ev === "texto") {
            knownText = m.conhecido;
            sensitive = m.sensivel;
            before = m.antes;
            if ((hint & 0x4) && !caps)
                shift = /(^|[.!?]\s+)$/.test(before);
        } else if (m.ev === "pad") {
            if (!open)
                return;
            if (m.v) {
                padAction(m.b);
                if (repeatable.includes(m.b)) {
                    repeating = m.b;
                    repeatTimer.interval = 380;
                    repeatTimer.restart();
                }
            } else if (repeating === m.b) {
                repeating = "";
                repeatTimer.stop();
            }
        } else if (m.ev === "mover") {
            if (!open)
                return;
            // presa dentro da tela (o teclado tem ~800×400)
            const scr = Quickshell.screens.find(sc => sc.name === screenName);
            const w = scr?.width ?? 1920, h = scr?.height ?? 1080;
            offsetX = Math.max(-(w - 800) / 2, Math.min((w - 800) / 2, offsetX + m.x));
            offsetY = Math.max(0, Math.min(h - 420, offsetY - m.y));
            saveTimer.restart();
        } else if (m.ev === "erro") {
            daemonError = m.msg;
            console.warn("eclipse-osk:", m.msg);
        }
    }

    // ---- processos e timers ------------------------------------------------

    Process {
        id: proc

        command: ["eclipse-osk"]
        running: true
        stdinEnabled: true
        stdout: SplitParser {
            onRead: line => {
                try {
                    root.handle(JSON.parse(line));
                } catch (e) {
                    console.warn("eclipse-osk:", line);
                }
            }
        }
        onStarted: {
            if (root.open)
                root.send("open 1");
        }
        onExited: code => {
            root.daemonOk = false;
            root.fieldActive = false;
            restartTimer.restart();
        }
    }

    Timer {
        id: restartTimer

        interval: 3000
        onTriggered: proc.running = true
    }

    // espera um pouco: páginas que focam e desfocam campo na hora não fazem o teclado piscar
    Timer {
        id: showTimer

        interval: 160
        onTriggered: {
            if (root.fieldActive && !root.open && root.wantsAuto())
                root.show(true);
        }
    }

    Timer {
        id: hideTimer

        interval: 700
        onTriggered: {
            if (root.fieldActive || !root.autoOpened)
                return;
            if (root.hovered)
                restart();
            else
                root.hide();
        }
    }

    Timer {
        id: shiftTimer

        interval: 400
    }

    Timer {
        id: repeatTimer

        repeat: true
        onTriggered: {
            interval = 70;
            if (root.repeating && root.open)
                root.padAction(root.repeating);
            else
                stop();
        }
    }

    Timer {
        id: saveTimer

        interval: 2000
        onTriggered: root.save()
    }

    function save(): void {
        // só as 3000 palavras mais usadas
        const entries = Object.entries(userWords).sort((a, b) => b[1] - a[1]).slice(0, 3000);
        stateFile.setText(JSON.stringify({
            mode: mode,
            pinned: pinned,
            lang: lang,
            x: Math.round(offsetX),
            y: Math.round(offsetY),
            words: entries.reduce((o, e) => {
                o[e[0]] = e[1];
                return o;
            }, {})
        }));
    }

    onModeChanged: saveTimer.restart()
    onPinnedChanged: saveTimer.restart()
    onLangChanged: saveTimer.restart()

    FileView {
        id: stateFile

        path: `${Paths.state}/osk.json`
        printErrors: false
        onLoaded: {
            try {
                const s = JSON.parse(text());
                root.mode = s.mode ?? "nunca";
                root.pinned = s.pinned ?? false;
                root.lang = s.lang === "en" ? "en" : "pt";
                root.offsetX = s.x ?? 0;
                root.offsetY = s.y ?? 0;
                root.userWords = s.words ?? {};
            } catch (e) {}
            saveTimer.stop();
        }
    }

    // dicionário carregado só na primeira vez que o teclado abre
    FileView {
        path: root.open || root.dictLoaded ? Qt.resolvedUrl(`../../assets/osk/${root.lang}.json`) : ""
        onLoaded: {
            try {
                Dict.setData(JSON.parse(text()));
                root.dictLoaded = false;
                root.dictLoaded = true;
            } catch (e) {
                console.warn("osk: dicionário inválido", e);
            }
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "tecladoVirtual"
        description: "Abrir/fechar o teclado virtual"
        onPressed: root.toggle()
    }

    IpcHandler {
        target: "osk"

        function toggle(): void {
            root.toggle();
        }
        function open(): void {
            root.show(false);
        }
        function close(): void {
            root.hide();
        }
        function modo(m: string): string {
            if (["sempre", "controle", "nunca"].includes(m))
                root.mode = m;
            return root.mode;
        }
        function estado(): string {
            return JSON.stringify({
                aberto: root.open,
                campo: root.fieldActive,
                modo: root.mode,
                daemon: root.daemonOk,
                erro: root.daemonError,
                palavra: root.currentWord,
                sugestoes: root.suggestions
            });
        }
        // teste: osk digitar "nao" (como se as teclas fossem apertadas)
        function digitar(t: string): void {
            for (const c of t)
                root.press(c === " " ? { t: "space" } : "´~^`".includes(c) ? { t: "dead", c: c } : { t: "char", c: c });
        }
        // teste sem controle: osk pad A
        function pad(b: string): void {
            root.handle({ ev: "pad", b: b, v: 1 });
            root.handle({ ev: "pad", b: b, v: 0 });
        }
    }
}
