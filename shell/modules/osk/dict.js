.pragma library

// Busca de sugestões: dicionário {n: chaves sem acento ordenadas, w: palavras, r: posição
// na lista de frequência} gerado por utils/scripts/gerar-dicionario-osk.py

var data = null;

function setData(d) {
    data = d;
}

function norm(s) {
    return s.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
}

function lowerBound(key) {
    let lo = 0, hi = data.n.length;
    while (lo < hi) {
        const mid = (lo + hi) >> 1;
        if (data.n[mid] < key)
            lo = mid + 1;
        else
            hi = mid;
    }
    return lo;
}

function utf8len(s) {
    let n = 0;
    for (const ch of s) {
        const c = ch.codePointAt(0);
        n += c < 0x80 ? 1 : c < 0x800 ? 2 : c < 0x10000 ? 3 : 4;
    }
    return n;
}

function matchCase(word, typed) {
    if (typed.length > 1 && typed === typed.toUpperCase() && typed !== typed.toLowerCase())
        return word.toUpperCase();
    if (typed && typed[0] !== typed[0].toLowerCase())
        return word[0].toUpperCase() + word.slice(1);
    return word;
}

// Até `max` palavras que começam com `typed` (sem ligar pra acento), as mais usadas
// primeiro; `user` = {palavra: vezes que a pessoa usou}, que sobe na lista.
function suggest(typed, user, max) {
    if (!typed)
        return [];
    const key = norm(typed);
    const cand = new Map();
    const score = (w, rank) => {
        const uses = user[w] || 0;
        return uses ? rank / (1 + uses * 6) - uses : rank;
    };
    if (data) {
        const top = [];
        for (let i = lowerBound(key); i < data.n.length && data.n[i].startsWith(key); i++) {
            const s = score(data.w[i], data.r[i]);
            if (top.length < 12 || s < top[top.length - 1].s) {
                top.push({ w: data.w[i], s: s });
                top.sort((a, b) => a.s - b.s);
                if (top.length > 12)
                    top.pop();
            }
        }
        for (const t of top)
            cand.set(t.w, t.s);
    }
    for (const w in user) {
        if (!cand.has(w) && norm(w).startsWith(key))
            cand.set(w, score(w, 20000));
    }
    const typedLow = typed.toLowerCase();
    const list = [...cand.entries()].sort((a, b) => a[1] - b[1]).map(e => e[0]);
    // A própria palavra digitada não vira sugestão, a não ser que falte acento ("nao" → "não")
    const out = [];
    for (const w of list) {
        if (w.toLowerCase() === typedLow)
            continue;
        out.push(matchCase(w, typed));
        if (out.length >= max)
            break;
    }
    return out;
}
