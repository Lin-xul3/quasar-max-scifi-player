/*
 * qz_scan.js  -  reads a loaded track from its buffer~ in small slices, so the picture never stops:
 *   1. an overview of the whole file (peak, loudness, bass share), drawn as the orbit around the scene
 *   2. tempo and beat position, for the beat-synchronous GLITCH effect and the beat ticks
 */

const BINS = 1024;

// tempo from an onset curve (one value every `hop` seconds): autocorrelation, then a comb search for period and phase
function tempo(on, hop) {
    const n = on.length;
    let mean = 0;
    for (let i = 0; i < n; i++) mean += on[i];
    mean /= n;
    const x = new Float64Array(n);
    for (let i = 0; i < n; i++) x[i] = on[i] - mean;
    const lo = Math.floor(60 / 200 / hop), hi = Math.ceil(60 / 58 / hop);
    const ac = new Float64Array(4 * hi + 4);
    let r0 = 1e-9;
    for (let i = 0; i < n; i++) r0 += x[i] * x[i];
    for (let l = lo; l < ac.length; l++) { let s = 0; for (let i = l; i < n; i++) s += x[i] * x[i - l]; ac[l] = s / r0; }
    const at = function (l) { const i = Math.floor(l), f = l - i; return i + 1 < ac.length ? ac[i] * (1 - f) + ac[i + 1] * f : 0; };
    let best = 0, period = 0;
    for (let l = lo; l <= hi; l += 0.05) {
        const bpm = 60 / (l * hop), w = Math.exp(-0.5 * Math.pow(Math.log2(bpm / 122) / 0.75, 2));
        const s = (at(l) + 0.6 * at(2 * l) + 0.3 * at(3 * l) + 0.4 * at(4 * l)) * w;
        if (s > best) { best = s; period = l; }
    }
    if (best < 0.06) return null;                          // no steady beat
    // refine period and phase over the whole curve
    let top = -1, bp = period, bf = 0;
    const val = function (t) { const i = Math.floor(t), f = t - i; return i >= 0 && i + 1 < n ? on[i] * (1 - f) + on[i + 1] * f : 0; };
    for (let d = -0.6; d <= 0.6; d += 0.01) {
        const p = period + d;
        for (let f = 0; f < p; f += 0.5) {
            let s = 0, c = 0;
            for (let t = f; t < n - 1; t += p) { s += val(t); c++; }
            s /= c;
            if (s > top) { top = s; bp = p; bf = f; }
        }
    }
    let bpm = 60 / (bp * hop);
    if (Math.abs(bpm - Math.round(bpm)) < 0.12) bpm = Math.round(bpm);
    return { bpm: bpm, phase: bf * hop };
}

// generator: every `yield` hands control back to the player
function* scan(buf, tr) {
    const n = buf.framecount(), sr = tr.sr;
    const wave = tr.wave = new Float32Array(BINS * 4);
    const get = function (at, count) { const v = buf.peek(1, at, count); return Array.isArray(v) || (v && v.length !== undefined) ? v : [v]; };
    const size = n / BINS, W = Math.max(16, Math.min(384, Math.floor(size / 4)));
    let mx = 1e-6;
    for (let b = 0; b < BINS; b++) {
        let pk = 0, sq = 0, lq = 0, z = 0;
        for (let w = 0; w < 4; w++) {
            const v = get(Math.floor((b + w / 4) * size), W);
            for (let i = 0; i < v.length; i++) { const a = v[i]; if (a > pk) pk = a; else if (-a > pk) pk = -a; sq += a * a; z += 0.022 * (a - z); lq += z * z; }
        }
        const rms = Math.sqrt(sq / (4 * W));
        wave[4 * b] = pk; wave[4 * b + 1] = rms; wave[4 * b + 2] = Math.min(1, 2.2 * lq / (sq + 1e-9)); wave[4 * b + 3] = 1;
        if (rms > mx) mx = rms;
        tr.scanned = b + 1; tr.loudest = mx;
        if (b % 12 == 11) yield;
    }
    if (tr.bpm > 0) return;                                // tempo already known from tracks.json
    const hop = Math.round(sr / 100), span = Math.min(n, Math.floor(75 * sr)), start = Math.max(0, Math.floor((n - span) * 0.45));
    const N = Math.floor(span / hop) - 1, on = new Float64Array(Math.max(0, N));
    let lp = 0, last = 0, pl = 0, ph = 0;
    for (let h = 0; h < N; h++) {
        const v = get(start + h * hop, hop);
        let el = 0, eh = 0;
        for (let i = 0; i < v.length; i++) { const a = v[i]; lp += 0.02 * (a - lp); el += lp * lp; const d = a - last; last = a; eh += d * d; }
        const cl = Math.log(1 + 400 * el / hop), ch = Math.log(1 + 400 * eh / hop);
        on[h] = Math.max(0, cl - pl) + 0.7 * Math.max(0, ch - ph); pl = cl; ph = ch;
        if (h % 48 == 47) yield;
    }
    if (N > 800) {
        const r = tempo(on, hop / sr);
        if (r) { tr.bpm = r.bpm; const t0 = start / sr + r.phase, p = 60 / r.bpm; tr.offset = t0 - Math.floor(t0 / p) * p; tr.detected = true; }
    }
}

exports.BINS = BINS;
exports.tempo = tempo;
exports.scan = scan;
