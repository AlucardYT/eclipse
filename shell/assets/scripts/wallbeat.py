#!/usr/bin/env python3
# Analisa o grave do áudio pro "wallpaper no ritmo" (services/WallBeat.qml).
# Sem argumentos: escuta a saída padrão inteira (monitor do sink).
# Com argumentos: cada um é o object.serial de um stream (Stream/Output/Audio) e só
# o som desses apps conta. Imprime "energia batida" (~60 linhas/s): energia 0..1
# com ganho automático, batida 0/1 quando o grave sobe de repente. Em silêncio não
# imprime nada (o QML para de animar), e com o som parado acorda só 10×/s.
import ctypes
import os
import signal
import subprocess
import sys
import threading
import time

import numpy as np

RATE = 11025
HOP = RATE // 60
WIN = 512
BASS = (30, 160)
SILENCE = 0.002

lock = threading.Lock()
pending = {}
procs = []

_libc = ctypes.CDLL(None, use_errno=True)
PR_SET_PDEATHSIG = 1


def _die_with_parent():
    # O pw-record morre junto com este script, mesmo num SIGKILL. Sem isso, cada
    # reinício do serviço deixava um pw-record órfão preso no stream (stream pausado
    # não escreve no pipe, então ele nunca percebia que ninguém lia).
    _libc.prctl(PR_SET_PDEATHSIG, signal.SIGTERM)


def reader(key, proc):
    buf = b""
    while True:
        data = proc.stdout.read1(4096) if hasattr(proc.stdout, "read1") else proc.stdout.read(4096)
        if not data:
            break
        buf += data
        n = len(buf) // 4 * 4
        if not n:
            continue
        # O pw-record manda NaN quando o stream pausa: um NaN no anel deixava tudo NaN
        # pra sempre e o laço nunca via silêncio
        samples = np.nan_to_num(np.frombuffer(buf[:n], dtype=np.float32), nan=0.0, posinf=0.0, neginf=0.0)
        buf = buf[n:]
        with lock:
            pending.setdefault(key, []).append(samples)


def start(target):
    props = "node.name = eclipse-wallbeat"
    cmd = ["pw-record", "--raw", "--format", "f32", "--rate", str(RATE), "--channels", "1"]
    if target is None:
        props += " stream.capture.sink = true"
    else:
        props += " node.dont-reconnect = true"
        cmd += ["--target", target]
    cmd += ["-P", "{ " + props + " }", "-"]
    p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, preexec_fn=_die_with_parent)
    procs.append(p)
    threading.Thread(target=reader, args=(target or "sink", p), daemon=True).start()


def _on_signal(signum, _frame):
    raise SystemExit(0)


def main():
    for sig in (signal.SIGTERM, signal.SIGHUP, signal.SIGINT):
        signal.signal(sig, _on_signal)
    # Se a shell morrer sem matar a gente, morre junto também
    _libc.prctl(PR_SET_PDEATHSIG, signal.SIGTERM)

    targets = sys.argv[1:] or [None]
    for t in targets:
        start(t)

    ring = np.zeros(WIN, dtype=np.float32)
    window = np.hanning(WIN).astype(np.float32)
    freqs = np.fft.rfftfreq(WIN, 1 / RATE)
    band = (freqs >= BASS[0]) & (freqs <= BASS[1])

    peak = 1e-4
    hist = np.zeros(60, dtype=np.float32)
    last_beat = 0.0
    out = sys.stdout
    next_t = time.monotonic()
    quiet = False  # já avisou o silêncio (não repete a linha "0 0")
    idle_since = time.monotonic()

    while True:
        # Sem áudio chegando há mais de 1 s: acorda só 10×/s
        step = 1 / 10 if quiet and time.monotonic() - idle_since > 1 else 1 / 60
        next_t += step
        delay = next_t - time.monotonic()
        if delay > 0:
            time.sleep(delay)
        else:
            next_t = time.monotonic()

        if all(p.poll() is not None for p in procs):
            return

        with lock:
            chunks = {k: np.concatenate(v) for k, v in pending.items() if v}
            pending.clear()
        # Stream pausado às vezes continua mandando zeros: conta como "sem áudio"
        if chunks and max(float(np.abs(c).max()) for c in chunks.values()) < 1e-5:
            chunks = {}
            if quiet:
                continue
        if chunks:
            idle_since = time.monotonic()
            n = max(len(c) for c in chunks.values())
            mix = np.zeros(n, dtype=np.float32)
            for c in chunks.values():
                mix[:len(c)] += c
            mix = mix[-WIN:]
            ring = np.roll(ring, -len(mix))
            ring[-len(mix):] = mix
        elif quiet:
            continue
        else:
            # Stream pausado não manda nada: o som vai sumindo
            ring *= 0.85

        spec = np.abs(np.fft.rfft(ring * window))
        level = float(np.sqrt(np.mean(spec[band] ** 2)))

        # Ganho automático: o pico cai devagar, então música baixa também mexe
        peak = max(level, peak * 0.997, 0.02)
        energy = min(1.0, level / peak)

        # Batida = grave bem acima da média do último segundo, subindo, com intervalo mínimo
        mean = float(hist.mean())
        rising = level >= float(hist[-3:].max())
        hist = np.roll(hist, -1)
        hist[-1] = level
        now = time.monotonic()
        beat = 0
        if rising and level > mean * 1.3 and energy > 0.3 and now - last_beat > 0.25:
            beat = 1
            last_beat = now

        silent = beat == 0 and (energy < SILENCE or level < 1e-6)
        if silent and quiet:
            continue
        quiet = silent
        try:
            out.write("0.000 0\n" if silent else f"{energy:.3f} {beat}\n")
            out.flush()
        except BrokenPipeError:
            return


if __name__ == "__main__":
    try:
        main()
    except (KeyboardInterrupt, SystemExit):
        pass
    finally:
        for p in procs:
            if p.poll() is None:
                p.terminate()
        for p in procs:
            try:
                p.wait(timeout=1)
            except subprocess.TimeoutExpired:
                p.kill()
        os._exit(0)
