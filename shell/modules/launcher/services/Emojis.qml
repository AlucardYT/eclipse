pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia
import Caelestia.Config
import qs.utils

QtObject {
    id: root

    property var items: []
    property var frequencies: ({})
    property bool _loaded: false

    property Process reader: Process {
        running: false
        // qualquer versão do Python (o caminho fixo em python3.14 quebrava na próxima atualização)
        command: ["sh", "-c", "cat /usr/lib/python3*/site-packages/caelestia/data/emojis.txt 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const result = [];
                const lines = text.trim().split("\n");

                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i];
                    if (!line)
                        continue;

                    const spaceIdx = line.indexOf(" ");
                    if (spaceIdx < 0)
                        continue;

                    result.push({
                        char: line.substring(0, spaceIdx),
                        name: line.substring(spaceIdx + 1).trim()
                    });
                }

                root.items = result;
                root._loaded = true;
            }
        }
    }

    // Frequência de uso em ~/.local/state/caelestia/emoji-frequencies.json. Antes era um
    // Process com "&&"/">" como argumentos (sem shell) e Paths sem import: nunca funcionou.
    readonly property string freqPath: `${Paths.state}/emoji-frequencies.json`

    function reload(): void {
        if (_loaded)
            return;
        reader.running = true;
        loadFrequencies();
    }

    function loadFrequencies(): void {
        try {
            frequencies = CUtils.fileExists(freqPath) ? (JSON.parse(CUtils.readFile(freqPath)) || {}) : {};
        } catch (e) {
            frequencies = {};
        }
    }

    function saveFrequencies(): void {
        CUtils.mkdirp(Paths.state);
        CUtils.writeFile(freqPath, JSON.stringify(frequencies));
    }

    function recordUsage(char: string): void {
        frequencies[char] = (frequencies[char] || 0) + 1;
        saveFrequencies();
    }

    function getSortedItems(): var {
        if (!items.length)
            return [];
        const favEmojis = GlobalConfig.launcher.favouriteEmojis || [];
        const favSet = new Set(favEmojis);
        return [...items].sort((a, b) => {
            const aIsFav = favSet.has(a.char);
            const bIsFav = favSet.has(b.char);
            if (aIsFav !== bIsFav)
                return aIsFav ? -1 : 1;
            const freqA = frequencies[a.char] || 0;
            const freqB = frequencies[b.char] || 0;
            if (freqA !== freqB)
                return freqB - freqA;
            return 0;
        });
    }
}