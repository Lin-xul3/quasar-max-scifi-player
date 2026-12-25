// render_tracks.cpp  -  the three built-in tracks of QUASAR, synthesised from scratch (no samples, no libraries).
//
//   01  EVENT HORIZON        90 BPM   C minor    descending "lament" bass; everything slows down and falls in at the end
//   02  LIGHTSPEED          174 BPM   G minor    drum & bass
//   03  TITAN AFTER DARK    108 BPM   E Dorian   synthwave with a slow brass theme
//
// Build and run:
//   clang++ -O3 -std=c++17 -o render_tracks render_tracks.cpp
//   ./render_tracks <output folder> [track number]          -> 24-bit / 44.1 kHz WAV files
//
// Everything runs at 2x oversampling and is decimated before the limiter.

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <functional>
#include <string>
#include <vector>

using std::max;
using std::min;
using std::string;
using std::vector;
typedef double D;

static const int OS = 2;
static const D FS = 44100.0;
static const D SR = FS * OS;
static const D PI = M_PI, TP = 2 * M_PI;

static D clampd(D x, D a, D b) { return x < a ? a : (x > b ? b : x); }
static D mtof(D m) { return 440.0 * pow(2.0, (m - 69.0) / 12.0); }
static D db(D x) { return pow(10.0, x / 20.0); }
static D smooth(D x) { x = clampd(x, 0, 1); return x * x * (3 - 2 * x); }
static D lerp(D a, D b, D x) { return a + (b - a) * x; }

struct Rng {
    uint64_t s;
    explicit Rng(uint64_t x) : s(x) {}
    D u() { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return (s >> 11) * (1.0 / 9007199254740992.0); }
    D b() { return 2 * u() - 1; }
};
static Rng rng(20261224);

struct Bus {
    vector<float> L, R;
    void init(size_t n) { L.assign(n, 0); R.assign(n, 0); }
    long n() const { return (long)L.size(); }
    inline void add(long i, D l, D r) { if (i >= 0 && i < (long)L.size()) { L[i] += (float)l; R[i] += (float)r; } }
};

// ---------------------------------------------------------------- building blocks
struct Svf {                                     // state-variable filter (trapezoidal)
    D a1 = 0, a2 = 0, a3 = 0, k = 1, s1 = 0, s2 = 0, lp = 0, bp = 0, hp = 0;
    void set(D f, D q) {
        D g = tan(PI * clampd(f, 5, SR * 0.45) / SR);
        k = 1 / q; a1 = 1 / (1 + g * (g + k)); a2 = g * a1; a3 = g * a2;
    }
    void run(D v) {
        D v3 = v - s2, v1 = a1 * s1 + a2 * v3, v2 = s2 + a2 * s1 + a3 * v3;
        s1 = 2 * v1 - s1; s2 = 2 * v2 - s2; lp = v2; bp = v1; hp = v - k * v1 - v2;
    }
};
struct One {                                     // one-pole low-pass
    D z = 0, c = 0;
    void set(D f) { c = 1 - exp(-TP * f / SR); }
    D lp(D x) { z += c * (x - z); return z; }
};
static inline D blep(D t, D dt) {
    if (t < dt) { t /= dt; return t + t - t * t - 1; }
    if (t > 1 - dt) { t = (t - 1) / dt; return t * t + t + t + 1; }
    return 0;
}
struct Osc {
    D ph = 0;
    D saw(D dt) { ph += dt; if (ph >= 1) ph -= 1; return 2 * ph - 1 - blep(ph, dt); }
    D sqr(D dt, D pw = 0.5) {
        ph += dt; if (ph >= 1) ph -= 1;
        D v = ph < pw ? 1 : -1; v += blep(ph, dt);
        D p2 = ph + (1 - pw); if (p2 >= 1) p2 -= 1;
        return v - blep(p2, dt);
    }
};
struct Adsr {
    D a, d, s, r;
    D body(D x) const { return x < a ? x / a : s + (1 - s) * exp(-(x - a) * 3.0 / d); }
    D at(D t, D g) const { return t < g ? body(t) : body(g) * exp(-(t - g) * 4.0 / r); }
};

// ---------------------------------------------------------------- general subtractive voice
struct Patch {
    int nosc = 2;                                // number of saws
    D det = 0.08;                                // detune spread, semitones
    D sq = 0;                                    // square mix
    D sub = 0;                                   // sine one octave below
    D sine = 0;                                  // sine at pitch
    Adsr amp{0.005, 0.25, 0.6, 0.1};
    Adsr fil{0.005, 0.25, 0.2, 0.1};
    D fc = 500, oct = 3, q = 0.8;                // cutoff and envelope amount in octaves
    int poles = 4;
    D drive = 0;
    D width = 0.5;
    D vib = 0, vibRate = 5.3, vibDelay = 0.35;
    D glide = 0;
    D hp = 0;
    D bend = 0, bendT = 0.05;                    // start-of-note pitch bend, semitones
};

static void voice(Bus& b, D t, D gate, D midi, D vel, const Patch& p, D pan = 0, D from = -1, D cutMul = 1) {
    long i0 = lround(t * SR), n = lround((gate + p.amp.r * 1.6) * SR);
    vector<Osc> o(p.nosc); vector<D> dt(p.nosc), gl(p.nosc), gr(p.nosc);
    for (int k = 0; k < p.nosc; k++) {
        D x = p.nosc > 1 ? 2.0 * k / (p.nosc - 1) - 1 : 0;
        o[k].ph = rng.u();
        dt[k] = pow(2.0, x * p.det / 12.0 * (1 + 0.15 * rng.b()));
        D w = clampd(pan + p.width * ((k & 1) ? x : -x), -1, 1);
        gl[k] = cos((w + 1) * PI / 4); gr[k] = sin((w + 1) * PI / 4);
    }
    Osc sq; sq.ph = rng.u();
    D ps = 0, pn = 0, pv = rng.u(), norm = 1.0 / sqrt((D)p.nosc);
    D cl = cos((pan + 1) * PI / 4), cr = sin((pan + 1) * PI / 4);
    Svf fl[2], fr[2], hl, hr;
    if (p.hp > 0) { hl.set(p.hp, 0.7); hr.set(p.hp, 0.7); }
    D f0 = mtof(midi), fs = from >= 0 ? mtof(from) : f0, inc = f0 / SR;
    for (long i = 0; i < n; i++) {
        D tt = i / SR;
        if ((i & 15) == 0) {
            D f = f0;
            if (p.glide > 0 && from >= 0) f = f0 * pow(fs / f0, exp(-tt / p.glide));
            if (p.bend != 0) f *= pow(2.0, p.bend / 12.0 * exp(-tt / p.bendT));
            if (p.vib > 0) {
                pv += 16 * p.vibRate / SR;
                f *= pow(2.0, p.vib / 12.0 * smooth((tt - p.vibDelay) / 0.4) * sin(TP * pv));
            }
            inc = f / SR;
            D fc = p.fc * cutMul * pow(2.0, p.oct * p.fil.at(tt, gate) * (0.5 + 0.5 * vel));
            fl[0].set(fc, p.q); fr[0].set(fc, p.q);
            if (p.poles > 2) { fl[1].set(fc, 0.62); fr[1].set(fc, 0.62); }
        }
        D l = 0, r = 0;
        for (int k = 0; k < p.nosc; k++) { D s = o[k].saw(inc * dt[k]); l += s * gl[k]; r += s * gr[k]; }
        l *= norm; r *= norm;
        if (p.sq > 0) { D s = p.sq * sq.sqr(inc); l += s * cl; r += s * cr; }
        if (p.sub > 0) { ps += inc * 0.5; if (ps >= 1) ps -= 1; D s = p.sub * sin(TP * ps); l += s * cl; r += s * cr; }
        if (p.sine > 0) { pn += inc; if (pn >= 1) pn -= 1; D s = p.sine * sin(TP * pn); l += s * cl; r += s * cr; }
        fl[0].run(l); l = fl[0].lp; fr[0].run(r); r = fr[0].lp;
        if (p.poles > 2) { fl[1].run(l); l = fl[1].lp; fr[1].run(r); r = fr[1].lp; }
        if (p.hp > 0) { hl.run(l); l = hl.hp; hr.run(r); r = hr.hp; }
        if (p.drive > 0) { D g = 1 + p.drive; l = tanh(l * g) / tanh(g); r = tanh(r * g) / tanh(g); }
        D a = p.amp.at(tt, gate) * vel;
        b.add(i0 + i, l * a, r * a);
    }
}
static void chord(Bus& b, D t, D gate, const vector<int>& notes, D vel, const Patch& p, D cutMul = 1) {
    D g = vel / sqrt((D)notes.size());
    for (size_t k = 0; k < notes.size(); k++) voice(b, t, gate, notes[k], g, p, 0.25 * ((k & 1) ? 1 : -1), -1, cutMul);
}

// two-operator FM (bells, electric piano)
static void fm(Bus& b, D t, D dur, D midi, D vel, D ratio, D index, D decay, D idecay, D pan) {
    long i0 = lround(t * SR), n = lround(dur * SR);
    D f = mtof(midi), pc = 0, pm = 0, l = cos((pan + 1) * PI / 4), r = sin((pan + 1) * PI / 4);
    for (long i = 0; i < n; i++) {
        D tt = i / SR, e = min(1.0, tt / 0.002) * exp(-tt / decay) * min(1.0, (dur - tt) / 0.02);
        pm += f * ratio / SR; pc += f / SR;
        D s = sin(TP * pc + index * exp(-tt / idecay) * sin(TP * pm)) * e * vel;
        b.add(i0 + i, s * l, s * r);
    }
}

// ---------------------------------------------------------------- drums
struct Kick { D f0 = 165, f1 = 47, tp = 0.028, ta = 0.24, hold = 0.03, click = 0.25, drive = 1.2; };
static void kick(Bus& b, D t, D vel, const Kick& k) {
    long i0 = lround(t * SR), n = lround((k.hold + k.ta * 5) * SR);
    D ph = 0; Svf h; h.set(3500, 0.7);
    for (long i = 0; i < n; i++) {
        D tt = i / SR, f = k.f1 + (k.f0 - k.f1) * exp(-tt / k.tp) + 900 * exp(-tt / 0.0025);
        ph += f / SR;
        D a = tt < k.hold ? 1 : exp(-(tt - k.hold) / k.ta);
        D s = sin(TP * ph) * a; s = tanh(s * (1 + k.drive)) / tanh(1 + k.drive);
        h.run(rng.b()); s += k.click * h.hp * exp(-tt / 0.004);
        s *= vel * min(1.0, tt / 0.0004);
        b.add(i0 + i, s, s);
    }
}
static void snare(Bus& b, D t, D vel, D tone, D noise, D dn, D bright) {
    long i0 = lround(t * SR), n = lround(dn * 6 * SR);
    D p1 = 0, p2 = 0; Svf hl, hr, bl, br; hl.set(1100, 0.7); hr.set(1100, 0.7); bl.set(bright, 0.7); br.set(bright, 0.7);
    for (long i = 0; i < n; i++) {
        D tt = i / SR; p1 += (188 + 110 * exp(-tt / 0.012)) / SR; p2 += (331 + 90 * exp(-tt / 0.01)) / SR;
        D body = (sin(TP * p1) + 0.55 * sin(TP * p2)) * exp(-tt / 0.075) * tone;
        hl.run(rng.b()); hr.run(rng.b()); bl.run(hl.hp); br.run(hr.hp);
        D e = (0.75 * exp(-tt / dn) + 0.6 * exp(-tt / 0.012)) * noise, m = 0.5 * (bl.lp + br.lp);
        D l = body + (0.65 * m + 0.5 * bl.lp) * e, r = body + (0.65 * m + 0.5 * br.lp) * e;
        D a = vel * min(1.0, tt / 0.0003);
        b.add(i0 + i, tanh(1.4 * l) * a * 0.8, tanh(1.4 * r) * a * 0.8);
    }
}
static void hat(Bus& b, D t, D vel, D dec, D pan, D hpf = 7600) {
    static const D fr[6] = {205.3, 304.4, 369.6, 522.7, 540.0, 800.0};
    long i0 = lround(t * SR), n = lround(dec * 6 * SR);
    Osc o[6]; for (auto& x : o) x.ph = rng.u();
    Svf h1, h2; h1.set(hpf, 0.8); h2.set(hpf, 0.7);
    D tune = 1.72 * (1 + 0.01 * rng.b()), l = cos((pan + 1) * PI / 4), r = sin((pan + 1) * PI / 4);
    for (long i = 0; i < n; i++) {
        D tt = i / SR, s = 0; for (int k = 0; k < 6; k++) s += o[k].sqr(fr[k] * tune / SR);
        s = s / 6 * 0.9 + 0.55 * rng.b(); h1.run(s); h2.run(h1.hp);
        s = h2.hp * vel * exp(-tt / dec) * min(1.0, tt / 0.0004);
        b.add(i0 + i, s * l, s * r);
    }
}
static void crash(Bus& b, D t, D vel, D dec, bool rev = false) {
    long i0 = lround(t * SR), n = lround(dec * (rev ? 3.2 : 5) * SR);
    Svf a, c, e, f; a.set(3200, 0.6); c.set(3200, 0.6); e.set(11500, 0.6); f.set(11500, 0.6);
    Osc o[6]; static const D fr[6] = {411, 587, 743, 1012, 1187, 1613}; for (auto& x : o) x.ph = rng.u();
    for (long i = 0; i < n; i++) {
        D tt = i / SR, m = 0; for (int k = 0; k < 6; k++) m += o[k].sqr(fr[k] * 2.1 / SR);
        a.run(rng.b() + m * 0.07); c.run(rng.b() + m * 0.07); e.run(a.hp); f.run(c.hp);
        D env = rev ? pow((D)i / n, 3.0) * min(1.0, (n - i) / (0.004 * SR)) : exp(-tt / dec) * min(1.0, tt / 0.001);
        b.add(rev ? i0 - n + i : i0 + i, e.lp * env * vel, f.lp * env * vel);
    }
}
static void tom(Bus& b, D t, D vel, D f, D pan) {
    long i0 = lround(t * SR), n = lround(0.7 * SR); D ph = 0, l = cos((pan + 1) * PI / 4), r = sin((pan + 1) * PI / 4);
    for (long i = 0; i < n; i++) {
        D tt = i / SR; ph += f * (1 + 0.9 * exp(-tt / 0.035)) / SR;
        D s = tanh(1.6 * (sin(TP * ph) * exp(-tt / 0.16) + 0.1 * rng.b() * exp(-tt / 0.02))) * vel;
        b.add(i0 + i, s * l, s * r);
    }
}

// ---------------------------------------------------------------- effects sounds
static void riser(Bus& b, D t, D dur, D vel, D f0, D f1, D tone = 0) {      // filtered noise that opens up
    long i0 = lround(t * SR), n = lround(dur * SR); Svf a, c; Osc o1, o2;
    for (long i = 0; i < n; i++) {
        D x = (D)i / n;
        if ((i & 31) == 0) { D f = f0 * pow(f1 / f0, x); a.set(f, 1.6); c.set(f * 1.06, 1.6); }
        a.run(rng.b()); c.run(rng.b());
        D e = pow(x, 1.8) * vel * min(1.0, (n - i) / (0.01 * SR)), f = 110 * pow(2.0, 3 * x) / SR;
        D s = tone > 0 ? tone * (o1.saw(f) + o2.saw(f * 1.012)) * 0.3 : 0;
        b.add(i0 + i, (a.bp + s) * e, (c.bp - s * 0.6) * e);
    }
}
static void boom(Bus& b, D t, D vel, D f0, D f1, D dec) {                     // sub impact
    long i0 = lround(t * SR), n = lround(dec * 5 * SR); D ph = 0; One lp; lp.set(900);
    for (long i = 0; i < n; i++) {
        D tt = i / SR; ph += (f1 + (f0 - f1) * exp(-tt / 0.22)) / SR;
        D s = tanh(1.5 * sin(TP * ph)) * exp(-tt / dec) + 1.4 * lp.lp(rng.b()) * exp(-tt / 0.18);
        s *= vel * min(1.0, tt / 0.002); b.add(i0 + i, s, s);
    }
}
static void ping(Bus& b, D t, D f, D vel, D pan) {                            // radar ping
    long i0 = lround(t * SR), n = lround(1.2 * SR); D ph = 0, l = cos((pan + 1) * PI / 4), r = sin((pan + 1) * PI / 4);
    for (long i = 0; i < n; i++) {
        D tt = i / SR; ph += f * (1 - 0.02 * tt) / SR;
        D s = (sin(TP * ph) + 0.25 * sin(TP * 2.756 * ph) * exp(-tt / 0.05)) * exp(-tt / 0.16) * min(1.0, tt / 0.003) * vel;
        b.add(i0 + i, s * l, s * r);
    }
}
static void zap(Bus& b, D t, D vel, D f0, D f1, D dur, D pan) {               // laser
    long i0 = lround(t * SR), n = lround(dur * SR); D ph = 0, l = cos((pan + 1) * PI / 4), r = sin((pan + 1) * PI / 4);
    for (long i = 0; i < n; i++) {
        D x = (D)i / n; ph += f1 * pow(f0 / f1, exp(-x * 5)) / SR;
        D s = tanh(2 * sin(TP * ph + 1.5 * sin(TP * ph * 0.5))) * exp(-x * 4) * vel; b.add(i0 + i, s * l, s * r);
    }
}
static void wind(Bus& b, D t, D dur, D vel, D lo, D hi) {                     // slow random band-pass noise
    long i0 = lround(t * SR), n = lround(dur * SR); Svf a, c; D m1 = 0.4, m2 = 0.6, t1 = 0.5, t2 = 0.5;
    for (long i = 0; i < n; i++) {
        if (i % 40000 == 0) { t1 = rng.u(); t2 = rng.u(); }
        m1 += (t1 - m1) * 0.00003; m2 += (t2 - m2) * 0.00003;
        if ((i & 63) == 0) { a.set(lo * pow(hi / lo, m1), 2.2); c.set(lo * pow(hi / lo, m2), 2.2); }
        a.run(rng.b()); c.run(rng.b());
        D e = vel * smooth(i / (2.5 * SR)) * smooth((n - i) / (3.0 * SR));
        b.add(i0 + i, a.bp * e * (0.5 + m2), c.bp * e * (0.5 + m1));
    }
}

// ---------------------------------------------------------------- bus effects
static void duck(Bus& b, const vector<D>& k, D depth, D hold, D rel) {         // side-chain from the kick times
    vector<float> g(b.n(), 1.f);
    for (D t : k) {
        long i0 = lround((t - 0.004) * SR), n = lround((hold + rel + 0.004) * SR);
        for (long i = 0; i < n; i++) {
            long j = i0 + i; if (j < 0 || j >= b.n()) continue;
            D tt = i / SR, v = tt < 0.004 ? 1 - depth * tt / 0.004 : 1 - depth * (1 - smooth((tt - 0.004 - hold) / rel));
            g[j] = min(g[j], (float)v);
        }
    }
    for (long i = 0; i < b.n(); i++) { b.L[i] *= g[i]; b.R[i] *= g[i]; }
}
static void pingpong(const Bus& in, Bus& out, D time, D fb, D lpf, D hpf, D gain) {
    long d = lround(time * SR); vector<float> l(d, 0), r(d, 0); long p = 0;
    One a, c, e, f; a.set(lpf); c.set(lpf); e.set(hpf); f.set(hpf);
    for (long i = 0; i < in.n(); i++) {
        D yl = l[p], yr = r[p]; D m = 0.5 * (in.L[i] + in.R[i]);
        D fl = a.lp(yl); fl -= e.lp(fl); D fr = c.lp(yr); fr -= f.lp(fr);
        l[p] = (float)(m + fb * fr); r[p] = (float)(fb * fl + 0.0 * m);
        if (++p >= d) p = 0;
        out.add(i, gain * (yl + 0.15 * yr), gain * (yr + 0.15 * yl));
    }
}
struct Reverb {                                                                // 16-line feedback delay network
    D size = 1, rt = 3, damp = 5200, pre = 0.02, low = 140;
    void run(const Bus& in, Bus& out, D gain, D gate = 0, const vector<D>* gt = nullptr) const {
        static const D ms[16] = {29.7, 33.1, 37.9, 41.3, 44.9, 49.1, 53.3, 58.7, 62.3, 67.1, 71.9, 76.1, 81.7, 86.3, 91.9, 97.3};
        const int N = 16; vector<vector<float>> d(N); long len[N], w = 0; D g[N], z[N] = {0}, h[N] = {0}, lfo[N];
        for (int k = 0; k < N; k++) {
            len[k] = lround(ms[k] * size * 0.001 * SR); d[k].assign(len[k] + 400, 0);
            g[k] = pow(10.0, -3.0 * ms[k] * size * 0.001 / rt); lfo[k] = k * 0.37;
        }
        long pd = max(1L, lround(pre * SR)); vector<float> pl(pd, 0), pr(pd, 0); long pp = 0;
        vector<float> ap[2][4]; static const D am[4] = {4.77, 3.59, 12.73, 9.31}; long ai[2][4] = {{0}};
        for (int c = 0; c < 2; c++) for (int k = 0; k < 4; k++) ap[c][k].assign(lround(am[k] * (c ? 1.07 : 1) * 0.001 * SR), 0);
        D cd = 1 - exp(-TP * damp / SR), cl = 1 - exp(-TP * low / SR), s = 1 / sqrt((D)N); size_t gi = 0; D last = -9;
        for (long i = 0; i < in.n(); i++) {
            D x[2] = {pl[pp], pr[pp]}; pl[pp] = in.L[i]; pr[pp] = in.R[i]; if (++pp >= pd) pp = 0;
            for (int c = 0; c < 2; c++) for (int k = 0; k < 4; k++) {
                auto& v = ap[c][k]; long& q = ai[c][k]; D y = v[q], u = x[c] + 0.62 * y; v[q] = (float)u; x[c] = y - 0.62 * u; if (++q >= (long)v.size()) q = 0;
            }
            D r[N];
            for (int k = 0; k < N; k++) {
                if ((i & 31) == 0) lfo[k] += 32 * (0.31 + 0.043 * k) / SR;
                long L = (long)d[k].size(); D off = len[k] + (k & 1 ? 26 * sin(TP * lfo[k]) : 0), rp = w - off;
                long ri = (long)floor(rp); D fr = rp - ri; ri = ((ri % L) + L) % L; long r2 = ri + 1 < L ? ri + 1 : 0;
                D y = d[k][ri] + fr * (d[k][r2] - d[k][ri]);
                z[k] += cd * (y - z[k]); h[k] += cl * (z[k] - h[k]); r[k] = (z[k] - h[k]) * g[k];
            }
            for (int st = 1; st < N; st <<= 1) for (int a = 0; a < N; a += st << 1) for (int e = a; e < a + st; e++) { D u = r[e], v = r[e + st]; r[e] = u + v; r[e + st] = u - v; }
            for (int k = 0; k < N; k++) { long L = (long)d[k].size(); d[k][w % L] = (float)(r[k] * s + 0.35 * x[k & 1] * ((k >> 1) & 1 ? -1 : 1)); }
            D l = 0, rr = 0; for (int k = 0; k < N; k += 2) { l += z[k] * (k & 2 ? -1 : 1); rr += z[k + 1] * (k & 2 ? -1 : 1); }
            w++;
            D gg = gain;
            if (gate > 0 && gt) {                                              // gated: only for a moment after each hit
                D t = i / SR; while (gi < gt->size() && (*gt)[gi] <= t) last = (*gt)[gi++];
                D e = t - last; gg *= e < gate ? 1 : max(0.0, 1 - (e - gate) / 0.05);
            }
            out.add(i, l * gg, rr * gg);
        }
    }
};
static void mixInto(Bus& dst, const Bus& src, D g) { for (long i = 0; i < min(dst.n(), src.n()); i++) { dst.L[i] += (float)(src.L[i] * g); dst.R[i] += (float)(src.R[i] * g); } }
static void automate(Bus& b, D bar, const vector<std::pair<D, D>>& pts) {       // mix level in dB, {bar, dB}, linear between points
    size_t k = 0; for (long i = 0; i < b.n(); i++) { D x = i / SR / bar; while (k + 1 < pts.size() && pts[k + 1].first <= x) k++; D v = pts[k].second; if (k + 1 < pts.size()) v = lerp(v, pts[k + 1].second, clampd((x - pts[k].first) / (pts[k + 1].first - pts[k].first), 0, 1)); float g = (float)db(v); b.L[i] *= g; b.R[i] *= g; }
}
static void report(const char* name, const Bus& b) {
    D s = 0, pk = 0; long act = 0; for (long i = 0; i < b.n(); i++) { D e = b.L[i] * b.L[i] + b.R[i] * b.R[i]; pk = max(pk, (D)max(fabsf(b.L[i]), fabsf(b.R[i]))); if (e > 1e-7) { s += e; act++; } }
    printf("    %-8s peak %6.1f dB   rms %6.1f dB\n", name, 20 * log10(pk + 1e-9), 10 * log10(s / max(1L, 2 * act) + 1e-12));
}

// ---------------------------------------------------------------- mastering and file output
static void writeWav(const string& path, const vector<D>& L, const vector<D>& R) {
    FILE* f = fopen(path.c_str(), "wb"); if (!f) { printf("cannot write %s\n", path.c_str()); exit(1); }
    uint32_t n = (uint32_t)L.size(), data = n * 6, sr = (uint32_t)FS; auto u32 = [&](uint32_t v) { fwrite(&v, 4, 1, f); }; auto u16 = [&](uint16_t v) { fwrite(&v, 2, 1, f); };
    fwrite("RIFF", 1, 4, f); u32(36 + data); fwrite("WAVEfmt ", 1, 8, f); u32(16); u16(1); u16(2); u32(sr); u32(sr * 6); u16(6); u16(24); fwrite("data", 1, 4, f); u32(data);
    for (uint32_t i = 0; i < n; i++) for (int c = 0; c < 2; c++) {
        D x = (c ? R[i] : L[i]) * 8388607.0 + (rng.u() - rng.u()); int32_t v = (int32_t)lround(clampd(x, -8388607, 8388607)); uint8_t q[3] = {(uint8_t)v, (uint8_t)(v >> 8), (uint8_t)(v >> 16)}; fwrite(q, 1, 3, f);
    }
    fclose(f);
}
struct Eq { D f, g, q; int type; };                                            // type 0 low shelf, 1 bell, 2 high shelf
static void eq(Bus& b, const Eq& e) {
    D A = pow(10, e.g / 40), w = TP * e.f / SR, cs = cos(w), al = sin(w) / (2 * e.q), b0, b1, b2, a0, a1, a2, sa = 2 * sqrt(A) * al;
    if (e.type == 1) { b0 = 1 + al * A; b1 = -2 * cs; b2 = 1 - al * A; a0 = 1 + al / A; a1 = -2 * cs; a2 = 1 - al / A; }
    else { D s = e.type == 0 ? 1 : -1; b0 = A * ((A + 1) - s * (A - 1) * cs + sa); b1 = s * 2 * A * ((A - 1) - s * (A + 1) * cs); b2 = A * ((A + 1) - s * (A - 1) * cs - sa); a0 = (A + 1) + s * (A - 1) * cs + sa; a1 = -s * 2 * ((A - 1) + s * (A + 1) * cs); a2 = (A + 1) + s * (A - 1) * cs - sa; }
    for (auto* v : {&b.L, &b.R}) { D x1 = 0, x2 = 0, y1 = 0, y2 = 0; for (auto& s : *v) { D x = s, y = (b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2) / a0; x2 = x1; x1 = x; y2 = y1; y1 = y; s = (float)y; } }
}
static void master(Bus& m, const string& path, D drive, const vector<Eq>& eqs, D fadeIn, D fadeOut) {
    for (auto& e : eqs) eq(m, e);
    Svf h1, h2, xo; h1.set(27, 0.7); h2.set(27, 0.7); xo.set(120, 0.6); D env = 0;   // sub-sonic cut, mono bass, glue compressor
    D g = db(drive), at = 1 - exp(-1 / (0.012 * SR)), re = 1 - exp(-1 / (0.16 * SR));
    for (long i = 0; i < m.n(); i++) {
        h1.run(m.L[i] * g); h2.run(m.R[i] * g); D l = h1.hp, r = h2.hp, mid = 0.5 * (l + r), sd = 0.5 * (l - r);
        xo.run(sd); sd = xo.hp; D p = mid * mid + sd * sd; env += (p > env ? at : re) * (p - env);
        D lv = 10 * log10(env + 1e-12), over = lv + 15, gr = over > 0 ? -over * 0.42 : 0, k = db(gr + 1.5);
        l = (mid + sd) * k; r = (mid - sd) * k;
        auto clip = [](D x) { D a = fabs(x); return a < 0.7 ? x : (x > 0 ? 1 : -1) * (0.7 + 0.3 * tanh((a - 0.7) / 0.3)); };
        m.L[i] = (float)clip(l); m.R[i] = (float)clip(r);
    }
    const int T = 95; vector<D> h(T); D sum = 0;                                 // decimation filter (Blackman-windowed sinc)
    for (int k = 0; k < T; k++) { D x = k - (T - 1) / 2.0, w = 0.42 - 0.5 * cos(TP * k / (T - 1)) + 0.08 * cos(2 * TP * k / (T - 1)), fc = 0.465 / OS; h[k] = (x == 0 ? 2 * fc : sin(TP * fc * x) / (PI * x)) * w; sum += h[k]; }
    for (auto& v : h) v /= sum;
    long n = m.n() / OS; vector<D> L(n), R(n);
    for (long i = 0; i < n; i++) { D a = 0, c = 0; for (int k = 0; k < T; k++) { long j = i * OS + k - T / 2; if (j >= 0 && j < m.n()) { a += h[k] * m.L[j]; c += h[k] * m.R[j]; } } L[i] = a; R[i] = c; }
    const D ceil = db(-1.2); long la = lround(0.003 * FS); vector<D> gain(n, 1), mn(n, 1);   // look-ahead limiter
    for (long i = 0; i < n; i++) { D p = max(fabs(L[i]), fabs(R[i])); gain[i] = p > ceil ? ceil / p : 1; }
    for (long i = 0; i < n; i++) { D v = 1; for (long j = i; j < min(n, i + la); j++) v = min(v, gain[j]); mn[i] = v; }
    D z = 1, rel = 1 - exp(-1 / (0.09 * FS)), z2 = 1, sm = 1 - exp(-1 / (0.0008 * FS)), maxgr = 0;
    for (long i = 0; i < n; i++) { z = mn[i] < z ? mn[i] : z + rel * (mn[i] - z); z2 += sm * (z - z2); D k = min(z2, gain[i]); maxgr = min(maxgr, 20 * log10(k)); D t = i / FS, f = smooth(t / fadeIn) * smooth((n / FS - t) / fadeOut); L[i] *= k * f; R[i] *= k * f; }
    writeWav(path, L, R); printf("    limiter max %.1f dB -> %s\n", maxgr, path.c_str());
}

// =====================================================================================================================
//  01  EVENT HORIZON
// =====================================================================================================================
static void eventHorizon(const string& path) {
    const D bpm = 90, bt = 60 / bpm, bar = 4 * bt, s16 = bt / 4; const int bars = 48; const D total = bars * bar + 3.5;
    size_t n = (size_t)(total * SR); Bus dr, bs, pd, ar, ld, fx, sn, rv, mix; for (auto* b : {&dr, &bs, &pd, &ar, &ld, &fx, &sn, &rv, &mix}) b->init(n);
    vector<D> kt; auto T = [&](D b, D x) { return b * bar + x * bt; };                // bar (from 0), beat
    // lament bass C - Bb - Ab - G, two bars each
    const vector<vector<int>> ch = {{48, 55, 62, 63, 70}, {53, 58, 62, 65, 67}, {51, 55, 60, 63, 70}, {50, 55, 60, 65, 67}};
    const vector<int> last = {50, 55, 59, 65, 68}; const int root[4] = {36, 34, 32, 31};
    const vector<vector<int>> as = {{60, 63, 67, 70, 74, 75, 79}, {58, 62, 65, 67, 70, 74, 77}, {60, 63, 67, 68, 70, 75, 79}, {59, 62, 65, 67, 68, 74, 77}};
    const int ap[16] = {0, 2, 4, 1, 3, 5, 2, 4, 0, 2, 4, 1, 3, 5, 6, 4};

    Patch pad; pad.nosc = 7; pad.det = 0.17; pad.width = 0.95; pad.amp = {0.9, 2, 0.85, 1.6}; pad.fil = {1.6, 3, 0.6, 1.5}; pad.fc = 260; pad.oct = 2.4; pad.q = 0.75; pad.hp = 150;
    Patch arp; arp.nosc = 2; arp.det = 0.07; arp.sq = 0.35; arp.amp = {0.002, 0.16, 0.12, 0.09}; arp.fil = {0.001, 0.11, 0.05, 0.08}; arp.fc = 420; arp.oct = 3.2; arp.q = 1.5; arp.width = 0.35; arp.hp = 190;
    Patch bass; bass.nosc = 2; bass.det = 0.06; bass.sq = 0.5; bass.sub = 0; bass.sine = 0.9; bass.amp = {0.004, 0.3, 0.55, 0.06}; bass.fil = {0.003, 0.16, 0.15, 0.06}; bass.fc = 130; bass.oct = 3.1; bass.q = 1.1; bass.width = 0.12; bass.drive = 0.8;
    Patch lead; lead.nosc = 3; lead.det = 0.11; lead.sq = 0.3; lead.amp = {0.05, 0.6, 0.75, 0.35}; lead.fil = {0.09, 0.9, 0.55, 0.35}; lead.fc = 700; lead.oct = 2.2; lead.q = 0.9; lead.width = 0.45; lead.vib = 0.16; lead.glide = 0.045; lead.hp = 220;
    Patch stab = pad; stab.amp = {0.006, 0.5, 0.55, 0.3}; stab.fil = {0.004, 0.5, 0.35, 0.3}; stab.fc = 520; stab.oct = 2.9; stab.hp = 200;

    auto chordAt = [&](int b) { return ((b % 8) / 2); };
    // pads: whole piece, opening slowly
    for (int b = 0; b < 46; b += 2) {
        int c = chordAt(b); D open = b < 4 ? 0.5 : b < 12 ? 0.85 : b < 20 ? 1.15 : b < 24 ? 1.6 : b < 40 ? 1.5 : 0.9;
        if (c == 3) { chord(pd, T(b, 0), bar * 0.98, ch[3], 0.62, pad, open); chord(pd, T(b + 1, 0), bar * 0.98, last, 0.62, pad, open); }
        else chord(pd, T(b, 0), 2 * bar * 0.97, ch[c], 0.62, pad, open);
    }
    // sixteenth-note arpeggio
    for (int b = 2; b < 45; b++) {
        if (b == 23) continue;
        D cut = b < 4 ? 0.55 : b < 12 ? lerp(0.7, 1.4, (b - 4) / 8.0) : b < 20 ? 1.5 : b < 23 ? lerp(1.5, 3.2, (b - 20) / 3.0) : b < 40 ? 2.0 : lerp(1.5, 0.5, (b - 40) / 5.0);
        for (int s = 0; s < 16; s++) {
            int c = chordAt(b), m = as[c][ap[s]]; if (c == 3 && (b & 1) == 0 && m == 59) m = 60;
            D v = (s % 4 == 0 ? 1.0 : s % 2 ? 0.62 : 0.78) * (b < 4 ? 0.7 : 1); voice(ar, T(b, 0) + s * s16, s16 * 0.8, m, v, arp, 0.5 * sin(s * 1.7), -1, cut);
            if (b >= 24 && b < 40 && s % 2 == 0) voice(ar, T(b, 0) + s * s16, s16 * 0.7, m + 12, v * 0.35, arp, -0.5 * sin(s * 1.7), -1, cut);
        }
    }
    // bass: long notes, then pulses, then a gallop
    for (int b = 4; b < 44; b++) {
        int r = root[chordAt(b)];
        if (b < 12) { if (b % 2 == 0) { Patch q = bass; q.amp = {0.05, 2, 0.8, 0.4}; q.fil = {0.4, 2, 0.3, 0.4}; q.oct = 1.4; voice(bs, T(b, 0), 2 * bar * 0.96, r, 0.8, q); } }
        else if (b < 20) for (int s = 0; s < 16; s += 2) voice(bs, T(b, 0) + s * s16, s16 * 1.6, r, s % 4 ? 0.82 : 0.95, bass, 0, -1, 0.9 + 0.05 * (b - 12));
        else if (b >= 24 && b < 40) { static const int st[8] = {0, 3, 4, 6, 8, 11, 12, 14}, oc[8] = {0, 0, 12, 0, 0, 0, 12, 0}; for (int k = 0; k < 8; k++) voice(bs, T(b, 0) + st[k] * s16, s16 * 1.7, r + oc[k], oc[k] ? 0.7 : 1, bass, 0, -1, b < 32 ? 1.5 : 1.9); }
        else if (b >= 40) voice(bs, T(b, 0), bar * 0.95, r, 0.7, bass, 0, -1, 0.7);
    }
    // melody: two eight-bar phrases {midi, beats}
    typedef vector<std::pair<int, D>> Line;
    const Line A = {{67, 3}, {72, 1}, {74, 2}, {75, 2}, {74, 3}, {72, 1}, {70, 4}, {72, 3}, {70, 1}, {67, 2}, {75, 2}, {74, 3}, {72, 1}, {71, 4}};
    const Line B = {{67, 1}, {72, 1}, {75, 2}, {79, 3}, {77, 1}, {77, 2}, {74, 2}, {70, 2}, {74, 2}, {75, 3}, {79, 1}, {84, 3}, {82, 1}, {80, 2}, {79, 2}, {77, 1}, {74, 1}, {71, 2}};
    auto sing = [&](const Line& l, int b0, D vel, int tr, D cut) { D x = 0; int prev = -1; for (auto& e : l) { voice(ld, T(b0, x), e.second * bt * 0.93, e.first + tr, vel, lead, 0, prev < 0 ? e.first + tr : prev, cut); prev = e.first + tr; x += e.second; } };
    sing(A, 12, 0.8, 0, 0.9); sing(A, 24, 0.95, 0, 1.4); sing(B, 32, 1.0, 0, 1.7); sing(B, 32, 0.4, -12, 1.2);
    { const Line C = {{67, 3}, {72, 1}, {75, 4}, {74, 4}, {70, 4}}; sing(C, 40, 0.7, 0, 0.8); }
    // big chords in the drop
    for (int b = 24; b < 40; b++) { int c = chordAt(b); auto& v = (c == 3 && (b & 1)) ? last : ch[c]; chord(pd, T(b, 0), bt * 1.3, v, 0.62, stab, 1.2); chord(pd, T(b, 2.5), bt * 0.9, v, 0.5, stab, 1.1); if (b & 1) chord(pd, T(b, 3.5), bt * 0.45, v, 0.45, stab, 1.0); }
    // drums, half-time
    Kick K; K.f1 = 46; K.ta = 0.26; K.drive = 1.6; K.click = 0.3;
    auto drums = [&](int b0, int b1, bool full) {
        for (int b = b0; b < b1; b++) {
            vector<int> ks = full ? (b & 1 ? vector<int>{0, 3, 6, 10} : vector<int>{0, 3, 10}) : vector<int>{0, 10};
            for (int s : ks) { D t = T(b, 0) + s * s16; kick(dr, t, s ? 0.86 : 1, K); kt.push_back(t); }
            snare(sn, T(b, 2), 1, 0.75, 0.95, 0.15, 9500); if (full && b % 4 == 3) { snare(sn, T(b, 3.5), 0.45, 0.6, 0.8, 0.08, 9000); snare(sn, T(b, 3.75), 0.6, 0.6, 0.8, 0.08, 9000); }
            for (int s = 0; s < 16; s++) { if (!full && s % 2) continue; D v = (s % 4 == 0 ? 0.34 : s % 2 ? 0.17 : 0.27) * (0.9 + 0.2 * rng.u()); hat(dr, T(b, 0) + s * s16 + (s % 2 ? 0.006 : 0), v, s % 8 == 6 ? 0.11 : 0.032, 0.3 * sin(s * 2.1)); }
            if (full && b % 8 == 7) for (int k = 0; k < 6; k++) tom(dr, T(b, 1) + k * s16 * 2 / 1.5, 0.5, 170 - 18 * k, -0.6 + 0.24 * k);
        }
    };
    drums(12, 20, false); drums(24, 40, true);
    crash(fx, T(12, 0), 0.3, 0.9); crash(fx, T(24, 0), 0.5, 1.3); crash(fx, T(32, 0), 0.42, 1.2); crash(fx, T(40, 0), 0.34, 1.6);
    crash(fx, T(12, 0), 0.22, 0.8, true); crash(fx, T(24, 0), 0.4, 1.0, true); crash(fx, T(32, 0), 0.3, 0.7, true);
    riser(fx, T(20, 0), 4 * bar - 0.12, 0.55, 260, 9000, 0.35); boom(fx, T(24, 0), 0.8, 95, 32.7, 1.1); boom(fx, T(4, 0), 0.45, 80, 32.7, 1.2); boom(fx, T(40, 0), 0.6, 90, 32.7, 1.3);
    for (int k = 0; k < 16; k++) snare(sn, T(22, 0) + k * bt / 2 * (k < 8 ? 1 : 1), 0.16 + 0.022 * k, 0.5, 0.8, 0.06, 7000 + 300 * k);
    for (int b = 0; b < 44; b += 2) if (b < 12 || b >= 40 || b == 20 || b == 22) ping(fx, T(b, 1), 1567.98, 0.16, b % 4 ? 0.5 : -0.5);
    { Patch q; q.nosc = 1; q.sine = 1; q.amp = {2.5, 4, 1, 3}; q.fil = {2, 3, 1, 3}; q.fc = 90; q.oct = 0.6; voice(bs, 0, 4 * bar, 24 + 12, 0.55, q); }
    printf("  buses\n"); report("drums", dr); report("snare", sn); report("bass", bs); report("pad", pd); report("arp", ar); report("lead", ld); report("fx", fx);

    duck(bs, kt, 0.75, 0.05, 0.20); duck(pd, kt, 0.55, 0.05, 0.30); duck(ar, kt, 0.35, 0.03, 0.2);
    Bus dl; dl.init(n); { Bus s; s.init(n); mixInto(s, ar, 0.5); mixInto(s, ld, 0.42); mixInto(s, fx, 0.0); pingpong(s, dl, bt * 0.75, 0.46, 4200, 320, 0.75); }
    { Bus s; s.init(n); for (int b = 0; b < 44; b += 2) if (b < 12 || b >= 40 || b == 20 || b == 22) ping(s, T(b, 1), 1567.98, 0.2, 0); pingpong(s, dl, bt * 0.75, 0.68, 3000, 500, 0.8); }
    { Bus s; s.init(n); mixInto(s, pd, 0.5); mixInto(s, ld, 0.55); mixInto(s, ar, 0.35); mixInto(s, sn, 0.33); mixInto(s, fx, 0.4); mixInto(s, dl, 0.4); Reverb r; r.size = 1.5; r.rt = 4.6; r.damp = 5200; r.pre = 0.03; r.run(s, rv, 0.55); duck(rv, kt, 0.35, 0.03, 0.25); }
    mixInto(mix, dr, db(-3.5)); mixInto(mix, sn, db(-5.0)); mixInto(mix, bs, db(-7.5)); mixInto(mix, pd, db(-7.0)); mixInto(mix, ar, db(-9.5)); mixInto(mix, ld, db(-10.0)); mixInto(mix, fx, db(-7.0)); mixInto(mix, dl, db(-10.5)); mixInto(mix, rv, db(-7.0));
    automate(mix, bar, {{0, -4.5}, {4, -4.5}, {11.9, -3}, {12, -1.8}, {19.9, -1.5}, {20, -4}, {23.8, -2.5}, {24, 0}, {40, 0}, {40.5, -2.5}, {48, -2.5}});
    // the fall: from bar 45 the whole mix slows to a stop and sinks in pitch (red-shift)
    { long i0 = lround(T(44, 2) * SR); D pos = i0, len = 2.9 * bar * SR; Bus c = mix; for (long i = i0; i < mix.n(); i++) { D u = clampd((i - i0) / len, 0, 1), sp = pow(1 - u, 1.25); pos += sp; long j = (long)pos; D f = pos - j; D g = smooth((1 - u) / 0.12); if (j + 1 < c.n()) { mix.L[i] = (float)(g * (c.L[j] + f * (c.L[j + 1] - c.L[j]))); mix.R[i] = (float)(g * (c.R[j] + f * (c.R[j + 1] - c.R[j]))); } } }
    { Bus e, er; e.init(n); er.init(n); boom(e, T(46, 3.4), 0.55, 70, 30, 1.3); Reverb r; r.size = 1.6; r.rt = 5; r.run(e, er, 0.3); mixInto(mix, e, 0.6); mixInto(mix, er, 0.8); }
    master(mix, path, 2.2, {{70, -1.0, 0.7, 0}, {300, -1.5, 0.8, 1}, {2600, 1.5, 0.6, 1}, {5200, 5.0, 0.6, 2}}, 0.6, 2.0);
}

// =====================================================================================================================
//  02  LIGHTSPEED
// =====================================================================================================================
static void lightspeed(const string& path) {
    const D bpm = 174, bt = 60 / bpm, bar = 4 * bt, s16 = bt / 4; const int bars = 92; const D total = bars * bar + 4;
    size_t n = (size_t)(total * SR); Bus dr, sn, bs, sb, pd, ar, ld, fx, rv, dl, mix; for (auto* b : {&dr, &sn, &bs, &sb, &pd, &ar, &ld, &fx, &rv, &dl, &mix}) b->init(n);
    vector<D> kt, st; auto T = [&](D b, D x) { return b * bar + x * bt; };
    const vector<vector<int>> ch = {{55, 58, 62, 65, 69}, {55, 58, 62, 65, 67}, {57, 60, 62, 65, 67}, {57, 60, 64, 65, 69}}; const int root[4] = {31, 27, 29, 26};
    const vector<vector<int>> as = {{67, 70, 74, 77, 81, 82}, {67, 70, 74, 75, 79, 82}, {69, 72, 74, 77, 79, 84}, {69, 72, 74, 76, 81, 84}};
    auto C = [&](int b) { return (b % 8) / 2; };

    Patch pad; pad.nosc = 7; pad.det = 0.19; pad.width = 1; pad.amp = {0.5, 1.5, 0.85, 0.9}; pad.fil = {0.8, 2, 0.6, 0.9}; pad.fc = 420; pad.oct = 2.4; pad.hp = 220; pad.q = 0.75;
    Patch stab = pad; stab.amp = {0.004, 0.22, 0.25, 0.16}; stab.fil = {0.002, 0.2, 0.25, 0.15}; stab.fc = 650; stab.oct = 3.3; stab.hp = 260; stab.q = 0.9;
    Patch arp; arp.nosc = 2; arp.det = 0.09; arp.sq = 0.5; arp.amp = {0.0015, 0.09, 0.08, 0.06}; arp.fil = {0.001, 0.07, 0.05, 0.05}; arp.fc = 700; arp.oct = 3; arp.q = 1.3; arp.width = 0.5; arp.hp = 420;
    Patch lead; lead.nosc = 5; lead.det = 0.15; lead.sq = 0.2; lead.amp = {0.012, 0.4, 0.7, 0.2}; lead.fil = {0.02, 0.5, 0.6, 0.2}; lead.fc = 1100; lead.oct = 2.2; lead.width = 0.7; lead.vib = 0.12; lead.vibDelay = 0.22; lead.glide = 0.02; lead.hp = 300;

    for (int b = 0; b < 90; b += 2) { D o = b < 8 ? 0.6 + 0.08 * b : b < 16 ? 1.5 : b < 40 ? 1.0 : b < 52 ? 1.1 : b < 56 ? 1.8 : b < 80 ? 1.2 : 0.8; chord(pd, T(b, 0), 2 * bar * 0.97, ch[C(b)], (b >= 16 && b < 40) || (b >= 56 && b < 80) ? 0.42 : 0.68, pad, o); }
    // arpeggio in groups of three sixteenths against the beat
    for (int b = 0; b < 88; b++) {
        if (b == 15 || b == 55) continue; bool drop = (b >= 16 && b < 40) || (b >= 56 && b < 80);
        D cut = b < 16 ? lerp(0.45, 1.8, b / 16.0) : b < 40 ? 1.2 : b < 52 ? 0.8 : b < 56 ? lerp(1, 2.6, (b - 52) / 4.0) : b < 80 ? 1.6 : lerp(1.3, 0.4, (b - 80) / 8.0);
        for (int s = 0; s < 16; s++) { int k = (b % 2) * 16 + s, q = k % 3 == 0 ? (k / 3) % 6 : (k % 3 == 1 ? (k / 3 + 2) % 6 : -1); if (q < 0 && !drop) continue; if (q < 0) q = (k / 3 + 4) % 6; D v = k % 3 == 0 ? 0.95 : 0.5; voice(ar, T(b, 0) + s * s16, s16 * 0.8, as[C(b)][q] + (drop && k % 3 == 0 ? 12 : 0), v * (drop ? 0.62 : 0.9), arp, 0.7 * sin(k * 1.3), -1, cut); }
    }
    // reese bass and sub: two-bar phrase {step, length, transpose}
    const int ph[7][3] = {{0, 5, 0}, {6, 3, 0}, {10, 4, 12}, {14, 2, 7}, {16, 6, 0}, {23, 3, 0}, {27, 4, 10}};
    auto reese = [&](D t, D dur, D m, D vel, D phase, D open) {
        long i0 = lround(t * SR), N = lround((dur + 0.03) * SR); Osc o[4]; for (auto& x : o) x.ph = rng.u(); Svf a, c, a2, c2, nl, nr, hl, hr; hl.set(95, 0.7); hr.set(95, 0.7); D f = mtof(m + 12) / SR;
        for (long i = 0; i < N; i++) {
            D tt = i / SR; if ((i & 15) == 0) { D l = 0.5 + 0.5 * sin(TP * (phase + tt * bpm / 60 / 2)); D fc = 260 * pow(2.0, open * (0.7 + 2.3 * l * l)); a.set(fc, 1.3); c.set(fc * 1.05, 1.3); a2.set(fc, 0.6); c2.set(fc * 1.05, 0.6); nl.set(420 * pow(2.0, 2.2 * (1 - l)), 1.2); nr.set(500 * pow(2.0, 2.2 * (1 - l)), 1.2); }
            D w = o[0].saw(f * 1.0085), x = o[1].saw(f * 0.9925), y = o[2].saw(f * 1.003), z = o[3].saw(f * 0.5); D l = 0.5 * w + 0.35 * y + 0.35 * z, r = 0.5 * x + 0.35 * y + 0.35 * z;
            l = tanh(2.4 * l); r = tanh(2.4 * r); a.run(l); a2.run(a.lp); c.run(r); c2.run(c.lp); nl.run(a2.lp); nr.run(c2.lp); l = a2.lp - 0.6 * nl.bp * nl.k; r = c2.lp - 0.6 * nr.bp * nr.k; hl.run(l); hr.run(r);
            D e = vel * min(1.0, tt / 0.004) * min(1.0, max(0.0, (dur + 0.03 - tt) / 0.03)); bs.add(i0 + i, tanh(1.5 * hl.hp) * e, tanh(1.5 * hr.hp) * e);
        }
    };
    auto subn = [&](D t, D dur, D m, D vel) { long i0 = lround(t * SR), N = lround((dur + 0.02) * SR); D p = 0, f = mtof(m) / SR; for (long i = 0; i < N; i++) { D tt = i / SR; p += f; D e = vel * min(1.0, tt / 0.006) * min(1.0, max(0.0, (dur + 0.02 - tt) / 0.02)), s = tanh(1.25 * sin(TP * p)) * e; sb.add(i0 + i, s, s); } };
    for (int b = 16; b < 80; b += 2) {
        if (b >= 40 && b < 56) continue; int r = root[C(b)]; bool two = b >= 56, var = (b % 8) == 6;
        for (int k = 0; k < 7; k++) { if (var && k == 6) continue; D t = T(b, 0) + ph[k][0] * s16; int tr = ph[k][2]; D du = ph[k][1] * s16 * 0.96; reese(t, du, r + tr, 0.9, 0.13 * k + (two ? 0.3 : 0), two ? 1.25 : 1.0); subn(t, du, r + (tr >= 10 ? 12 : tr == 7 ? 7 : 0), 0.95); }
        if (var) for (int k = 0; k < 4; k++) { D t = T(b + 1, 3) + k * s16; reese(t, s16 * 0.8, r + (k % 2 ? 12 : 0), 0.9, 0.2 * k, 1.5); subn(t, s16 * 0.8, r + 12, 0.8); }
    }
    for (int b = 40; b < 52; b += 2) { subn(T(b, 0), 2 * bar * 0.95, root[C(b)] + 12, 0.42); } for (int b = 4; b < 12; b += 2) subn(T(b, 0), 2 * bar * 0.95, root[C(b)] + 12, 0.35);
    // chord stabs
    const int sp[8] = {0, 3, 6, 10, 14, 18, 22, 26};
    for (int b = 16; b < 80; b += 2) { if (b >= 40 && b < 56) continue; for (int k = 0; k < 8; k++) { if (b < 24 && k > 4) continue; chord(pd, T(b, 0) + sp[k] * s16, s16 * 1.5, ch[C(b)], k % 3 ? 0.62 : 0.8, stab, b < 24 ? 0.9 : b < 40 ? 1.2 : 1.5); } }
    // melody
    typedef vector<std::pair<int, D>> Line; const Line A = {{74, 1.5}, {77, 1.5}, {79, 1}, {81, 3}, {79, 1}, {82, 2}, {81, 1}, {79, 1}, {77, 2}, {79, 2}, {84, 1.5}, {82, 1.5}, {81, 1}, {79, 3}, {77, 1}, {76, 1.5}, {77, 1.5}, {81, 1}, {74, 4}};
    auto sing = [&](int b0, D vel, D cut, int tr) { D x = 0; int prev = -1; for (auto& e : A) { voice(ld, T(b0, x), e.second * bt * 0.92, e.first + tr, vel, lead, 0, prev < 0 ? e.first + tr : prev, cut); prev = e.first + tr; x += e.second; } };
    sing(32, 0.8, 1.2, 0); sing(64, 0.95, 1.6, 0); sing(72, 0.95, 1.8, 0); sing(72, 0.4, 1.2, -12);
    { D x = 0; for (auto& e : A) { fm(ld, T(40, x), 2.2, e.first, 0.34, 3.5, 2.2, 0.9, 0.12, 0.35 * sin(x)); fm(ld, T(40, x), 1.6, e.first - 12, 0.16, 1.0, 1.0, 0.8, 0.3, 0); x += e.second; } }
    { D x = 0; int k = 0; for (auto& e : A) { if (k++ > 9) break; fm(ld, T(48, x), 2.0, e.first + 12, 0.2, 3.5, 2.0, 0.7, 0.1, -0.4 * sin(x)); x += e.second; } }
    // drums: two-step with ghost notes
    Kick K; K.f0 = 210; K.f1 = 52; K.tp = 0.02; K.ta = 0.12; K.hold = 0.035; K.click = 0.4; K.drive = 1.8;
    auto beat = [&](int b, int lv) {
        vector<int> ks = b % 2 ? vector<int>{0, 7, 10} : vector<int>{0, 10}; for (int s : ks) { D t = T(b, 0) + s * s16; kick(dr, t, s == 7 ? 0.7 : 1, K); kt.push_back(t); }
        for (int s : {4, 12}) { D t = T(b, 0) + s * s16; snare(sn, t, 1, 0.95, 1, 0.095, 11000); st.push_back(t); }
        for (int s : {7, 9, 15}) if (rng.u() < 0.75) snare(sn, T(b, 0) + s * s16 + 0.004, 0.13 + 0.08 * rng.u(), 0.5, 0.8, 0.04, 8000);
        for (int s = 0; s < 16; s++) { D sw = s % 2 ? 0.008 : 0, v = (s % 4 == 2 ? 0.36 : s % 2 ? 0.13 : 0.24) * (0.85 + 0.3 * rng.u()); hat(dr, T(b, 0) + s * s16 + sw, v, s % 4 == 2 ? 0.055 : 0.022, 0.25 * sin(s * 1.9 + b)); }
        if (lv > 1) for (int s = 0; s < 16; s += 4) hat(dr, T(b, 0) + s * s16, 0.26, 0.2, 0.35, 5200);
        if (b % 8 == 7) for (int s : {13, 14, 15}) snare(sn, T(b, 0) + s * s16, 0.3 + 0.12 * (s - 13), 0.8, 0.9, 0.05, 9000);
    };
    for (int b = 4; b < 15; b++) for (int s = 0; s < 16; s++) hat(dr, T(b, 0) + s * s16 + (s % 2 ? 0.008 : 0), (s % 4 == 2 ? 0.26 : 0.12) * smooth((b - 3) / 8.0), s % 4 == 2 ? 0.05 : 0.02, 0.3 * sin(s * 1.9));
    for (int b = 8; b < 15; b++) { D t = T(b, 0); kick(dr, t, 0.6, K); kt.push_back(t); if (b >= 12) { t = T(b, 2); kick(dr, t, 0.6, K); kt.push_back(t); } }
    for (int b = 16; b < 40; b++) beat(b, b < 32 ? 1 : 2); for (int b = 56; b < 80; b++) beat(b, 2);
    for (int b = 80; b < 84; b++) { for (int s = 0; s < 16; s++) hat(dr, T(b, 0) + s * s16, (s % 4 == 2 ? 0.2 : 0.09) * (1 - (b - 80) / 4.0), 0.03, 0.3 * sin(s * 1.9)); kick(dr, T(b, 0), 0.5, K); kt.push_back(T(b, 0)); }
    for (int b = 48; b < 55; b++) { int dv = b < 52 ? 4 : b < 54 ? 8 : 16; for (int k = 0; k < dv; k++) snare(sn, T(b, 4.0 * k / dv), 0.12 + 0.05 * (b - 48) + 0.05 * k / dv, 0.6, 0.8, 0.045, 5000 + 700 * (b - 48)); }
    // transitions
    riser(fx, T(8, 0), 7.9 * bar, 0.5, 300, 9500, 0.3); riser(fx, T(48, 0), 7.9 * bar, 0.55, 250, 10500, 0.4); riser(fx, T(30, 0), 1.95 * bar, 0.25, 900, 9000);
    for (int b : {16, 24, 32, 56, 64, 72}) { crash(fx, T(b, 0), b == 16 || b == 56 ? 0.5 : 0.32, 0.9); crash(fx, T(b, 0), 0.25, 0.4, true); } crash(fx, T(40, 0), 0.4, 1.6); crash(fx, T(80, 0), 0.45, 1.8);
    boom(fx, T(16, 0), 0.6, 110, 36, 0.6); boom(fx, T(56, 0), 0.7, 110, 36, 0.7); boom(fx, T(40, 0), 0.5, 100, 34, 1.2); boom(fx, T(80, 0), 0.6, 100, 34, 1.4);
    for (int k = 0; k < 4; k++) { ping(fx, T(15, k), k == 3 ? 1760 : 880, 0.3, 0); ping(fx, T(55, k), k == 3 ? 1760 : 880, 0.3, 0); }
    for (int b : {19, 23, 27, 31, 59, 63, 67, 71, 75}) zap(fx, T(b, 2.5), 0.13, 3800, 160, 0.22, b % 8 == 3 ? 0.6 : -0.6);
    zap(fx, T(80, 0), 0.22, 2600, 40, 2.6, 0);
    printf("  buses\n"); report("drums", dr); report("snare", sn); report("reese", bs); report("sub", sb); report("pad", pd); report("arp", ar); report("lead", ld); report("fx", fx);

    duck(bs, kt, 0.8, 0.045, 0.08); duck(sb, kt, 0.85, 0.05, 0.08); duck(pd, kt, 0.5, 0.03, 0.14); duck(ar, kt, 0.3, 0.02, 0.1); duck(bs, st, 0.45, 0.03, 0.07);
    { Bus s; s.init(n); mixInto(s, ar, 0.5); mixInto(s, ld, 0.45); mixInto(s, pd, 0.12); pingpong(s, dl, bt * 0.75, 0.42, 5000, 420, 0.7); }
    { Bus s; s.init(n); mixInto(s, pd, 0.45); mixInto(s, ld, 0.5); mixInto(s, ar, 0.3); mixInto(s, sn, 0.2); mixInto(s, fx, 0.4); mixInto(s, dl, 0.35); Reverb r; r.size = 1.25; r.rt = 3.2; r.damp = 6500; r.pre = 0.018; r.low = 260; r.run(s, rv, 0.55); duck(rv, kt, 0.4, 0.03, 0.12); }
    mixInto(mix, dr, db(-3.0)); mixInto(mix, sn, db(-3.0)); mixInto(mix, bs, db(-10.5)); mixInto(mix, sb, db(-9.0)); mixInto(mix, pd, db(-9.0)); mixInto(mix, ar, db(-11.0)); mixInto(mix, ld, db(-10.0)); mixInto(mix, fx, db(-8.0)); mixInto(mix, dl, db(-10.0)); mixInto(mix, rv, db(-8.5));
    automate(mix, bar, {{0, -4}, {8, -3}, {15.8, -1.5}, {16, 0}, {39.9, 0}, {40, -3.5}, {52, -3}, {55.8, -1.5}, {56, 0}, {80, 0}, {80.5, -2}, {92, -2}});
    master(mix, path, 2.4, {{300, -1.5, 0.8, 1}, {3500, 1.0, 0.6, 1}, {6500, 3.0, 0.6, 2}}, 0.3, 3.0);
}

// =====================================================================================================================
//  03  TITAN AFTER DARK
// =====================================================================================================================
static void titan(const string& path) {
    const D bpm = 108, bt = 60 / bpm, bar = 4 * bt, s16 = bt / 4; const int bars = 59; const D total = bars * bar + 3;
    size_t n = (size_t)(total * SR); Bus dr, sn, bs, pd, ar, br, ep, fx, rv, dl, mix; for (auto* b : {&dr, &sn, &bs, &pd, &ar, &br, &ep, &fx, &rv, &dl, &mix}) b->init(n);
    vector<D> kt, st; auto T = [&](D b, D x) { return b * bar + x * bt; };
    // E Dorian: Em9 - A13 - Cmaj9(#11) - Bm7 / Dadd9; one upper voice moves at a time
    const vector<vector<int>> ch = {{52, 55, 59, 62, 66}, {52, 55, 59, 61, 66}, {52, 55, 59, 62, 66}, {54, 57, 59, 62, 66}}; const vector<int> last = {54, 57, 62, 64, 69}; const int root[4] = {28, 33, 36, 35};
    const vector<vector<int>> as = {{64, 67, 71, 74, 78, 79}, {64, 67, 69, 73, 76, 78}, {64, 67, 71, 74, 78, 79}, {62, 66, 69, 74, 78, 81}};
    auto C = [&](int b) { return (b % 8) / 2; }; auto R = [&](int b) { return C(b) == 3 && (b & 1) ? 38 : root[C(b)]; }; auto V = [&](int b) -> const vector<int>& { return C(b) == 3 && (b & 1) ? last : ch[C(b)]; };

    Patch pad; pad.nosc = 5; pad.det = 0.16; pad.width = 0.95; pad.amp = {0.7, 2, 0.85, 1.4}; pad.fil = {1.2, 2.5, 0.55, 1.3}; pad.fc = 300; pad.oct = 2.3; pad.hp = 170; pad.q = 0.75;
    Patch bass; bass.nosc = 2; bass.det = 0.05; bass.sq = 0.55; bass.sine = 0.8; bass.amp = {0.003, 0.16, 0.35, 0.04}; bass.fil = {0.002, 0.11, 0.1, 0.04}; bass.fc = 170; bass.oct = 3.2; bass.q = 1.4; bass.width = 0.1; bass.drive = 0.7;
    Patch brass; brass.nosc = 4; brass.det = 0.1; brass.sq = 0.12; brass.sine = 0.25; brass.amp = {0.09, 1.2, 0.8, 0.7}; brass.fil = {0.22, 1.4, 0.5, 0.6}; brass.fc = 420; brass.oct = 2.6; brass.poles = 2; brass.q = 0.8; brass.width = 0.45; brass.vib = 0.14; brass.vibRate = 5.0; brass.vibDelay = 0.45; brass.glide = 0.05; brass.hp = 140; brass.bend = -0.35; brass.bendT = 0.06;
    Patch arp; arp.nosc = 2; arp.det = 0.08; arp.sq = 0.4; arp.amp = {0.002, 0.14, 0.1, 0.08}; arp.fil = {0.001, 0.09, 0.05, 0.07}; arp.fc = 600; arp.oct = 3; arp.q = 1.4; arp.width = 0.4; arp.hp = 330;
    Patch stab = pad; stab.nosc = 7; stab.amp = {0.004, 0.3, 0.3, 0.2}; stab.fil = {0.003, 0.28, 0.25, 0.2}; stab.fc = 600; stab.oct = 2.9; stab.hp = 240;

    wind(fx, 0, 11 * bar, 0.5, 220, 1500); wind(fx, T(32, 0), 9 * bar, 0.3, 260, 1700); wind(fx, T(51, 0), 7 * bar + 3, 0.5, 220, 1300);
    { Patch q; q.nosc = 2; q.det = 0.05; q.sine = 1; q.amp = {2, 4, 0.9, 2}; q.fil = {2, 4, 0.7, 2}; q.fc = 110; q.oct = 1.2; voice(bs, 0, 8 * bar, 28, 0.34, q); voice(bs, 0, 8 * bar, 40, 0.24, q); voice(bs, T(56, 0), 2 * bar, 28, 0.42, q); chord(pd, T(56, 0), 2.1 * bar, ch[0], 0.6, pad, 0.8); fm(ep, T(56, 0), 5, 90, 0.12, 3.5, 1.4, 1.8, 0.12, 0.4); fm(ep, T(56, 1.5), 5, 95, 0.09, 3.5, 1.4, 1.8, 0.12, -0.4); }
    for (int b = 0; b < 56; b++) { bool sp = C(b) == 3; if (!sp && (b & 1)) continue; D o = b < 8 ? 0.8 : b < 16 ? 1.0 : b < 32 ? 1.15 : b < 40 ? 1.0 : b < 52 ? 1.35 : 0.8; chord(pd, T(b, 0), (sp ? 1 : 2) * bar * 0.97, V(b), b >= 52 ? 0.55 : 0.66, pad, o); }
    // sixteenth-note octave bass
    for (int b = 8; b < 52; b++) { if (b >= 32 && b < 40) { if (b % 2 == 0) { Patch q = bass; q.amp = {0.05, 2, 0.8, 0.4}; q.fil = {0.3, 2, 0.3, 0.3}; q.oct = 1.4; voice(bs, T(b, 0), (C(b) == 3 ? 1 : 2) * bar * 0.95, root[C(b)], 0.75, q); if (C(b) == 3) voice(bs, T(b + 1, 0), bar * 0.95, 38, 0.75, q); } continue; }
        D cut = b < 16 ? lerp(0.35, 1.1, (b - 8) / 8.0) : b < 32 ? 1.15 : 1.5; for (int s = 0; s < 16; s++) { bool hi = s % 4 == 2; voice(bs, T(b, 0) + s * s16, s16 * 0.78, R(b) + (hi ? 12 : 0), (s % 4 == 0 ? 0.95 : hi ? 0.8 : 0.66), bass, 0, -1, cut); } }
    // brass theme
    typedef vector<std::pair<int, D>> Line;
    const Line A = {{71, 3}, {76, 1}, {78, 4}, {76, 3}, {73, 1}, {71, 4}, {71, 2}, {74, 1}, {76, 1}, {78, 2}, {79, 2}, {78, 3}, {76, 1}, {74, 4}};
    const Line B = {{71, 2}, {76, 1}, {78, 1}, {83, 4}, {81, 2}, {79, 1}, {78, 1}, {76, 4}, {79, 3}, {78, 1}, {76, 2}, {74, 2}, {74, 2}, {73, 1}, {71, 1}, {76, 4}};
    auto sing = [&](const Line& l, int b0, D vel, D cut, int tr) { D x = 0; int prev = -1; for (auto& e : l) { voice(br, T(b0, x), e.second * bt * 0.95, e.first + tr, vel * (0.9 + 0.1 * rng.u()), brass, 0, prev < 0 ? e.first + tr : prev, cut); prev = e.first + tr; x += e.second; } };
    sing(A, 0, 0.72, 0.8, 0); sing(A, 24, 0.85, 1.15, 0); sing(B, 32, 0.8, 0.95, 0); sing(B, 32, 0.35, 0.7, -12); sing(B, 40, 1.0, 1.5, 0); sing(B, 40, 0.42, 1.0, -12);
    { const Line E = {{71, 3}, {76, 1}, {78, 8}}; sing(E, 52, 0.6, 0.7, 0); }
    // arpeggio, glassy FM keys and stabs
    const int pt[16] = {0, 2, 3, 1, 4, 2, 5, 3, 0, 2, 3, 1, 4, 5, 3, 2};
    for (int b = 12; b < 52; b++) { if (b == 39) continue; D cut = b < 16 ? 0.7 : b < 32 ? 1.1 : b < 40 ? 0.7 : 1.6, g = b >= 32 && b < 40 ? 0.6 : 1; for (int s = 0; s < 16; s++) { int m = as[C(b)][pt[s]]; if (C(b) == 3 && !(b & 1) && m == 74) m = 71; voice(ar, T(b, 0) + s * s16, s16 * 0.75, m, g * (s % 4 == 0 ? 0.9 : s % 2 ? 0.5 : 0.7), arp, 0.6 * sin(s * 1.6), -1, cut); } }
    for (int b = 4; b < 56; b++) { if (b >= 16 && b < 24) { } auto& v = V(b); D g = b < 16 ? 0.17 : b < 32 ? 0.14 : b < 40 ? 0.2 : 0.13; if (b % 2 == 0) for (size_t k = 1; k < v.size(); k++) fm(ep, T(b, 0) + 0.012 * k, 3.4, v[k] + 12, g, 1.0, 1.6, 1.5, 0.5, 0.5 * (k % 2 ? 1 : -1)); if (b % 4 == 3) { fm(ep, T(b, 2), 2.5, 90, g * 0.6, 3.5, 1.4, 1.0, 0.12, 0.6); fm(ep, T(b, 2.75), 2.5, 86, g * 0.5, 3.5, 1.4, 1.0, 0.12, -0.6); } }
    for (int b = 16; b < 52; b++) { if (b >= 32 && b < 40) continue; for (D x : {0.5, 1.75, 2.5}) chord(pd, T(b, x), s16 * 1.4, V(b), b < 32 ? 0.46 : 0.6, stab, b < 32 ? 0.9 : 1.3); }
    // drums
    Kick K; K.f0 = 180; K.f1 = 48; K.ta = 0.17; K.hold = 0.04; K.click = 0.32; K.drive = 1.5;
    auto beat = [&](int b, bool full) { for (int q = 0; q < 4; q++) { D t = T(b, q); kick(dr, t, 1, K); kt.push_back(t); hat(dr, T(b, q + 0.5), 0.42, 0.095, 0.2); }
        for (int q : {1, 3}) { snare(sn, T(b, q), 1, 0.85, 1, 0.13, 9000); st.push_back(T(b, q)); } for (int s = 0; s < 16; s++) hat(dr, T(b, 0) + s * s16, (s % 4 == 0 ? 0.2 : s % 2 ? 0.13 : 0.1) * (0.85 + 0.3 * rng.u()), 0.024, -0.3);
        if (full) { snare(sn, T(b, 3.75), 0.22, 0.5, 0.8, 0.05, 8000); if (b & 1) { D t = T(b, 3.5); kick(dr, t, 0.75, K); kt.push_back(t); } } if (b % 8 == 7) for (int k = 0; k < 8; k++) tom(dr, T(b, 2) + k * s16, 0.62, k < 3 ? 210 : k < 6 ? 150 : 100, -0.6 + 0.17 * k); };
    for (int b = 8; b < 16; b++) for (int s = 0; s < 16; s++) hat(dr, T(b, 0) + s * s16, (s % 4 == 2 ? 0.26 : 0.11) * smooth((b - 7) / 6.0), s % 4 == 2 ? 0.06 : 0.02, 0.2 * sin(s * 1.0));
    for (int b = 12; b < 16; b++) for (int q = 0; q < 4; q++) { D t = T(b, q); if (b == 15 && q > 1) continue; kick(dr, t, 0.7, K); kt.push_back(t); }
    for (int b = 16; b < 32; b++) beat(b, b >= 24); for (int b = 40; b < 52; b++) beat(b, true);
    for (int k = 0; k < 6; k++) { tom(dr, T(15, 2.5) + k * s16, 0.6, 220 - 24 * k, -0.6 + 0.24 * k); tom(dr, T(39, 2.5) + k * s16, 0.65, 220 - 24 * k, 0.6 - 0.24 * k); } for (int k = 0; k < 8; k++) snare(sn, T(38, 0) + k * bt, 0.14 + 0.05 * k, 0.6, 0.8, 0.07, 6000 + 500 * k);
    riser(fx, T(36, 0), 3.95 * bar, 0.45, 260, 9000, 0.25); riser(fx, T(14, 0), 1.95 * bar, 0.28, 400, 8000);
    for (int b : {16, 24, 40, 48}) { crash(fx, T(b, 0), b == 16 || b == 40 ? 0.42 : 0.3, 1.1); crash(fx, T(b, 0), 0.24, 0.6, true); } crash(fx, T(32, 0), 0.32, 1.6); crash(fx, T(52, 0), 0.36, 1.8); boom(fx, T(40, 0), 0.6, 100, 41.2, 0.9); boom(fx, T(16, 0), 0.45, 100, 41.2, 0.8); boom(fx, T(52, 0), 0.5, 90, 41.2, 1.4);
    printf("  buses\n"); report("drums", dr); report("snare", sn); report("bass", bs); report("pad", pd); report("arp", ar); report("brass", br); report("keys", ep); report("fx", fx);

    duck(bs, kt, 0.78, 0.04, 0.17); duck(pd, kt, 0.5, 0.04, 0.24); duck(ar, kt, 0.3, 0.03, 0.18); duck(ep, kt, 0.25, 0.03, 0.2);
    { Bus s; s.init(n); mixInto(s, ar, 0.5); mixInto(s, br, 0.4); mixInto(s, ep, 0.4); pingpong(s, dl, bt * 0.75, 0.45, 4200, 350, 0.72); }
    { Bus s; s.init(n); mixInto(s, pd, 0.45); mixInto(s, br, 0.8); mixInto(s, ep, 0.7); mixInto(s, ar, 0.3); mixInto(s, fx, 0.35); mixInto(s, dl, 0.4); Reverb r; r.size = 1.6; r.rt = 5.2; r.damp = 4800; r.pre = 0.035; r.low = 200; r.run(s, rv, 0.55); duck(rv, kt, 0.35, 0.03, 0.22); }
    { Bus g; g.init(n); Reverb r; r.size = 0.9; r.rt = 1.8; r.damp = 7500; r.pre = 0.004; r.low = 220; r.run(sn, g, 1.0, 0.2, &st); mixInto(sn, g, 0.55); }                  // gated snare
    mixInto(mix, dr, db(-3.5)); mixInto(mix, sn, db(-5.0)); mixInto(mix, bs, db(-7.5)); mixInto(mix, pd, db(-9.0)); mixInto(mix, ar, db(-11.0)); mixInto(mix, br, db(-8.5)); mixInto(mix, ep, db(-6.0)); mixInto(mix, fx, db(-9.0)); mixInto(mix, dl, db(-10.0)); mixInto(mix, rv, db(-7.0));
    automate(mix, bar, {{0, -4}, {8, -4}, {15.8, -2}, {16, -0.8}, {31.9, -0.5}, {32, -3.5}, {39.8, -2}, {40, 0}, {52, 0}, {52.5, -3}, {59, -3}});
    master(mix, path, 2.2, {{70, -1.0, 0.7, 0}, {300, -1.5, 0.8, 1}, {2600, 1.5, 0.6, 1}, {5200, 4.6, 0.6, 2}}, 0.5, 3.5);
}

int main(int argc, char** argv) {
    if (argc < 2) { printf("usage: %s <output folder> [1|2|3]\n", argv[0]); return 1; }
    string d = string(argv[1]) + "/"; int only = argc > 2 ? atoi(argv[2]) : 0;
    if (!only || only == 1) { printf("01 EVENT HORIZON\n"); rng = Rng(20261224); eventHorizon(d + "01 Event Horizon.wav"); }
    if (!only || only == 2) { printf("02 LIGHTSPEED\n"); rng = Rng(174); lightspeed(d + "02 Lightspeed.wav"); }
    if (!only || only == 3) { printf("03 TITAN AFTER DARK\n"); rng = Rng(1655); titan(d + "03 Titan After Dark.wav"); }
    return 0;
}
