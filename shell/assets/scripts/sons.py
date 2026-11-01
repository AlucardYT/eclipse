#!/usr/bin/env python3
"""Temas de som do Eclipse.
  sons.py listar                    -> JSON [{id, nome, local}]
  sons.py resolver <tema>           -> JSON {evento: arquivo}
  sons.py aplicar <tema>            -> define o tema no GTK/gsettings (apps)
  sons.py gerar <estilo> [--tom N --eco X --cauda X --volume X --ritmo X]
        estilos: feltro | gota | brisa  -> ~/.local/share/sounds/calmo-<estilo>
"""
import json, os, pathlib, re, subprocess, sys, wave

SR = 48000
BASE = pathlib.Path.home() / ".local/share/sounds"
DIRS = [BASE, pathlib.Path("/usr/share/sounds")]
P = {"tom": -7, "eco": 0.4, "cauda": 0.6, "volume": 1.0, "ritmo": 1.0}
EVENTOS = {
    "message-new-instant": ["message-new-instant", "message"],
    "dialog-information": ["dialog-information"],
    "dialog-warning": ["dialog-warning"],
    "dialog-error": ["dialog-error"],
    "audio-volume-change": ["audio-volume-change"],
    "screen-capture": ["screen-capture", "camera-shutter"],
    "power-plug": ["power-plug"],
    "battery-low": ["battery-low", "battery-caution"],
    "desktop-screen-lock": ["desktop-screen-lock"],
    "desktop-login": ["desktop-login", "service-login"],
    "screen-record-start": ["screen-record-start"],
    "screen-record-stop": ["screen-record-stop"],
    "device-added": ["device-added"],
    "device-removed": ["device-removed"],
    "complete": ["complete", "completion-success"],
    "trash-empty": ["trash-empty"],
}

def achar_tema(tema):
    for d in DIRS:
        if (d / tema / "index.theme").is_file():
            return d / tema
    return None

def listar():
    vistos, out = set(), []
    for d in DIRS:
        if not d.is_dir():
            continue
        for t in sorted(d.iterdir(), key=lambda p: p.name.lower()):
            idx = t / "index.theme"
            if t.name in vistos or not idx.is_file():
                continue
            vistos.add(t.name)
            nome = t.name
            m = re.search(r"^Name=(.+)$", idx.read_text(errors="ignore"), re.M)
            if m:
                nome = m.group(1).strip()
            out.append({"id": t.name, "nome": nome, "local": str(d) == str(BASE)})
    print(json.dumps(out))

def resolver(tema):
    raiz = achar_tema(tema); res = {}
    if raiz:
        arquivos = {}
        for f in raiz.rglob("*"):
            if f.suffix in (".oga", ".ogg", ".wav") and f.stem not in arquivos:
                arquivos[f.stem] = str(f)
        for ev, nomes in EVENTOS.items():
            for n in nomes:
                if n in arquivos:
                    res[ev] = arquivos[n]; break
    print(json.dumps(res))

def aplicar(tema):
    subprocess.run(["gsettings", "set", "org.gnome.desktop.sound", "theme-name", tema or "freedesktop"],
                   stderr=subprocess.DEVNULL)
    for v in ("gtk-3.0", "gtk-4.0"):
        ini = pathlib.Path.home() / ".config" / v / "settings.ini"
        txt = ini.read_text() if ini.exists() else "[Settings]\n"
        linha = f"gtk-sound-theme-name={tema or 'freedesktop'}"
        if re.search(r"^gtk-sound-theme-name=.*$", txt, re.M):
            txt = re.sub(r"^gtk-sound-theme-name=.*$", linha, txt, flags=re.M)
        else:
            txt = txt.replace("[Settings]", "[Settings]\n" + linha, 1)
        ini.parent.mkdir(parents=True, exist_ok=True); ini.write_text(txt)

try:
    import numpy as np
except ImportError:
    np = None
rng = np.random.default_rng(3) if np is not None else None

def nota(n): return 440.0 * 2 ** ((n + P['tom'] - 69) / 12)

def env(t, ataque, tau):
    a = np.clip(t / ataque, 0, 1)
    return (0.5 - 0.5 * np.cos(np.pi * a)) * np.exp(-np.maximum(t - ataque, 0) / tau)

def passa_baixa(x, corte):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(X / np.sqrt(1 + (f / corte) ** 4), len(x))

# ---------- timbres ----------
def feltro(f, dur=1.4, forca=1.0):
    """piano abafado / kalimba macia"""
    t = np.arange(int(SR * dur)) / SR
    s = np.sin(2 * np.pi * f * t) * env(t, 0.012, 0.45)
    s += 0.18 * np.sin(2 * np.pi * f * 2 * t) * env(t, 0.008, 0.18)
    s += 0.05 * np.sin(2 * np.pi * f * 3 * t) * env(t, 0.006, 0.08)
    return passa_baixa(s, 2200) * forca

def gota(f, dur=0.9, forca=1.0):
    """gota d'água: seno com glissando curto pra cima, bem redondo"""
    t = np.arange(int(SR * dur)) / SR
    glide = f * (0.82 + 0.18 * (1 - np.exp(-t / 0.018)))
    fase = 2 * np.pi * np.cumsum(glide) / SR
    s = np.sin(fase) * env(t, 0.006, 0.16)
    return passa_baixa(s, 1800) * forca

def brisa(f, dur=2.0, forca=1.0):
    """pad aéreo: ataque lento, leve sopro de ar"""
    t = np.arange(int(SR * dur)) / SR
    vib = 1 + 0.002 * np.sin(2 * np.pi * 4.5 * t)
    fase = 2 * np.pi * np.cumsum(f * vib) / SR
    s = np.sin(fase) * env(t, 0.07, 0.55)
    s += 0.12 * np.sin(2 * fase) * env(t, 0.09, 0.35)
    ar = passa_baixa(rng.standard_normal(len(t)), f * 1.5) * env(t, 0.05, 0.25)
    s += 0.25 * ar / (np.abs(ar).max() + 1e-9)
    return passa_baixa(s, 2600) * forca

TIMBRES = {"feltro": feltro, "gota": gota, "brisa": brisa}

# ---------- montagem ----------
def colar(partes):
    fim = max(i + len(s) / SR for i, s in partes)
    out = np.zeros(int(SR * fim) + 1)
    for ini, s in partes:
        k = int(SR * ini); out[k:k + len(s)] += s
    return out

def reverb(x, tempo, mix):
    n = int(SR * tempo); t = np.arange(n) / SR
    ir = rng.standard_normal((2, n)) * np.exp(-t * (5 / tempo))
    ir = np.array([passa_baixa(c, 3500) for c in ir]); ir[:, :int(SR * 0.02)] = 0
    tam = len(x) + n; L = 1 << (tam - 1).bit_length()
    X = np.fft.rfft(x, L)
    wet = np.array([np.fft.irfft(X * np.fft.rfft(c, L), L)[:tam] for c in ir])
    wet *= np.abs(x).max() / (np.abs(wet).max() + 1e-9)
    seco = np.pad(x, (0, n))
    return np.array([seco, seco]) * (1 - mix) + wet * mix

def salvar(out, nome, mono, vol=0.32, rev=0.3, rev_t=1.6):
    st = reverb(mono, max(rev_t * P['cauda'], 0.05), rev * P['eco'])
    nivel = np.abs(st).max(axis=0)
    fim = np.nonzero(nivel > nivel.max() * 0.003)[0][-1] + 1
    st = st[:, :fim]; fade = min(int(SR * 0.15), fim)
    st[:, -fade:] *= np.linspace(1, 0, fade) ** 2
    st = st / np.abs(st).max() * min(vol * P['volume'], 0.98)
    wav = out / f"{nome}.wav"
    with wave.open(str(wav), "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((st.T * 32767).astype(np.int16).tobytes())
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(wav), "-c:a", "libvorbis", "-q:a", "6",
                    str(out / f"{nome}.oga")], check=True)
    wav.unlink()

def gerar(estilo):
    T = TIMBRES[estilo]
    out = BASE / f"calmo-{estilo}" / "stereo"; out.mkdir(parents=True, exist_ok=True)
    for f in out.glob("*.oga"): f.unlink()
    # pentatônica de Ré maior (transposta por TRANSPOR), região média (nada agudo)
    D5, E5, Fs5, A5, B5, D6, A4, Fs4 = (nota(n) for n in (74, 76, 78, 81, 83, 86, 69, 66))
    gap = (0.14 if estilo != "brisa" else 0.2) * P["ritmo"]

    s = colar([(0, T(Fs5, forca=0.8)), (gap, T(A5))]); salvar(out, "message-new-instant", s); salvar(out, "message", s)
    salvar(out, "message-new-email", colar([(0, T(A5, forca=.7)), (gap, T(Fs5, forca=.8)), (gap * 2, T(D5))]))
    salvar(out, "dialog-information", T(A5), vol=0.28)
    salvar(out, "dialog-warning", colar([(0, T(B5, forca=.8)), (gap * 1.3, T(Fs5))]))
    salvar(out, "dialog-error", colar([(0, T(Fs4, forca=.9)), (gap * 1.3, T(nota(62)))]), vol=0.34)
    salvar(out, "audio-volume-change", gota(D6, dur=0.25), vol=0.18, rev=0.12, rev_t=0.5)
    salvar(out, "device-added", colar([(i * gap * .8, T(f, forca=.8)) for i, f in enumerate((D5, Fs5, A5))]))
    salvar(out, "device-removed", colar([(i * gap * .8, T(f, forca=.8)) for i, f in enumerate((A5, Fs5, D5))]))
    s = colar([(i * gap * .7, T(f, forca=.7)) for i, f in enumerate((D5, Fs5, A5, D6))])
    salvar(out, "complete", s); salvar(out, "completion-success", s)
    s = colar([(0, gota(B5, dur=.4, forca=.6)), (0.07, gota(E5, dur=.5, forca=.5))])
    salvar(out, "screen-capture", s, vol=0.24, rev=0.2); salvar(out, "camera-shutter", s, vol=0.24, rev=0.2)
    salvar(out, "trash-empty", colar([(i * 0.06, gota(f, dur=.4, forca=.6)) for i, f in enumerate((A5, Fs5, D5))]), vol=0.22)
    salvar(out, "power-plug", colar([(0, T(D5)), (gap, T(A5))]))
    salvar(out, "power-unplug", colar([(0, T(A5)), (gap, T(D5))]))
    s = colar([(0, T(E5)), (gap * 2, T(E5, forca=.7))]); salvar(out, "battery-low", s); salvar(out, "battery-caution", s)
    salvar(out, "desktop-screen-lock", T(A4), vol=0.26)
    s = colar([(i * 0.12, T(f, forca=.6)) for i, f in enumerate((D5, A5, Fs5, B5, D6))])
    salvar(out, "desktop-login", s, rev=0.4, rev_t=2.2); salvar(out, "service-login", s, rev=0.4, rev_t=2.2)
    salvar(out, "desktop-logout", colar([(i * 0.12, T(f, forca=.6)) for i, f in enumerate((D6, B5, Fs5, A5, D5))]), rev=0.4, rev_t=2.2)
    salvar(out, "screen-record-start", colar([(0, gota(D5, dur=.5, forca=.8)), (gap * .6, gota(A5, dur=.5))]), vol=0.24)
    salvar(out, "screen-record-stop", colar([(0, gota(A5, dur=.5)), (gap * .6, gota(D5, dur=.5, forca=.8))]), vol=0.24)
    salvar(out, "bell", gota(A5, dur=.5), vol=0.2, rev=0.15)
    salvar(out, "alarm-clock-elapsed", colar([(r * 1.1 + i * gap, T(f)) for r in range(3) for i, f in enumerate((D5, Fs5, A5))]))

    (out.parent / "index.theme").write_text(
        f"[Sound Theme]\nName=Calmo ({estilo})\nComment=Gerado pelo Eclipse (Nexus › Áudio › Tema de sons)\n"
        "Directories=stereo\nInherits=freedesktop\n\n[stereo]\nOutputProfile=stereo\n")
    print("ok:", out.parent)


TIMBRES_NOMES = ("feltro", "gota", "brisa")

def main():
    a = sys.argv[1:]
    if not a:
        print(__doc__); return
    cmd = a[0]
    if cmd == "listar": listar()
    elif cmd == "resolver": resolver(a[1])
    elif cmd == "aplicar": aplicar(a[1] if len(a) > 1 else "")
    elif cmd == "gerar":
        import numpy  # noqa: só pra falhar cedo com mensagem clara
        estilo = a[1] if len(a) > 1 and not a[1].startswith("--") else "gota"
        i = 1
        while i < len(a):
            if a[i].startswith("--") and a[i][2:] in P:
                P[a[i][2:]] = float(a[i + 1]); i += 2
            else:
                i += 1
        gerar(estilo)
    else:
        print(__doc__); sys.exit(1)

if __name__ == "__main__":
    main()
