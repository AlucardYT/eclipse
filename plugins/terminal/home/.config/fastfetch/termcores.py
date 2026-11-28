#!/usr/bin/env python3
"""Manda as cores de um tema para todos os terminais abertos (OSC por /dev/pts).

  termcores.py preview '<json do scheme>'   prévia (roleta de wallpapers)
  termcores.py restaurar                    volta ao tema aplicado (sequences.txt)

A prévia também vira $XDG_RUNTIME_DIR/planet-fetch/preview.json, que o planeta
animado (planet.py) usa no lugar do scheme.json enquanto existir.
"""
import json, os, sys, time
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import termpal  # noqa: E402

RUN = Path(os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")) / "planet-fetch"
PREVIEW = RUN / "preview.json"
GEN = RUN / "termcores.gen"
SEQ = Path.home() / ".local/state/eclipse/sequences.txt"


def seq_de(scheme):
    c = scheme["colours"]

    def osc(cor, *i):
        cor = cor.lstrip("#")
        return f"\x1b]{';'.join(map(str, i))};rgb:{cor[0:2]}/{cor[2:4]}/{cor[4:6]}\x1b\\"

    t = (osc(c["onSurface"], 10) + osc(c["surface"], 11) + osc(c["secondary"], 12) + osc(c["secondary"], 17)
         + "".join(osc(c[f"term{i}"], 4, i) for i in range(16))
         + osc(c["primary"], 4, 16) + osc(c["secondary"], 4, 17) + osc(c["tertiary"], 4, 18))
    try:
        t += termpal.osc(scheme)
    except Exception as e:
        print("termpal:", e, file=sys.stderr)
    return t


def enviar(texto):
    seq = texto.encode()
    for pt in Path("/dev/pts").iterdir():
        if pt.name.isdigit():
            try:
                fd = os.open(pt, os.O_WRONLY | os.O_NONBLOCK | os.O_NOCTTY)
                try:
                    os.write(fd, seq)
                finally:
                    os.close(fd)
            except OSError:
                pass


def gen(novo=False):
    RUN.mkdir(parents=True, exist_ok=True)
    if novo:
        g = str(time.time_ns())
        GEN.write_text(g)
        return g
    try:
        return GEN.read_text()
    except OSError:
        return ""


def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "preview":
        scheme = json.loads(sys.argv[2])
        gen(novo=True)
        tmp = PREVIEW.with_suffix(".tmp")
        tmp.write_text(json.dumps(scheme))
        tmp.replace(PREVIEW)
        enviar(seq_de(scheme))
    elif cmd == "restaurar":
        g = gen()
        # dá tempo de um "aplicar" gravar o tema novo (hook foot) antes de voltar;
        # se outra prévia começou nesse meio-tempo, não mexe
        time.sleep(float(sys.argv[2]) if len(sys.argv) > 2 else 1.5)
        if gen() != g:
            return
        PREVIEW.unlink(missing_ok=True)
        if SEQ.exists():
            enviar(SEQ.read_text())
    else:
        print(__doc__)
        sys.exit(1)


if __name__ == "__main__":
    main()
