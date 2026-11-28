#!/usr/bin/env python3
"""Fetch animado: planeta com anéis, lua e estrelas + painel de sistema,
tudo com as cores do wallpaper (scheme.json do Eclipse).

Uso:
  planet.py           desenha e continua animando em segundo plano enquanto
                      você digita (o fish para a animação ao rodar um comando)
  planet.py --once    desenha um quadro só e sai
  planet.py --stop    para a animação deste shell

As cores são relidas do scheme.json quando o wallpaper muda.
"""
import fcntl
import json
import math
import os
import random
import re
import select
import shutil
import signal
import struct
import subprocess
import sys
import termios
import time
import tty
import unicodedata

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import termpal  # noqa: E402  (cores do tema como índices da paleta do terminal)

HERE = os.path.dirname(os.path.abspath(__file__))
# o mais novo entre o do Eclipse e o do ii (ii-cores-para-apps grava em caelestia/)
_cands = [os.path.expanduser(p) for p in ("~/.local/state/caelestia/scheme.json", "~/.local/state/eclipse/scheme.json")]
_cands = [p for p in _cands if os.path.exists(p)]
SCHEME = max(_cands, key=os.path.getmtime) if _cands else os.path.expanduser("~/.local/state/eclipse/scheme.json")
II_COLORS = os.path.expanduser("~/.local/state/quickshell/user/generated/colors.json")
if not os.path.exists(SCHEME) and os.path.exists(II_COLORS):
    SCHEME = II_COLORS  # shell ii (end-4): mesmas chaves material, em snake_case
INFO_CFG = os.path.join(HERE, "planet-info.jsonc")
RUNDIR = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "planet-fetch")
# prévia da roleta de wallpapers (termcores.py preview): vale enquanto existir
PREVIEW = os.path.join(RUNDIR, "preview.json")

W, H = 38, 16            # logo em células (cada célula = 2 "pixels" verticais)
FPS = 15
GAP = 6
INFO_MAX, INFO_MIN = 54, 34

PX_H = H * 2
CX, CY = W / 2 - 0.5, PX_H / 2 - 0.5
R = 8.4
RING_IN, RING_OUT = 11.2, 16.2
RING_SQUASH = 0.28
TILT = math.radians(-14)
COS_T, SIN_T = math.cos(TILT), math.sin(TILT)
_L = (-0.55, -0.45, 0.70)
_n = math.sqrt(sum(c * c for c in _L))
LIGHT = tuple(c / _n for c in _L)

ANSI_RE = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]")


# ───────────────────────── cores ─────────────────────────

def mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def scale(c, k):
    return tuple(min(255, max(0, v * k)) for v in c)


def fg(c):
    return "\x1b[38;2;%d;%d;%dm" % tuple(int(v) for v in c)


def ix(role):
    """Cor de um papel do tema pelo índice da paleta (muda ao vivo com o tema)."""
    return "\x1b[38;5;%dm" % termpal.ROLES[role][0]


class Quant:
    """Troca RGB pela receita indexada mais próxima (quadro congelado)."""

    def __init__(self, P):
        self.rec = termpal.receitas(P.roles)
        self.cache = {}

    def __call__(self, c):
        k = tuple(int(v) for v in c)
        i = self.cache.get(k)
        if i is None:
            i = min(self.rec, key=lambda r: sum((r[1][j] - k[j]) ** 2 for j in range(3)))[0]
            self.cache[k] = i
        return i


class Palette:
    DEFAULT = {
        "primary": "c7c7c7", "primaryContainer": "474747", "primaryFixed": "e2e2e2",
        "secondary": "9e9e9e", "tertiary": "fbf9f4", "onSurface": "e6e6e6",
        "onSurfaceVariant": "ababab", "outline": "757575", "outlineVariant": "484848",
        "error": "d98883",
        **{f"term{i}": "808080" for i in range(16)},
    }

    def __init__(self):
        self.mtime = None
        self.load()

    def load(self):
        c = dict(self.DEFAULT)
        self.mode = "dark"
        try:
            self.mtime = self.stamp()
            src = PREVIEW if os.path.exists(PREVIEW) else SCHEME
            with open(src) as f:
                d = json.load(f)
            self.mode = d.get("mode", "dark")
            if "colours" in d:
                c.update(d["colours"])
            else:
                c.update({k.split("_")[0] + "".join(w.title() for w in k.split("_")[1:]): v
                          for k, v in d.items() if isinstance(v, str)})
        except (OSError, ValueError):
            pass

        def h(k):
            v = c.get(k, self.DEFAULT.get(k, "808080")).lstrip("#")
            return tuple(int(v[i:i + 2], 16) for i in (0, 2, 4))

        self.deep = h("primaryContainer")
        self.base = h("primary")
        self.light = h("primaryFixed")
        self.accent = h("tertiary")
        self.spot = h("secondary")
        self.text = h("onSurface")
        self.muted = h("onSurfaceVariant")
        self.border = h("outline")
        self.faint = h("outlineVariant")
        self.error = h("error")
        self.terms = [h(f"term{i}") for i in range(8)]
        self.c = c
        self.roles = {r: getattr(self, r) for r in termpal.ROLES}

    def osc(self):
        """Define no terminal as entradas da paleta reservadas (termpal)."""
        try:
            return termpal.osc({"colours": {k: v for k, v in self.c.items() if isinstance(v, str)},
                                "mode": self.mode})
        except Exception:
            return ""

    @staticmethod
    def stamp():
        try:
            pv = os.stat(PREVIEW).st_mtime_ns
        except OSError:
            pv = None
        return (os.stat(SCHEME).st_mtime_ns, pv)

    def changed(self):
        try:
            return self.stamp() != self.mtime
        except OSError:
            return False


# ───────────────────────── planeta ─────────────────────────

def planet_color(P, dx, dy, t):
    if dx * dx + dy * dy > R * R:
        return None
    nx, ny = dx / R, dy / R
    nz = math.sqrt(max(0.0, 1 - nx * nx - ny * ny))
    lat = math.asin(max(-1.0, min(1.0, ny)))
    lon = math.atan2(nx, nz) + t * 0.9
    band = math.sin(lat * 7 + 0.9 * math.sin(lon * 2 + lat * 3))
    if band < 0:
        base = mix(P.deep, P.base, band + 1)
    else:
        base = mix(P.base, P.accent, band * 0.8)
    slon = math.atan2(math.sin(lon - 1.0), math.cos(lon - 1.0))
    if abs(lat - 0.35) < 0.18 and abs(slon) < 0.45 and nz > 0.1:
        base = mix(base, P.spot, 0.75)
    lam = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
    col = scale(base, 0.18 + 0.95 * max(0.0, lam))
    return mix(col, P.light, (1 - nz) ** 3 * 0.35)


def ring_color(P, dx, dy):
    u = dx * COS_T + dy * SIN_T
    v = -dx * SIN_T + dy * COS_T
    rr = math.sqrt(u * u + (v / RING_SQUASH) ** 2)
    if not (RING_IN <= rr <= RING_OUT):
        return None, False
    k = (rr - RING_IN) / (RING_OUT - RING_IN)
    if 0.55 < k < 0.62:  # divisão de Cassini
        return None, False
    stripe = 0.85 + 0.15 * math.sin(k * 22)
    return scale(mix(P.light, P.base, k), stripe), v > 0


def moon_pos(t):
    a = t * 1.3
    return math.cos(a) * 15.5, math.sin(a) * 5.0 - 3.0, math.sin(a) > 0


def pixels(P, t):
    px = [[None] * W for _ in range(PX_H)]
    mx, my, mfront = moon_pos(t)
    moon = mix(P.text, P.accent, 0.5)
    for y in range(PX_H):
        dy = y - CY
        for x in range(W):
            dx = x - CX
            rc, front = ring_color(P, dx, dy)
            pc = planet_color(P, dx, dy, t)
            col = None
            if rc and front:
                col = rc
            elif pc:
                col = pc
            elif rc:
                col = scale(rc, 0.7)
            mdx, mdy = dx - mx, dy - my
            if mdx * mdx + mdy * mdy <= 2.2 and (mfront or pc is None):
                col = scale(moon, 0.5 + 0.5 * max(0.0, -mdx * 0.5 - mdy * 0.5 + 0.6))
            px[y][x] = col
    return px


_rnd = random.Random(7)
STARS = {(_rnd.randrange(W), _rnd.randrange(H)): (_rnd.uniform(0, math.tau), _rnd.uniform(1.5, 4.0))
         for _ in range(26)}
STAR_CHARS = [" ", "·", "·", "+", "*", "✦"]


def render_logo(P, t, q=None):
    px = pixels(P, t)
    shoot = None
    cycle = t % 7.0
    if cycle < 0.9:
        k = cycle / 0.9
        shoot = (int(2 + k * 14), int(1 + k * 4))
    lines = []
    for row in range(H):
        out, last = [], None
        for x in range(W):
            top, bot = px[row * 2][x], px[row * 2 + 1][x]
            if top is None and bot is None:
                ch, c = " ", None
                if shoot and (x, row) == shoot:
                    ch, c = "✦", P.text
                elif shoot and (x, row) in ((shoot[0] - 1, shoot[1]), (shoot[0] - 2, shoot[1] - 1)):
                    ch, c = "·", P.muted
                elif (x, row) in STARS:
                    ph, sp = STARS[(x, row)]
                    b = (math.sin(t * sp + ph) + 1) / 2
                    ch = STAR_CHARS[min(len(STAR_CHARS) - 1, int(b * len(STAR_CHARS)))]
                    c = scale(P.text, 0.35 + 0.65 * b)
                seq = "\x1b[0m" if c is None else "\x1b[0m" + (fg(c) if q is None else "\x1b[38;5;%dm" % q(c))
            elif top is not None and bot is not None:
                ch = "▀"
                if q is None:
                    seq = "\x1b[0;38;2;%d;%d;%d;48;2;%d;%d;%dm" % tuple(int(v) for v in (*top, *bot))
                else:
                    seq = "\x1b[0;38;5;%d;48;5;%dm" % (q(top), q(bot))
            elif top is not None:
                ch, seq = "▀", "\x1b[0m" + (fg(top) if q is None else "\x1b[38;5;%dm" % q(top))
            else:
                ch, seq = "▄", "\x1b[0m" + (fg(bot) if q is None else "\x1b[38;5;%dm" % q(bot))
            if seq != last:
                out.append(seq)
                last = seq
            out.append(ch)
        out.append("\x1b[0m")
        lines.append("".join(out))
    return lines


# ───────────────────────── painel de info ─────────────────────────

def vis_len(s):
    s = ANSI_RE.sub("", s)
    return sum(2 if unicodedata.east_asian_width(ch) in "WF" else 1 for ch in s)


def cut(s, n):
    if vis_len(s) <= n:
        return s
    out = ""
    for ch in s:
        if vis_len(out + ch) > n - 1:
            break
        out += ch
    return out + "…"


def gib(b):
    return b / 1024 ** 3


def fetch_info():
    # o fish passa o JSON em $PLANET_INFO: rodando o fastfetch direto do shell,
    # ele detecta shell/terminal certo (aqui o pai seria o python)
    try:
        raw = os.environ.get("PLANET_INFO")
        if not raw:
            raw = subprocess.run(["fastfetch", "-c", INFO_CFG, "--format", "json"],
                                 capture_output=True, text=True, timeout=10).stdout
        mods = json.loads(raw)
    except Exception:
        return None
    r = {m["type"]: m.get("result") for m in mods if m.get("result") is not None}

    def ver(d, name="prettyName"):
        return " ".join(x for x in (d.get(name, ""), d.get("version", "")) if x)

    sections = []
    sysl = []
    if "OS" in r:
        arch = r.get("Kernel", {}).get("architecture", "")
        sysl.append(("\uf303", "os", f"{r['OS'].get('prettyName', '')} {arch}".strip(), None))
    if "Kernel" in r:
        sysl.append(("\uf013", "kernel", r["Kernel"].get("release", ""), None))
    if "Uptime" in r:
        m = int(r["Uptime"].get("uptime", 0) // 60000)
        d, h, mi = m // 1440, m // 60 % 24, m % 60
        up = " ".join(f"{v}{u}" for v, u in ((d, "d"), (h, "h"), (mi, "m")) if v) or "0m"
        sysl.append(("\U000f0150", "uptime", up, None))
    if "Packages" in r:
        p = r["Packages"]
        groups = {}
        for k, v in p.items():
            if k == "all" or not isinstance(v, int) or v <= 0:
                continue
            name = re.sub(r"(System|User)$", "", k)
            groups[name] = groups.get(name, 0) + v
        txt = " · ".join(f"{v} {k}" for k, v in sorted(groups.items(), key=lambda kv: -kv[1]))
        sysl.append(("\U000f03d6", "pkgs", txt or str(p.get("all", "")), None))
    sections.append(("system", sysl))

    desk = []
    if "DE" in r:
        desk.append(("\uf2d0", "de", ver(r["DE"]), None))
    if "WM" in r:
        w = r["WM"]
        proto = f" ({w['protocolName']})" if w.get("protocolName") else ""
        desk.append(("\uf2d0", "wm", ver(w) + proto, None))
    if "Terminal" in r:
        desk.append(("\uf120", "term", ver(r["Terminal"]), None))
    if "Shell" in r:
        desk.append(("\uf489", "shell", ver(r["Shell"]), None))
    sections.append(("desktop", desk))

    hw = []
    if "CPU" in r:
        c = r["CPU"]
        cores = c.get("cores", {}).get("physical")
        hw.append(("\uf4bc", "cpu", c.get("cpu", "") + (f" ({cores})" if cores else ""), None))
    if "GPU" in r:
        hw.append(("\U000f08ae", "gpu", ", ".join(g.get("name", "") for g in r["GPU"]), None))
    if "Memory" in r:
        m = r["Memory"]
        tot, used = m.get("total") or 1, m.get("used") or 0
        hw.append(("\U000f035b", "mem", f"{gib(used):.1f} / {gib(tot):.1f} GiB", used / tot))
    if "Disk" in r and r["Disk"]:
        dk = r["Disk"][0]["bytes"]
        tot, used = dk.get("total") or 1, dk.get("used") or 0
        hw.append(("\U000f02ca", "disk", f"{gib(used):.0f} / {gib(tot):.0f} GiB", used / tot))
    sections.append(("hardware", hw))
    return sections


def render_info(P, sections, iw):
    """Caixa com bordas arredondadas; `iw` = largura interna visível."""
    # índices da paleta: o painel muda de cor junto com o tema mesmo parado
    B, M, T, A, F = ix("border"), ix("muted"), ix("text"), ix("accent"), ix("faint")
    HB = ix("base")
    RST = "\x1b[0m"

    def header(left, right, title):
        lab = f" ✦ {title} "
        fill = iw - 1 - vis_len(lab)
        return f"{B}{left}─{A}\x1b[1m{lab}{RST}{B}{'─' * fill}{right}{RST}"

    # mini painel "eclipse shell" encaixado em cima da caixa
    tab = f" {A}✦ {T}\x1b[1meclipse{RST} {M}shell{RST} "
    tw = vis_len(tab)
    lab = f" ✦ {sections[0][0]} " if sections else ""
    # a aba fica à direita, para o título "system" alinhar com os demais
    fill = iw - 4 - vis_len(lab) - tw
    merged = fill >= 1
    lines = []
    if merged:
        indent = " " * (2 + vis_len(lab) + fill)
        lines.append(f"{indent}{B}╭{'─' * tw}╮{RST}")
        lines.append(f"{indent}{B}│{RST}{tab}{B}│{RST}")
        lines.append(f"{B}╭─{A}\x1b[1m{lab}{RST}{B}{'─' * fill}┴{'─' * tw}┴─╮{RST}")
    for i, (title, rows) in enumerate(sections):
        if not (i == 0 and merged):
            lines.append(header("╭" if i == 0 else "├", "╮" if i == 0 else "┤", title))
        for icon, key, val, frac in rows:
            pre = f" {icon}  {key:<6} ✦ "
            room = iw - vis_len(pre) - 1
            bar = ""
            if frac is not None:
                n = 8
                filled = round(frac * n)
                pc = f"{frac * 100:.0f}%"
                barc = ix("error") if frac >= 0.85 else HB
                bar_txt = "▰" * filled + "▱" * (n - filled)
                if room - vis_len(val) >= n + len(pc) + 3:
                    pad = room - vis_len(val) - n - len(pc) - 2
                    bar = " " * pad + f"{barc}{bar_txt[:filled]}{F}{bar_txt[filled:]} {M}{pc}"
                    val_s = f"{T}{val}"
                else:
                    val_s = f"{T}{cut(val + ' ' + pc, room)}"
            else:
                val_s = f"{T}{cut(val, room)}"
            body = (f" {HB}{icon}{RST}  {M}{key:<6}{RST} {A}✦{RST} {val_s}{bar}{RST}")
            pad = iw - vis_len(body)
            lines.append(f"{B}│{RST}{body}{' ' * max(0, pad)}{B}│{RST}")
    dots = " ".join("\x1b[3%dm●" % i for i in range(len(P.terms)))
    lab = f" {dots}{B} "
    fill = iw - 1 - vis_len(lab)
    lines.append(f"{B}╰─{lab}{'─' * fill}╯{RST}")
    return lines


# ───────────────────────── terminal ─────────────────────────

def term_size(fd):
    try:
        rows, cols, _, _ = struct.unpack("hhhh", fcntl.ioctl(fd, termios.TIOCGWINSZ, b"\0" * 8))
        return cols, rows
    except OSError:
        return None


def cursor_row(fd_in, fd_out):
    """Pergunta a linha do cursor ao terminal (ESC[6n)."""
    old = termios.tcgetattr(fd_in)
    try:
        tty.setraw(fd_in)
        os.write(fd_out, b"\x1b[6n")
        buf, end = b"", time.monotonic() + 0.5
        while time.monotonic() < end:
            r, _, _ = select.select([fd_in], [], [], end - time.monotonic())
            if not r:
                break
            buf += os.read(fd_in, 64)
            m = re.search(rb"\x1b\[(\d+);(\d+)R", buf)
            if m:
                return int(m.group(1))
    finally:
        termios.tcsetattr(fd_in, termios.TCSADRAIN, old)
    return None


def pidfile(owner):
    return os.path.join(RUNDIR, str(owner))


def stop(owner):
    try:
        with open(pidfile(owner)) as f:
            pid = int(f.read())
        os.kill(pid, signal.SIGTERM)
        for _ in range(200):
            os.kill(pid, 0)
            time.sleep(0.005)
    except (OSError, ValueError):
        pass
    try:
        os.unlink(pidfile(owner))
    except OSError:
        pass


def compose(P, sections, iw, t, show_logo=True, q=None):
    info = render_info(P, sections, iw)
    logo = render_logo(P, t, q) if show_logo else []
    rows = max(len(logo), len(info))
    lo, io = (rows - len(logo)) // 2, (rows - len(info)) // 2
    out = []
    for r in range(rows):
        left = logo[r - lo] if 0 <= r - lo < len(logo) else " " * W
        right = info[r - io] if 0 <= r - io < len(info) else ""
        out.append((left + " " * GAP if show_logo else "") + right)
    return out


def animate(fd, owner, top, size, P, sections, iw, t0):
    """Processo em segundo plano: redesenha o bloco no lugar sem tocar no prompt."""
    def draw(lines):
        buf = ["\x1b7\x1b[?25l"]
        for i, l in enumerate(lines):
            buf.append(f"\x1b[{top + i};1H{l}\x1b[K")
        buf.append("\x1b8\x1b[?25h")
        os.write(fd, "".join(buf).encode())

    def congelar(*_):
        # o fish parou a animação (vai rodar um comando): último quadro só com cores
        # indexadas, para o planeta parado seguir as trocas de tema
        try:
            draw(compose(P, sections, iw, time.monotonic() - t0, q=Quant(P)))
        except Exception:
            pass
        os._exit(0)

    signal.signal(signal.SIGTERM, congelar)
    signal.signal(signal.SIGINT, signal.SIG_IGN)
    signal.signal(signal.SIGHUP, lambda *_: os._exit(0))
    while True:
        time.sleep(1 / FPS)
        try:
            os.kill(owner, 0)
        except OSError:
            break
        cur = term_size(fd)
        if cur is None or cur[0] < size[0] or cur[1] < size[1]:
            break  # terminal encolheu: posições não são mais confiáveis
        if P.changed():
            P.load()
        try:
            draw(compose(P, sections, iw, time.monotonic() - t0))
        except OSError:
            break
    os._exit(0)


def main():
    args = sys.argv[1:]
    owner = os.getppid()
    if "--stop" in args:
        stop(owner)
        return
    once = "--once" in args

    if not sys.stdout.isatty():
        os.execvp("fastfetch", ["fastfetch"])

    P = Palette()
    sections = fetch_info()
    if sections is None:
        os.execvp("fastfetch", ["fastfetch"])

    cols, rows = shutil.get_terminal_size((100, 24))
    iw = min(INFO_MAX, cols - W - GAP - 3)
    show_logo = iw >= INFO_MIN
    if not show_logo:
        iw = max(20, min(INFO_MAX, cols - 3))
        once = True

    t0 = time.monotonic()
    lines = compose(P, sections, iw, 0.0, show_logo,
                    q=Quant(P) if once or not sys.stdin.isatty() else None)
    sys.stdout.write(P.osc() + "\n".join(lines) + "\n")
    sys.stdout.flush()

    if once or not sys.stdin.isatty():
        return
    stop(owner)
    fd_out = sys.stdout.fileno()
    row = cursor_row(sys.stdin.fileno(), fd_out)
    if row is None:
        return
    top = row - len(lines)
    if top < 1:
        return

    fd = os.dup(fd_out)
    rd, wr = os.pipe()
    child = os.fork()
    if child:
        # espera o pidfile existir, para o fish conseguir parar a animação
        os.close(wr)
        os.close(fd)
        select.select([rd], [], [], 1.0)
        os.close(rd)
        os.waitpid(child, 0)
        return
    os.close(rd)
    os.setsid()
    if os.fork():
        os._exit(0)
    devnull = os.open(os.devnull, os.O_RDWR)
    for f in (0, 1):
        os.dup2(devnull, f)
    log = os.environ.get("PLANET_LOG")
    os.dup2(os.open(log, os.O_WRONLY | os.O_CREAT | os.O_APPEND) if log else devnull, 2)
    os.makedirs(RUNDIR, exist_ok=True)
    with open(pidfile(owner), "w") as f:
        f.write(str(os.getpid()))
    os.write(wr, b"1")
    os.close(wr)
    animate(fd, owner, top, term_size(fd) or (cols, rows), P, sections, iw, t0)


if __name__ == "__main__":
    main()
