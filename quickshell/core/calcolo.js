.pragma library
// Calcolatrice della ricerca: solo numeri e operatori, nessun codice eseguito
function calcola(s) {
    s = s.replace(/\s+/g, "").replace(/[x×]/gi, "*").replace(/[÷:]/g, "/").replace(/,/g, ".");
    if (!/^[-+*/^%().\d]+$/.test(s) || !/\d[-+*/^%]|\)[-+*/^%]/.test(s)) return null;
    let i = 0;
    function somma() { let v = prodotto(); while (s[i] === "+" || s[i] === "-") { const o = s[i++], b = prodotto(); v = o === "+" ? v + b : v - b; } return v; }
    function prodotto() { let v = segno(); while (s[i] === "*" || s[i] === "/") { const o = s[i++], b = segno(); v = o === "*" ? v * b : v / b; } return v; }
    function segno() { if (s[i] === "-") { i++; return -segno(); } if (s[i] === "+") { i++; return segno(); } return potenza(); }
    function potenza() { const b = cento(); if (s[i] === "^") { i++; return Math.pow(b, segno()); } return b; }
    function cento() { let v = atomo(); while (s[i] === "%") { i++; v /= 100; } return v; }
    function atomo() {
        if (s[i] === "(") { i++; const v = somma(); if (s[i++] !== ")") throw 0; return v; }
        const m = /^(\d+\.?\d*|\.\d+)/.exec(s.slice(i)); if (!m) throw 0; i += m[0].length; return Number(m[0]);
    }
    try { const v = somma(); return i === s.length && isFinite(v) ? v : null; } catch (e) { return null; }
}
function scrivi(v) { return String(Number(v.toPrecision(12))); }
