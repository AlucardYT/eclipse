pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia
import Caelestia.Config
import Caelestia.Images

QtObject {
    id: root

    property var items: []

    // Em $XDG_RUNTIME_DIR (0700): em /tmp outros usuários liam as imagens copiadas
    readonly property string imageCacheDir: `${Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"}/caelestia-clipboard`
    // Muda quando o lote de imagens termina de decodificar (os itens recarregam a prévia)
    property int imagesRev: 0

    // Um processo só por abertura: decodifica o que falta e apaga o que saiu do histórico
    // (o diretório é tmpfs, então imagem esquecida ali ocupa RAM até reiniciar)
    property Process decoder: Process {
        onExited: root.imagesRev++
    }

    property Process fetcher: Process {
        running: false
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const result = [];
                const lines = text.trim().split("\n");

                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i];
                    if (!line)
                        continue;

                    const match = line.match(/^(\d+)\t(.+)/);
                    if (!match)
                        continue;

                    result.push({
                        id: parseInt(match[1]),
                        preview: match[2],
                        // imagens de 1 MiB+ vêm como "MiB" e não eram reconhecidas (aparecia o texto)
                        isImage: /^\[\[ binary data [\d.]+ (?:B|KiB|MiB|GiB) (?:png|jpe?g|webp|bmp|gif) \d+x\d+ \]\]/.test(match[2])
                    });
                }

                root.items = result;
                preloadImages();
            }
        }
    }

    function reload(): void {
        fetcher.running = true;
    }

    function preloadImages(): void {
        const ids = items.filter(i => i.isImage && i.id).map(i => String(i.id));
        decoder.exec(["sh", "-c", 'd=$1; shift; mkdir -p "$d" && chmod 700 "$d" || exit 1
for f in "$d"/*.png; do
    [ -e "$f" ] || continue
    id=${f##*/}; id=${id%.png}
    case " $* " in *" $id "*) ;; *) rm -f -- "$f" ;; esac
done
for id; do
    [ -s "$d/$id.png" ] || cliphist decode "$id" > "$d/$id.png" 2>/dev/null
done', "sh", imageCacheDir, ...ids]);
    }

    function getSortedItems(): var {
        if (!items.length)
            return [];
        const favClips = new Set((GlobalConfig.launcher.favouriteClips || []).map(String));
        const favs = [];
        const rest = [];
        for (const item of items) {
            if (favClips.has(String(item.id))) {
                favs.push(item);
            } else {
                rest.push(item);
            }
        }
        return [...favs, ...rest];
    }

    function getImagePath(clipId: int): string {
        return imageCacheDir + "/" + clipId + ".png";
    }
}
