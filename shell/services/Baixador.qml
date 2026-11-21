pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.utils
import qs.i18n

// Baixador de vídeo/áudio com o yt-dlp (YouTube e tudo que ele suporta), usado pelo
// modo ">yt" do launcher. Fica aqui (e não no launcher) para o download seguir
// depois que o launcher fecha.
Singleton {
    id: root

    readonly property string pasta: Quickshell.env("XDG_DOWNLOAD_DIR") || `${Paths.home}/Downloads`

    readonly property var formatos: [
        { id: "mp3", nome: "MP3", tipo: "audio" },
        { id: "m4a", nome: "M4A", tipo: "audio" },
        { id: "opus", nome: "OPUS", tipo: "audio" },
        { id: "wav", nome: "WAV", tipo: "audio" },
        { id: "mp4", nome: "MP4", tipo: "video" },
        { id: "mkv", nome: "MKV", tipo: "video" },
        { id: "webm", nome: "WEBM", tipo: "video" }
    ]
    readonly property var qualidades: [
        { id: "best", nome: Tr.tr("Melhor") },
        { id: "2160", nome: "4K" },
        { id: "1440", nome: "1440p" },
        { id: "1080", nome: "1080p" },
        { id: "720", nome: "720p" },
        { id: "480", nome: "480p" },
        { id: "360", nome: "360p" }
    ]

    // Última escolha (sobrevive a reiniciar o shell)
    property alias formato: estado.formato
    property alias qualidade: estado.qualidade

    // Downloads desta sessão (mais novo primeiro)
    property list<QtObject> jobs: []
    readonly property int ativos: jobs.filter(j => j.ativo).length

    // ---------- informações do link (título/capa antes de baixar) ----------
    property string infoUrl: ""
    property bool infoCarregando: false
    property string infoErro: ""
    property var info: null

    function ehLink(texto: string): bool {
        return /^https?:\/\/\S+$/i.test(texto.trim());
    }

    function temPlaylist(url: string): bool {
        return /[?&]list=|\/playlist|\/sets\//i.test(url);
    }

    function consultar(url: string): void {
        url = url.trim();
        if (url === infoUrl)
            return;
        infoUrl = url;
        info = null;
        infoErro = "";
        infoProc.running = false;
        if (!ehLink(url)) {
            infoCarregando = false;
            return;
        }
        infoCarregando = true;
        infoProc.command = ["yt-dlp", "-J", "--no-playlist", "--no-warnings", "--skip-download", "--", url];
        infoProc.running = true;
    }

    function baixar(url: string, playlist: bool): void {
        url = url.trim();
        if (!ehLink(url))
            return;
        const f = formatos.find(x => x.id === formato) ?? formatos[0];
        const q = f.tipo === "video" ? qualidade : "";
        // o mesmo link no mesmo formato já baixando: os dois escreveriam no mesmo arquivo
        if (jobs.some(j => j.ativo && j.url === url && j.formato === f.id && j.qualidade === q))
            return;
        const titulo = info && infoUrl === url ? (info.title ?? "") : "";
        const capa = info && infoUrl === url ? (info.thumbnail ?? "") : "";
        const job = jobComp.createObject(root, {
            url,
            formato: f.id,
            tipo: f.tipo,
            qualidade: q,
            playlist,
            titulo: titulo || url,
            capa
        });
        jobs = [job].concat(Array.from(jobs));
        job.iniciar();
    }

    function limparTerminados(): void {
        const ficam = [];
        for (const j of jobs) {
            if (j.ativo)
                ficam.push(j);
            else
                j.destroy();
        }
        jobs = ficam;
    }

    function remover(job: QtObject): void {
        jobs = Array.from(jobs).filter(j => j !== job);
        job.destroy();
    }

    function comando(job: QtObject): list<string> {
        const cmd = ["yt-dlp", "--newline", "--progress", "--no-warnings",
            "--progress-template", "download:PROG %(progress._percent_str)s|%(progress._speed_str)s|%(progress._eta_str)s|%(info.title)s",
            "--progress-template", "postprocess:CONV %(progress.postprocessor)s",
            "--print", "before_dl:TITULO %(title)s",
            "--print", "after_move:ARQ %(filepath)s",
            "--embed-metadata",
            "-P", pasta];

        if (job.tipo === "audio") {
            cmd.push("-f", "ba/b", "-x", "--audio-format", job.formato === "opus" ? "opus" : job.formato, "--audio-quality", "0");
            // capa embutida (wav não aceita)
            if (job.formato !== "wav")
                cmd.push("--embed-thumbnail");
        } else {
            // -S: até a resolução escolhida, preferindo streams que já vêm no formato pedido
            const ordem = [job.qualidade && job.qualidade !== "best" ? `res:${job.qualidade}` : "res"];
            // MP4 em H.264 quando a resolução é a mesma (toca em qualquer lugar; AV1 não)
            if (job.formato === "mp4")
                ordem.push("vcodec:h264", "ext:mp4:m4a");
            else if (job.formato === "webm")
                ordem.push("ext:webm");
            cmd.push("-f", "bv*+ba/b", "--merge-output-format", job.formato, "-S", ordem.join(","));
            if (job.formato !== "webm")
                cmd.push("--embed-thumbnail");
        }

        if (job.playlist)
            cmd.push("--yes-playlist", "-o", "%(playlist_title|Playlist)s/%(playlist_index)03d - %(title)s.%(ext)s");
        else
            cmd.push("--no-playlist", "-o", "%(title)s.%(ext)s");

        cmd.push("--", job.url);
        return cmd;
    }

    PersistentProperties {
        id: estado

        property string formato: "mp3"
        property string qualidade: "best"

        reloadableId: "baixador"
    }

    Process {
        id: infoProc

        stdout: StdioCollector {
            onStreamFinished: {
                if (!text.trim())
                    return;
                try {
                    const j = JSON.parse(text);
                    root.info = {
                        title: j.title ?? "",
                        thumbnail: j.thumbnail ?? (j.thumbnails?.length ? j.thumbnails[j.thumbnails.length - 1].url : ""),
                        uploader: j.uploader ?? j.channel ?? j.extractor_key ?? "",
                        duracao: j.duration_string ? (j.duration_string.includes(":") ? j.duration_string : `0:${j.duration_string.padStart(2, "0")}`) : ""
                    };
                } catch (e) {
                    root.infoErro = Tr.tr("Não deu para ler esse link");
                }
            }
        }
        onExited: code => {
            root.infoCarregando = false;
            if (code !== 0 && !root.info)
                root.infoErro = Tr.tr("Link não suportado ou sem internet");
        }
    }

    Component {
        id: jobComp

        QtObject {
            id: job

            property string url
            property string formato
            property string tipo
            property string qualidade
            property bool playlist
            property string titulo
            property string capa
            // baixando | convertendo | pronto | erro | cancelado
            property string status: "baixando"
            property real progresso: 0
            property string velocidade: ""
            property string eta: ""
            property string arquivo: ""
            property int arquivos: 0
            property string erro: ""
            readonly property bool ativo: status === "baixando" || status === "convertendo"

            function iniciar(): void {
                proc.command = root.comando(job);
                proc.running = true;
            }

            function cancelar(): void {
                if (ativo) {
                    status = "cancelado";
                    proc.signal(15);
                }
            }

            function abrir(): void {
                if (arquivo && !playlist)
                    Quickshell.execDetached(["xdg-open", arquivo]);
                else
                    abrirPasta();
            }

            function abrirPasta(): void {
                const alvo = arquivo ? arquivo.slice(0, arquivo.lastIndexOf("/")) : root.pasta;
                Quickshell.execDetached(["xdg-open", alvo]);
            }

            function linha(l: string): void {
                if (l.startsWith("PROG ")) {
                    const p = l.slice(5).split("|");
                    const pct = parseFloat(p[0]);
                    if (!isNaN(pct))
                        progresso = pct / 100;
                    velocidade = (p[1] ?? "").trim().replace("Unknown B/s", "");
                    eta = (p[2] ?? "").trim().replace(/Unknown|NA/, "");
                    if (status === "convertendo" && pct < 100)
                        status = "baixando";
                } else if (l.startsWith("CONV ")) {
                    status = "convertendo";
                } else if (l.startsWith("TITULO ")) {
                    if (!playlist || titulo === url)
                        titulo = l.slice(7);
                } else if (l.startsWith("ARQ ")) {
                    arquivo = l.slice(4);
                    arquivos++;
                } else if (l.startsWith("ERROR:")) {
                    erro = l.slice(6).trim();
                }
            }

            readonly property Process proc: Process {
                stdout: SplitParser {
                    onRead: l => job.linha(l)
                }
                stderr: SplitParser {
                    onRead: l => job.linha(l)
                }
                onExited: code => {
                    if (job.status === "cancelado")
                        return;
                    if (code === 0) {
                        job.status = "pronto";
                        job.progresso = 1;
                        notif.command = ["notify-send", "-a", Tr.tr("Baixador"), "-i", "folder-download",
                            "-A", `abrir=${Tr.tr("Abrir")}`, "-A", `pasta=${Tr.tr("Abrir pasta")}`,
                            Tr.tr("Download concluído"), job.playlist ? Tr.tr("%1 arquivos em %2").arg(job.arquivos).arg(Paths.shortenHome(root.pasta)) : job.titulo];
                    } else {
                        job.status = "erro";
                        if (!job.erro)
                            job.erro = Tr.tr("yt-dlp saiu com erro %1").arg(code);
                        notif.command = ["notify-send", "-a", Tr.tr("Baixador"), "-i", "dialog-error",
                            Tr.tr("Download falhou"), job.erro];
                    }
                    notif.running = true;
                }
            }

            readonly property Process notif: Process {
                stdout: StdioCollector {
                    onStreamFinished: {
                        const acao = text.trim();
                        if (acao === "abrir")
                            job.abrir();
                        else if (acao === "pasta")
                            job.abrirPasta();
                    }
                }
            }
        }
    }
}
