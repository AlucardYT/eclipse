#!/usr/bin/env python3
# Analisa o grave do áudio pro "wallpaper no ritmo" (modules/background/WallpaperBeat.qml).
# Sem argumentos: escuta a saída padrão inteira (monitor do sink).
# Com argumentos: cada um é o object.serial de um stream (Stream/Output/Audio) e só
# o som desses apps conta. Imprime "energia batida" (~60 linhas/s): energia 0..1
# com ganho automático, batida 0/1 quando o grave sobe de repente.
import os
import subprocess
import sys
import threading
import time

import numpy as np

RATE = 11025
HOP = RATE // 60
WIN = 512
BASS = (30, 160)

lock = threading.Lock()
pending = {}
procs = []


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
        samples = np.frombuffer(buf[:n], dtype=np.float32)
        buf = buf[n:]
        with lock:
            pending.setdefault(key, []).append(samples)


def start(target):
    props = "node.name = caelestia-wallbeat"
    cmd = ["pw-record", "--format", "f32", "--rate", str(RATE), "--channels", "1"]
    if target is None:
        props += " stream.capture.sink = true"
    else:
        props += " node.dont-reconnect = true"
        cmd += ["--target", target]
    cmd += ["-P", "{ " + props + " }", "-"]
    p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    procs.append(p)
    threading.Thread(target=reader, args=(target or "sink", p), daemon=True).start()


def main():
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

    while True:
        next_t += 1 / 60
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
        if chunks:
            n = max(len(c) for c in chunks.values())
            mix = np.zeros(n, dtype=np.float32)
            for c in chunks.values():
                mix[:len(c)] += c
            mix = mix[-WIN:]
            ring = np.roll(ring, -len(mix))
            ring[-len(mix):] = mix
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

        try:
            out.write(f"{energy:.3f} {beat}\n")
            out.flush()
        except BrokenPipeError:
            return


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
    finally:
        for p in procs:
            p.terminate()
        os._exit(0)
