import os
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(__file__), "..", "shell", "assets", "minishell")
S = 2
R = 24
WHITE = (255, 255, 255, 255)


class Layers:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.img = {k: Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0)) for k in ("card", "detail", "accent")}
        self.d = {k: ImageDraw.Draw(v) for k, v in self.img.items()}

    def rr(self, layer, box, r):
        self.d[layer].rounded_rectangle([v * S for v in box], radius=r * S, fill=WHITE)

    def circ(self, layer, cx, cy, r, ring=0):
        box = [(cx - r) * S, (cy - r) * S, (cx + r) * S, (cy + r) * S]
        if ring:
            self.d[layer].ellipse(box, outline=WHITE, width=int(ring * S))
        else:
            self.d[layer].ellipse(box, fill=WHITE)

    def save(self, name, transpose=None):
        for k, v in self.img.items():
            im = v.transpose(transpose) if transpose is not None else v
            im.resize((im.width // S, im.height // S), Image.LANCZOS).save(f"{OUT}/{name}-{k}.png")


def body(w, h, r, attached_edge=None):
    W = w + 2 * R if attached_edge else w
    m = Image.new("L", (W * S, h * S), 0)
    d = ImageDraw.Draw(m)
    if attached_edge:
        d.rectangle([0, (h - R) * S, W * S, h * S], fill=255)
        d.ellipse([-R * S, (h - 2 * R) * S, R * S, h * S], fill=0)
        d.ellipse([(W - R) * S, (h - 2 * R) * S, (W + R) * S, h * S], fill=0)
        d.rounded_rectangle([R * S, 0, (R + w) * S, h * S], radius=r * S, fill=255, corners=(True, True, False, False))
    else:
        d.rounded_rectangle([0, 0, w * S, h * S], radius=r * S, fill=255)
    img = Image.new("RGBA", m.size, WHITE)
    img.putalpha(m)
    img = img.resize((W, h), Image.LANCZOS)
    return img


ROT = {"bottom": None, "top": Image.Transpose.ROTATE_180, "left": Image.Transpose.ROTATE_270, "right": Image.Transpose.ROTATE_90}


def save_body(img, name, edge="bottom"):
    (img.transpose(ROT[edge]) if ROT[edge] is not None else img).save(f"{OUT}/{name}.png")


def bar():
    u = 60
    p = Layers(int(u * 0.42 + u * 0.18 + u * 2.6), u)
    cy = u / 2
    p.circ("accent", u * 0.21, cy, u * 0.21)
    x0 = u * 0.42 + u * 0.18
    ph = u * 0.62
    p.rr("card", (x0, cy - ph / 2, x0 + u * 2.6, cy + ph / 2), ph / 2)
    xs = x0 + u * 0.3
    p.rr("accent", (xs, cy - u * 0.08, xs + u * 0.5, cy + u * 0.08), u * 0.08)
    xs += u * 0.5 + u * 0.14
    for _ in range(4):
        p.circ("detail", xs + u * 0.08, cy, u * 0.08)
        xs += u * 0.16 + u * 0.14
    p.save("bar-start")
    p.save("bar-start-v", Image.Transpose.TRANSPOSE)

    p = Layers(int(u * 2.2), u)
    p.rr("card", (0, cy - ph / 2, u * 2.2, cy + ph / 2), ph / 2)
    tw = u * 2.2 * 0.6
    tx = (u * 2.2 - tw) / 2
    p.rr("detail", (tx, cy - u * 0.06, tx + tw, cy + u * 0.06), u * 0.06)
    p.rr("accent", (tx, cy - u * 0.06, tx + tw * 0.4, cy + u * 0.06), u * 0.06)
    p.save("bar-center")
    p.save("bar-center-v", Image.Transpose.TRANSPOSE)

    p = Layers(int(u * 1.9 + u * 0.18 + u * 0.36 + 2), u)
    p.rr("card", (0, cy - ph / 2, u * 1.9, cy + ph / 2), ph / 2)
    for i in range(3):
        p.circ("detail", u * 0.95 + (i - 1) * u * 0.38, cy, u * 0.11)
    p.circ("detail", u * 1.9 + u * 0.18 + u * 0.18, cy, u * 0.15, ring=u * 0.06)
    p.save("bar-end")
    p.save("bar-end-v", Image.Transpose.TRANSPOSE)


def dash():
    W, H = 880, 560
    for edge in ("top", "bottom"):
        save_body(body(W, H, 36, True), f"dash-{edge}-attached", edge)
    save_body(body(W, H, 36), "dash-island")
    for tabs_bottom in (False, True):
        p = Layers(W, H)
        m = W * 0.035
        tab_h = H * 0.07
        sp = H * 0.04
        ty = H - m - tab_h if tabs_bottom else m
        tw = (W - 2 * m) / 6
        for i in range(6):
            cx = m + tw * i + tw / 2
            p.rr("accent" if i == 0 else "detail", (cx - tw * 0.175, ty + tab_h * 0.325, cx + tw * 0.175, ty + tab_h * 0.675), tab_h)
        top = m if tabs_bottom else m + tab_h + sp
        bh = H - 2 * m - tab_h - sp
        iw = W - 2 * m
        gap = W * 0.02
        lw = (iw - gap) * 0.735
        rw = iw - gap - lw
        r = 20
        uh = bh * 0.32
        p.rr("card", (m, top, m + lw * 0.44, top + uh), r)
        p.circ("detail", m + lw * 0.22, top + uh / 2, uh * 0.225, ring=uh * 0.054)
        x2 = m + lw * 0.44 + gap
        p.rr("card", (x2, top, m + lw, top + uh), r)
        p.circ("accent", x2 + (m + lw - x2) * 0.1 + uh * 0.3, top + uh / 2, uh * 0.3)
        ly = top + uh + bh * 0.04
        lh = bh - uh - bh * 0.04
        x = m
        for i, f in enumerate((0.18, 0.56, 0.22)):
            w = (lw - gap * 2) * f
            p.rr("card", (x, ly, x + w, ly + lh), r)
            if i == 1:
                ds = W * 0.008
                cols, rows = 7, 5
                step = w * 0.07 + ds
                gx = x + (w - (cols * ds + (cols - 1) * w * 0.07)) / 2
                gy = ly + (lh - (rows * ds + (rows - 1) * w * 0.07)) / 2
                for rr_ in range(rows):
                    for c in range(cols):
                        p.circ("accent" if rr_ == 0 and c == 5 else "detail", gx + c * step + ds / 2, gy + rr_ * step + ds / 2, ds / 2)
            x += w + gap
        rx = m + lw + gap
        p.rr("card", (rx, top, rx + rw, top + bh), r)
        p.circ("detail", rx + rw / 2, top + bh * 0.2 + rw * 0.3, rw * 0.3)
        p.rr("accent", (rx + rw * 0.35, top + bh * 0.78, rx + rw * 0.65, top + bh * 0.86), bh * 0.04)
        p.save("dash-tabs-bottom" if tabs_bottom else "dash-tabs-top")


def dock():
    thick = 92
    span = 200
    for edge in ("bottom", "top", "left", "right"):
        save_body(body(span, thick, 28, True), f"dock-{edge}-attached", edge)
    save_body(body(span, thick, 28), "dock-island-h")
    save_body(body(thick, span, 28), "dock-island-v")
    t = Image.new("L", (60 * S, 60 * S), 0)
    ImageDraw.Draw(t).rounded_rectangle([0, 0, 60 * S, 60 * S], radius=20 * S, fill=255)
    img = Image.new("RGBA", t.size, WHITE)
    img.putalpha(t)
    img.resize((60, 60), Image.LANCZOS).save(f"{OUT}/dock-tile.png")


os.makedirs(OUT, exist_ok=True)
bar()
dash()
dock()
