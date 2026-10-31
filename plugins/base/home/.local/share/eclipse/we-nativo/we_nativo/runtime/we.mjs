// Runtime mínimo do SceneScript do Wallpaper Engine para as cenas nativas do Eclipse.
// Cada script de propriedade vira um módulo (s/S<n>.mjs) que importa este arquivo.

export class Vec2 {
    constructor(x, y) {
        if (typeof x === "string") { const p = x.split(/\s+/).map(Number); x = p[0]; y = p[1]; }
        else if (x && typeof x === "object") { y = x.y; x = x.x; }
        this.x = +x || 0; this.y = y === undefined ? this.x : (+y || 0);
    }
    copy() { return new Vec2(this.x, this.y); }
    add(o) { return typeof o === "number" ? new Vec2(this.x + o, this.y + o) : new Vec2(this.x + o.x, this.y + o.y); }
    subtract(o) { return typeof o === "number" ? new Vec2(this.x - o, this.y - o) : new Vec2(this.x - o.x, this.y - o.y); }
    multiply(o) { return typeof o === "number" ? new Vec2(this.x * o, this.y * o) : new Vec2(this.x * o.x, this.y * o.y); }
    divide(o) { return typeof o === "number" ? new Vec2(this.x / o, this.y / o) : new Vec2(this.x / o.x, this.y / o.y); }
    length() { return Math.hypot(this.x, this.y); }
    lengthSqr() { return this.x * this.x + this.y * this.y; }
    normalize() { const l = this.length() || 1; return new Vec2(this.x / l, this.y / l); }
    dot(o) { return this.x * o.x + this.y * o.y; }
    mix(o, t) { return new Vec2(this.x + (o.x - this.x) * t, this.y + (o.y - this.y) * t); }
    equals(o) { return o && this.x === o.x && this.y === o.y; }
    toString() { return `${this.x} ${this.y}`; }
}

export class Vec3 {
    constructor(x, y, z) {
        if (typeof x === "string") { const p = x.split(/\s+/).map(Number); x = p[0]; y = p[1]; z = p[2]; }
        else if (x && typeof x === "object") { z = x.z; y = x.y; x = x.x; }
        this.x = +x || 0;
        this.y = y === undefined ? this.x : (+y || 0);
        this.z = z === undefined ? (y === undefined ? this.x : 0) : (+z || 0);
    }
    copy() { return new Vec3(this.x, this.y, this.z); }
    add(o) { return typeof o === "number" ? new Vec3(this.x + o, this.y + o, this.z + o) : new Vec3(this.x + o.x, this.y + o.y, this.z + (o.z || 0)); }
    subtract(o) { return typeof o === "number" ? new Vec3(this.x - o, this.y - o, this.z - o) : new Vec3(this.x - o.x, this.y - o.y, this.z - (o.z || 0)); }
    multiply(o) { return typeof o === "number" ? new Vec3(this.x * o, this.y * o, this.z * o) : new Vec3(this.x * o.x, this.y * o.y, this.z * (o.z === undefined ? 1 : o.z)); }
    divide(o) { return typeof o === "number" ? new Vec3(this.x / o, this.y / o, this.z / o) : new Vec3(this.x / o.x, this.y / o.y, this.z / (o.z || 1)); }
    length() { return Math.hypot(this.x, this.y, this.z); }
    lengthSqr() { return this.x * this.x + this.y * this.y + this.z * this.z; }
    normalize() { const l = this.length() || 1; return new Vec3(this.x / l, this.y / l, this.z / l); }
    dot(o) { return this.x * o.x + this.y * o.y + this.z * o.z; }
    cross(o) { return new Vec3(this.y * o.z - this.z * o.y, this.z * o.x - this.x * o.z, this.x * o.y - this.y * o.x); }
    mix(o, t) { return new Vec3(this.x + (o.x - this.x) * t, this.y + (o.y - this.y) * t, this.z + (o.z - this.z) * t); }
    equals(o) { return o && this.x === o.x && this.y === o.y && this.z === o.z; }
    toString() { return `${this.x} ${this.y} ${this.z}`; }
}

export class Mat4 {
    constructor() { this.m = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]; }
    translation(v) { if (v) { this.m[12] = v.x; this.m[13] = v.y; this.m[14] = v.z || 0; return this; } return new Vec3(this.m[12], this.m[13], this.m[14]); }
    copy() { const r = new Mat4(); r.m = this.m.slice(); return r; }
}

export function vec3(s) { return new Vec3(s); }

export const WEMath = {
    mix: (a, b, t) => a + (b - a) * t,
    clamp: (v, a, b) => Math.min(b, Math.max(a, v)),
    smoothStep: (a, b, v) => { const t = Math.min(1, Math.max(0, (v - a) / (b - a))); return t * t * (3 - 2 * t); },
    deg2rad: Math.PI / 180,
    rad2deg: 180 / Math.PI,
};

export const WEColor = {
    rgb2hsv(c) {
        const r = c.x, g = c.y, b = c.z, mx = Math.max(r, g, b), mn = Math.min(r, g, b), d = mx - mn;
        let h = 0;
        if (d) h = mx === r ? ((g - b) / d) % 6 : mx === g ? (b - r) / d + 2 : (r - g) / d + 4;
        h = (h / 6 + 1) % 1;
        return new Vec3(h, mx ? d / mx : 0, mx);
    },
    hsv2rgb(c) {
        const h = c.x * 6, s = c.y, v = c.z, i = Math.floor(h), f = h - i;
        const p = v * (1 - s), q = v * (1 - s * f), t = v * (1 - s * (1 - f));
        const m = [[v, t, p], [q, v, p], [p, v, t], [p, q, v], [t, p, v], [v, p, q]][((i % 6) + 6) % 6];
        return new Vec3(m[0], m[1], m[2]);
    },
    normalizeColor(c) { return new Vec3(c.x / 255, c.y / 255, c.z / 255); },
    expandColor(c) { return new Vec3(c.x * 255, c.y * 255, c.z * 255); },
};

export const WEVector = {
    angleVector2(a) { const r = a * Math.PI / 180; return new Vec2(Math.cos(r), Math.sin(r)); },
    vectorAngle2(v) { return Math.atan2(v.y, v.x) * 180 / Math.PI; },
};

export const MediaPlaybackEvent = { PLAYBACK_STOPPED: 0, PLAYBACK_PLAYING: 1, PLAYBACK_PAUSED: 2 };

export const cons = console;
export const shared = {};

const armazenamento = {};
export const localStorage = {
    get: k => armazenamento[k],
    set: (k, v) => { armazenamento[k] = v; },
    delete: k => { delete armazenamento[k]; },
    clear: () => { for (const k in armazenamento) delete armazenamento[k]; },
};

const audios = [];
const timers = [];
let proxTimer = 1;

export const engine = {
    AUDIO_RESOLUTION_16: 16, AUDIO_RESOLUTION_32: 32, AUDIO_RESOLUTION_64: 64,
    canvasSize: new Vec2(1920, 1080),
    screenResolution: new Vec2(1920, 1080),
    frametime: 0.016,
    runtime: 0,
    timeOfDay: 0,
    userProperties: {},
    registerAudioBuffers(res) {
        const n = res || 16;
        const a = { resolution: n, left: new Float32Array(n), right: new Float32Array(n), average: new Float32Array(n) };
        audios.push(a);
        return a;
    },
    setTimeout(fn, ms) { const id = proxTimer++; timers.push({ id, fn, quando: engine.runtime + (ms || 0) / 1000, rep: 0 }); return id; },
    setInterval(fn, ms) { const id = proxTimer++; const r = Math.max(0.001, (ms || 0) / 1000); timers.push({ id, fn, quando: engine.runtime + r, rep: r }); return id; },
    clearTimeout(id) { const i = timers.findIndex(t => t.id === id); if (i >= 0) timers.splice(i, 1); },
    clearInterval(id) { engine.clearTimeout(id); },
    isDesktopDevice: () => true, isMobileDevice: () => false, isWallpaper: () => true, isScreensaver: () => false,
    isRunningInEditor: () => false, isPortrait: () => false, isLandscape: () => true,
    openUserShortcut() {},
};

export const input = {
    cursorWorldPosition: new Vec3(0, 0, 0),
    cursorScreenPosition: new Vec2(0, 0),
    cursorLeftDown: false,
};

let cenaItem = null;

const proxies = new Map();

function proxy(item) {
    if (!item) return null;
    const ja = proxies.get(item);
    if (ja) return ja;
    const p = {
        get name() { return item.objectName || ""; },
        get origin() { return new Vec3(item.ox, item.oy, 0); },
        set origin(v) { if (!v) return; item.ox = v.x; item.oy = v.y; },
        get scale() { return new Vec3(item.sx, item.sy, 1); },
        set scale(v) { if (v === undefined || v === null) return; if (typeof v === "number") v = new Vec3(v, v, v); item.sx = v.x; item.sy = v.y; },
        get angles() { return new Vec3(0, 0, item.rz * 180 / Math.PI); },
        set angles(v) { if (v) item.rz = (v.z || 0) * Math.PI / 180; },
        get alpha() { return item.alfa; },
        set alpha(v) { item.alfa = +v; },
        get visible() { return item.vis; },
        set visible(v) { item.vis = !!v; },
        get text() { return item.texto === undefined ? "" : item.texto; },
        set text(v) { if (item.texto !== undefined) item.texto = String(v); },
        get size() { return new Vec2(item.width, item.height); },
        get parallaxDepth() { return new Vec2(item.pdx, item.pdy); },
        set parallaxDepth(v) { if (v) { item.pdx = v.x; item.pdy = v.y; } },
        color: new Vec3(1, 1, 1),
        pointsize: 32,
        horizontalalign: "center", verticalalign: "center", alignment: "center",
        getParent() { return proxy(item.pai); },
        getChildren() { return []; },
        getTextureAnimation() { return { play() {}, pause() {}, stop() {}, setFrame() {}, getFrame: () => 0, frameCount: 1, isPlaying: () => false, rate: 1 }; },
        getAnimation() { return { play() {}, pause() {}, stop() {}, setFrame() {}, getFrame: () => 0, frameCount: 1, isPlaying: () => false, rate: 1 }; },
        getAnimationLayer() { return null; },
        getEffect() { return { visible: true, executeMaterialFunction() {}, getMaterial() { return {}; } }; },
        getEffectCount: () => 0,
        getTransformMatrix() { const m = new Mat4(); m.translation(new Vec3(item.ax, item.ay, 0)); return m; },
        getLocalTransformMatrix() { const m = new Mat4(); m.translation(new Vec3(item.ox, item.oy, 0)); return m; },
    };
    proxies.set(item, p);
    return p;
}

export function camadaDe(item) { return proxy(item); }

export const thisScene = {
    getLayer(nome) { return cenaItem ? proxy(cenaItem.camada(nome)) : null; },
    getLayerIndex() { return 0; },
    enumerateLayers() { return []; },
    createLayer() { return null; },
    destroyLayer() {},
    sortLayer() {},
    getLayerCount: () => 0,
    bloomStrength: 1, bloomThreshold: 1, clearColor: new Vec3(0, 0, 0),
};

export function createScriptProperties(sobrescrever) {
    const vals = {};
    const add = def => {
        let v = def.value;
        const s = sobrescrever ? sobrescrever[def.name] : undefined;
        if (s !== undefined) v = (s && typeof s === "object" && "value" in s) ? s.value : s;
        if (def.__cor && typeof v === "string") v = new Vec3(v);
        vals[def.name] = v;
        return b;
    };
    const b = {
        addSlider: add, addCheckbox: add, addCombo: add, addText: add, addTextInput: add,
        addFile: add, addDirectory: add, addSoundFile: add,
        addColor: d => add(Object.assign({ __cor: true }, d)),
        finish: () => vals,
    };
    return b;
}

// ---------------------------------------------------------------- ligação com a cena

const estados = new Map();

export function iniciar(cena, w, h) {
    cenaItem = cena;
    engine.canvasSize = new Vec2(w, h);
    engine.screenResolution = new Vec2(w, h);
}

function aplicar(st) {
    const p = st.camada, v = st.valor;
    if (!p) return;
    try {
        p[st.prop] = v;
    } catch (e) { }
}

export function ligar(chave, criar, camada, prop, ini) {
    const st = { camada, prop, valor: prop === "angles" && ini && ini.z !== undefined ? new Vec3(ini.x * 180 / Math.PI, ini.y * 180 / Math.PI, ini.z * 180 / Math.PI) : ini, ok: true, f: null };
    estados.set(chave, st);
    try {
        st.f = criar(camada);
        if (st.f.init) {
            const r = st.f.init(st.valor);
            if (r !== undefined) st.valor = r;
        }
        aplicar(st);
    } catch (e) {
        st.ok = false;
        console.warn("wenativo: script init:", prop, e);
    }
}

export function atualizar(chave) {
    const st = estados.get(chave);
    if (!st || !st.ok || !st.f || !st.f.update) return;
    try {
        const r = st.f.update(st.valor);
        if (r !== undefined) {
            st.valor = r;
            aplicar(st);
        }
    } catch (e) {
        st.ok = false;
        console.warn("wenativo: script update:", st.prop, e);
    }
}

export function quadro(tempo, dt, mouse, espectro) {
    engine.runtime = tempo;
    engine.frametime = dt;
    const d = new Date();
    engine.timeOfDay = (d.getHours() * 3600 + d.getMinutes() * 60 + d.getSeconds()) / 86400;
    if (mouse) {
        input.cursorScreenPosition = new Vec2(mouse.x * engine.canvasSize.x, mouse.y * engine.canvasSize.y);
        input.cursorWorldPosition = new Vec3(mouse.x * engine.canvasSize.x, (1 - mouse.y) * engine.canvasSize.y, 0);
    }
    if (espectro && audios.length) {
        const L = espectro.left || [], R = espectro.right || L;
        for (const a of audios) {
            const n = a.resolution, f = (L.length || 1) / n;
            for (let i = 0; i < n; ++i) {
                const j = Math.min(L.length - 1, Math.floor(i * f));
                a.left[i] = L[j] || 0;
                a.right[i] = R[j] || 0;
                a.average[i] = (a.left[i] + a.right[i]) / 2;
            }
        }
    }
    for (let i = 0; i < timers.length; ++i) {
        const t = timers[i];
        if (engine.runtime >= t.quando) {
            try { t.fn(); } catch (e) { console.warn("wenativo: timer:", e); }
            if (t.rep) t.quando += t.rep; else { timers.splice(i, 1); --i; }
        }
    }
}
