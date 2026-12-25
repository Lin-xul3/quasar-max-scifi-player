/*
 * qz_font.js  -  the lettering of QUASAR: a single-line vector alphabet drawn for this player.
 *
 * Wide, rounded shapes in the spirit of 1970s spacecraft lettering. A glyph is "width|path;path", points are x,y on a grid
 * where the capital height is 10. Corners are rounded automatically; "!" keeps a corner sharp, "*" closes a path.
 * Anything outside the alphabet (Chinese titles, accents) falls back to a system font.
 */

const GLYPHS = {
    A: "9|0,0 0,10 9,10 9,0;0,4 9,4", B: "9|0,5.2! 0,10! 8.2,10 8.2,5.2 *;0,0! 0,5.2! 9,5.2 9,0 *", C: "9|9,7.4 9,10 0,10 0,0 9,0 9,2.6",
    D: "9|0,0! 0,10! 9,10 9,0 *", E: "8.4|8.4,10 0,10! 0,0! 8.4,0;0,5.1 7.2,5.1", F: "8.2|8.2,10 0,10! 0,0;0,5.1 7,5.1",
    G: "9|9,7.6 9,10 0,10 0,0 9,0 9,4.8! 5.2,4.8", H: "9|0,0 0,10;9,0 9,10;0,5.1 9,5.1", I: "0|0,0 0,10", J: "7.6|7.6,10 7.6,0 0,0 0,2.8",
    K: "8.6|0,0 0,10;8.2,10 2.4,5.1! 8.6,0;0,5.1 2.4,5.1", L: "8|0,10 0,0! 8,0", M: "11|0,0 0,10! 5.5,3.6! 11,10! 11,0", N: "9|0,0 0,10! 9,0! 9,10",
    O: "9|0,0 0,10 9,10 9,0 *", P: "8.8|0,0 0,10! 8.8,10 8.8,4.2 0,4.2!", Q: "9|0,0 0,10 9,10 9,0 *;5.6,3 9.8,-1.2",
    R: "8.8|0,0 0,10! 8.8,10 8.8,4.4 0,4.4!;4.8,4.4 8.8,0", S: "8.8|8.8,7.8 8.8,10 0,10 0,5.1 8.8,5.1 8.8,0 0,0 0,2.2", T: "9|0,10 9,10;4.5,10 4.5,0",
    U: "9|0,10 0,0 9,0 9,10", V: "9.2|0,10 4.6,0! 9.2,10", W: "13|0,10 3.3,0! 6.5,8.4! 9.7,0! 13,10", X: "9|0,0 9,10;0,10 9,0",
    Y: "9|0,10 4.5,4.8! 9,10;4.5,4.8 4.5,0", Z: "8.8|0,10 8.8,10! 0,0! 8.8,0",
    0: "8|0,0 0,10 8,10 8,0 *", 1: "3.4|0,7.6 3.4,10! 3.4,0", 2: "8|0,7.8 0,10 8,10 8,5.1 0,5.1 0,0! 8,0", 3: "8|0,10 8,10 8,0 0,0;2,5.1 8,5.1",
    4: "8|0,10 0,3.8 8,3.8;8,10 8,0", 5: "8|8,10 0,10! 0,5.4! 8,5.4 8,0 0,0", 6: "8|7.6,10 0,10 0,0 8,0 8,5.4 0,5.4!", 7: "8|0,10 8,10! 2.8,0",
    8: "8|0,0 0,10 8,10 8,0 *;0,5.2 8,5.2", 9: "8|8,4.6! 0,4.6 0,10 8,10 8,0 0.4,0",
    ".": "0|0,0 0,0.5", ",": "1|1,0.6 0,-1.8", ":": "0|0,2 0,2.5;0,7 0,7.5", ";": "1|1,0.6 0,-1.8;1,6 1,6.5", "'": "0|0,10 0,7.4", "\"": "3|0,10 0,7.4;3,10 3,7.4",
    "-": "5|0,5.1 5,5.1", "_": "8|0,-1 8,-1", "+": "6|0,5 6,5;3,2 3,8", "=": "6|0,3.4 6,3.4;0,6.6 6,6.6", "/": "5.6|0,-1 5.6,11", "\\": "5.6|0,11 5.6,-1", "|": "0|0,-1 0,11",
    "(": "2.8|2.8,11 0,8.4 0,1.6 2.8,-1", ")": "2.8|0,11 2.8,8.4 2.8,1.6 0,-1", "[": "2.6|2.6,11 0,11! 0,-1! 2.6,-1", "]": "2.6|0,11 2.6,11! 2.6,-1! 0,-1",
    "<": "5|5,9 0,5! 5,1", ">": "5|0,9 5,5! 0,1", "!": "0|0,10 0,3;0,0 0,0.5", "?": "7.6|0,7.6 0,10 7.6,10 7.6,5.2 3.8,5.2 3.8,3;3.8,0 3.8,0.5",
    "&": "9|9,0 1.6,7 1.6,10 6.6,10 6.6,7 0,4 0,0 6,0 9,4.6", "%": "10|0,10 0,6.4 3.4,6.4 3.4,10 *;6.6,0 6.6,3.6 10,3.6 10,0 *;8.6,10 1.4,0", "#": "8|2.4,0 3.4,10;5,0 6,10;0.6,3.2 7.4,3.2;1,6.8 7.8,6.8",
    "*": "5|2.5,4 2.5,9;0.4,5.2 4.6,7.8;0.4,7.8 4.6,5.2", "@": "10|7,3.4 3,3.4 3,6.8 7,6.8 7,3! 10,3 10,10 0,10 0,0 8,0", "·": "0|0,4.9 0,5.4", "×": "5|0,2.6 5,7.6;0,7.6 5,2.6", "°": "3|0,7 0,10 3,10 3,7 *", "→": "7|0,5 7,5;4,8 7,5! 4,2",
    "−": "6|0,5.1 6,5.1", "–": "7|0,5.1 7,5.1", "—": "10|0,5.1 10,5.1", "’": "0|0,10 0,7.4", "♭": "4.6|0,10 0,0! 4.6,3 4.6,5.4 0,5.4", "♯": "6|1.6,-0.6 1.6,10;4.4,0 4.4,10.6;0,2.8 6,3.8;0,6.2 6,7.2"
};

const parsed = {};
function glyph(c) {
    if (parsed[c]) return parsed[c];
    const src = GLYPHS[c];
    if (!src) return null;
    const cut = src.indexOf("|");
    const paths = src.substring(cut + 1).split(";").map(function (p) {
        const closed = p.indexOf("*") >= 0;
        const pts = p.replace("*", "").trim().split(/\s+/).map(function (q) {
            const sharp = q.indexOf("!") >= 0, xy = q.replace("!", "").split(",");
            return [parseFloat(xy[0]), parseFloat(xy[1]), sharp];
        });
        return { closed: closed, pts: pts };
    });
    return (parsed[c] = { w: parseFloat(src.substring(0, cut)), paths: paths });
}

function known(s) {
    for (const c of s.toUpperCase()) if (c != " " && !GLYPHS[c]) return false;
    return true;
}

// width of a line of vector lettering: size = capital height, track = extra space between letters (in units of 10 = capital height)
function measure(s, size, track) {
    const k = size / 10;
    let x = 0, n = 0;
    for (const c of s.toUpperCase()) {
        if (c == " ") { x += (5 + track) * k; continue; }
        const g = glyph(c);
        if (g) { x += (g.w + 3 + track) * k; n++; }
    }
    return Math.max(0, x - (3 + track) * k);
}

const ROUND = 2.7, KAPPA = 0.55;

function trace(mg, path, ox, oy, k) {
    const p = path.pts, n = p.length;
    const X = function (v) { return ox + v[0] * k; }, Y = function (v) { return oy - v[1] * k; };
    const cut = function (a, b, r) {                       // the point r away from a towards b
        const dx = b[0] - a[0], dy = b[1] - a[1], d = Math.sqrt(dx * dx + dy * dy) || 1;
        return [a[0] + dx / d * r, a[1] + dy / d * r];
    };
    const len = function (a, b) { return Math.hypot(b[0] - a[0], b[1] - a[1]); };
    const corner = function (a, v, b) {
        if (v[2]) { mg.line_to(X(v), Y(v)); return; }
        const r = Math.min(ROUND, len(a, v) * 0.5, len(v, b) * 0.5), s = cut(v, a, r), e = cut(v, b, r);
        const c1 = cut(v, a, r * (1 - KAPPA)), c2 = cut(v, b, r * (1 - KAPPA));
        mg.line_to(X(s), Y(s));
        mg.curve_to(X(c1), Y(c1), X(c2), Y(c2), X(e), Y(e));
    };
    if (path.closed) {
        const m = [(p[n - 1][0] + p[0][0]) / 2, (p[n - 1][1] + p[0][1]) / 2];
        mg.move_to(X(m), Y(m));
        for (let i = 0; i < n; i++) corner(p[(i + n - 1) % n], p[i], p[(i + 1) % n]);
        mg.close_path();
    } else {
        mg.move_to(X(p[0]), Y(p[0]));
        for (let i = 1; i < n - 1; i++) corner(p[i - 1], p[i], p[i + 1]);
        mg.line_to(X(p[n - 1]), Y(p[n - 1]));
    }
}

// draw a line of text with its baseline at y; returns the width
function draw(mg, s, x, y, size, track, weight) {
    const k = size / 10;
    let cx = x;
    for (const c of s.toUpperCase()) {
        if (c == " ") { cx += (5 + track) * k; continue; }
        const g = glyph(c);
        if (!g) continue;
        for (const p of g.paths) trace(mg, p, cx, y, k);
        cx += (g.w + 3 + track) * k;
    }
    mg.set_line_width(weight);
    mg.stroke();
    return cx - x - (3 + track) * k;
}

exports.known = known;
exports.measure = measure;
exports.draw = draw;
