"""Marionete (puppet) do Wallpaper Engine: a textura é um atlas de pedaços que a malha do
.mdl monta no lugar. Aqui a malha é desenhada na pose de repouso (sem animação) numa imagem
normal, com numpy. Formato MDLV00xx: cabeçalho, material, bloco de vértices (84 bytes:
posição 3f, normal/tangente, 4 índices de osso, 4 pesos, uv 2f) e índices uint16."""
import struct

import numpy as np
from PIL import Image


def ler_malha(b):
    if not b.startswith(b"MDLV"):
        raise ValueError("não é MDLV")
    i = b.find(b".json\0")
    if i < 0:
        raise ValueError("sem material")
    i += 6
    # o tamanho do bloco de vértices vem algumas palavras depois; o passo do vértice varia
    # (84 ou 80 bytes): uv nas 2 últimas palavras, pesos nas 4 antes, ossos nas 4 antes disso
    for off in range(i, i + 64):
        n = struct.unpack_from("<I", b, off)[0]
        if n == 0 or off + 4 + n + 4 > len(b):
            continue
        ni = struct.unpack_from("<I", b, off + 4 + n)[0]
        if ni == 0 or ni % 6 or off + 8 + n + ni > len(b):
            continue
        idx = np.frombuffer(b, dtype="<u2", count=ni // 2, offset=off + 8 + n).reshape(-1, 3)
        for passo in (84, 80, 88, 76, 72, 68, 64, 60, 56, 52):
            if n % passo:
                continue
            nv = n // passo
            if idx.max() >= nv:
                continue
            k = passo // 4
            v = np.frombuffer(b, dtype="<f4", count=n // 4, offset=off + 4).reshape(nv, k)
            uv = v[:, k - 2:k].astype(np.float64)
            if uv.min() < -0.2 or uv.max() > 1.2:
                continue
            bi = np.frombuffer(b, dtype="<u4", count=n // 4, offset=off + 4).reshape(nv, k)[:, k - 10:k - 6]
            pesos = v[:, k - 6:k - 2]
            dom = bi[np.arange(nv), np.argmax(pesos, axis=1)].astype(np.int64)
            return v[:, 0:2].astype(np.float64), uv, idx, dom
    raise ValueError("bloco de vértices não encontrado")


def _cstr(b, p):
    e = b.index(b"\0", p)
    return b[p:e].decode("utf-8", "replace"), e + 1


def ler_ossos(b):
    """MDLS: por osso nome, flag, pai, 64, mat4 (local, coluna = translação em [12:15]), json."""
    i = b.find(b"MDLS")
    if i < 0:
        return None
    _, p = _cstr(b, i)
    p += 4
    n = struct.unpack_from("<I", b, p)[0]; p += 4
    ossos = []
    for _ in range(n):
        nome, p = _cstr(b, p)
        _, pai, tam = struct.unpack_from("<iii", b, p); p += 12
        m = np.array(struct.unpack_from("<16f", b, p), dtype=np.float64).reshape(4, 4); p += 64
        _, p = _cstr(b, p)
        ossos.append((pai, m, nome))
    return ossos


def ler_quadro0(b, nossos):
    """MDLA: primeiro quadro (pos, ângulos, escala) de cada osso da primeira animação."""
    i = b.find(b"MDLA")
    if i < 0:
        return None
    _, p = _cstr(b, i)
    p += 4
    nanim = struct.unpack_from("<I", b, p)[0]; p += 4
    if nanim < 1:
        return None
    p += 8  # id, 0
    _, p = _cstr(b, p)   # nome
    _, p = _cstr(b, p)   # modo (loop...)
    fps, nq, _, nb = struct.unpack_from("<fiii", b, p); p += 16
    quadros = []
    for _ in range(min(nb, nossos)):
        _, nbytes = struct.unpack_from("<ii", b, p); p += 8
        f = struct.unpack_from("<9f", b, p)
        quadros.append(f)
        p += nbytes
    return quadros


def _local(f):
    tx, ty, tz, ax, ay, az, sx, sy, sz = f
    c, s = np.cos(az), np.sin(az)
    m = np.eye(4)
    m[0, 0], m[0, 1], m[1, 0], m[1, 1] = c * sx, -s * sy, s * sx, c * sy
    m[0, 3], m[1, 3], m[2, 3] = tx, ty, tz
    return m


def _mundo(locais, pais):
    w = [None] * len(locais)
    for k in range(len(locais)):
        cadeia, j = [], k
        while j is not None and j >= 0 and w[j] is None and len(cadeia) <= len(locais):
            cadeia.append(j)
            j = pais[j]
        for j in reversed(cadeia):
            pj = pais[j]
            w[j] = (w[pj] if pj is not None and pj >= 0 and w[pj] is not None else np.eye(4)) @ locais[j]
    return w


def pose(mdl, pos, ossos_v):
    """Aplica o 1º quadro da animação (skinning de 1 osso por vértice, peso dominante)."""
    ossos = ler_ossos(mdl)
    if not ossos:
        return pos
    q0 = ler_quadro0(mdl, len(ossos))
    if not q0:
        return pos
    pais = [o[0] for o in ossos]
    bind_local = []
    for _, m, _n in ossos:
        mm = m.T.copy()  # gravado em colunas (translação em m[3][0..2])
        bind_local.append(mm)
    anim_local = [_local(f) for f in q0] + bind_local[len(q0):]
    wb = _mundo(bind_local, pais)
    wa = _mundo(anim_local, pais)
    skin = [wa[k] @ np.linalg.inv(wb[k]) for k in range(len(ossos))]
    out = pos.copy()
    for k in range(len(ossos)):
        sel = ossos_v == k
        if sel.any():
            p4 = np.c_[pos[sel], np.zeros(sel.sum()), np.ones(sel.sum())]
            out[sel] = (p4 @ skin[k].T)[:, :2]
    return out


def desenhar(mdl, atlas):
    """→ (Image RGBA, cx, cy) com cx/cy = centro da imagem no espaço do modelo (y pra cima)."""
    pos, uv, tri, ossos_v = ler_malha(mdl)
    try:
        pos = pose(mdl, pos, ossos_v)
    except Exception:
        pass
    at = np.asarray(atlas.convert("RGBA"), dtype=np.uint8)
    ah, aw = at.shape[:2]
    x0, y0 = np.floor(pos.min(0))
    x1, y1 = np.ceil(pos.max(0))
    w, h = int(x1 - x0) + 2, int(y1 - y0) + 2
    if w * h > 8192 * 8192:
        raise ValueError("malha grande demais")
    out = np.zeros((h, w, 4), dtype=np.uint8)
    # destino em pixels (y pra baixo)
    px = pos[:, 0] - x0
    py = y1 - pos[:, 1]
    for a, bb, c in tri:
        xs = (px[a], px[bb], px[c])
        ys = (py[a], py[bb], py[c])
        mnx, mxx = int(max(0, np.floor(min(xs)))), int(min(w - 1, np.ceil(max(xs))))
        mny, mxy = int(max(0, np.floor(min(ys)))), int(min(h - 1, np.ceil(max(ys))))
        if mxx < mnx or mxy < mny:
            continue
        den = (ys[1] - ys[2]) * (xs[0] - xs[2]) + (xs[2] - xs[1]) * (ys[0] - ys[2])
        if abs(den) < 1e-9:
            continue
        gx, gy = np.meshgrid(np.arange(mnx, mxx + 1) + 0.5, np.arange(mny, mxy + 1) + 0.5)
        l0 = ((ys[1] - ys[2]) * (gx - xs[2]) + (xs[2] - xs[1]) * (gy - ys[2])) / den
        l1 = ((ys[2] - ys[0]) * (gx - xs[2]) + (xs[0] - xs[2]) * (gy - ys[2])) / den
        l2 = 1 - l0 - l1
        dentro = (l0 >= -1e-4) & (l1 >= -1e-4) & (l2 >= -1e-4)
        if not dentro.any():
            continue
        u = l0 * uv[a, 0] + l1 * uv[bb, 0] + l2 * uv[c, 0]
        v = l0 * uv[a, 1] + l1 * uv[bb, 1] + l2 * uv[c, 1]
        tx = np.clip((u * aw).astype(np.int64), 0, aw - 1)
        ty = np.clip((v * ah).astype(np.int64), 0, ah - 1)
        cor = at[ty, tx]
        reg = out[mny:mxy + 1, mnx:mxx + 1]
        m = dentro & (cor[..., 3] > 0)
        # "por cima" com alfa (pedaços sobrepostos)
        src = cor[m].astype(np.float32)
        dst = reg[m].astype(np.float32)
        a_s = src[:, 3:4] / 255.0
        a_d = dst[:, 3:4] / 255.0
        a_o = a_s + a_d * (1 - a_s)
        res = np.empty_like(src)
        res[:, :3] = (src[:, :3] * a_s + dst[:, :3] * a_d * (1 - a_s)) / np.maximum(a_o, 1e-6)
        res[:, 3] = a_o[:, 0] * 255.0
        reg[m] = np.clip(res, 0, 255).astype(np.uint8)
    cx = (x0 + x1) / 2 - 0.5 + 1
    cy = (y0 + y1) / 2
    return Image.fromarray(out, "RGBA"), cx, cy


def ossos_mundo(mdl):
    """{nome do osso: (x, y, ângulo, sx, sy)} no 1º quadro, no espaço do modelo."""
    ossos = ler_ossos(mdl)
    if not ossos:
        return {}
    q0 = ler_quadro0(mdl, len(ossos)) or []
    pais = [o[0] for o in ossos]
    bind_local = [m.T.copy() for _, m, _n in ossos]
    anim_local = [_local(f) for f in q0] + bind_local[len(q0):]
    wa = _mundo(anim_local, pais)
    # MDAT: pontos de encaixe (nome → osso + matriz local) usados por "attachment" dos filhos
    pontos = []
    i = mdl.find(b"MDAT")
    if i >= 0:
        _, p = _cstr(mdl, i)
        p += 4
        n = struct.unpack_from("<H", mdl, p)[0]; p += 2
        for _ in range(n):
            osso = struct.unpack_from("<H", mdl, p)[0]; p += 2
            nome, p = _cstr(mdl, p)
            m = np.array(struct.unpack_from("<16f", mdl, p), dtype=np.float64).reshape(4, 4).T; p += 64
            if osso < len(wa):
                pontos.append((nome, wa[osso] @ m))
    r = {}
    for nome, w in pontos:
        sx = float(np.hypot(w[0, 0], w[1, 0])) or 1.0
        sy = float(np.hypot(w[0, 1], w[1, 1])) or 1.0
        r[nome] = (float(w[0, 3]), float(w[1, 3]), float(np.arctan2(w[1, 0], w[0, 0])), sx, sy)
    return r
