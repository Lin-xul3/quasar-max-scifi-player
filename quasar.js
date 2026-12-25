/*
 * quasar.js  -  the control room of QUASAR (runs in [v8], Max 9)
 *
 * Once per video frame it reads what the gen~ analysis heard (buffer~ qz_tap), writes one row of the sound history that
 * all three worlds are built from, moves the time line, and tells the shaders and the audio engine what to do.
 * It also draws the interface (into a matrix, so it becomes part of the 3D picture) and handles mouse and keyboard.
 *
 * Inlet 0   messages (also from anywhere in Max through [send quasar]):
 *             play | pause | toggle | next | prev | track <n> | seek <0..1> | gravity <0..1> | vacuum <0..1> | glitch <0|1>
 *             world <0=auto|1|2|3> | volume <0..1> | loop | hud <0|1> | full <0|1> | add <file or folder> | record <0|1> | picture [path]
 * Inlet 1   bang from [jit.world] before every frame
 * Inlet 2   mouse from the view
 * Outlets   0 deck gen~   1 effects gen~   2 buffer~ A   3 buffer~ B   4 worlds   5 final picture   6 textures   7 window   8 audio on, recorder
 */

autowatch = 0;
inlets = 3;
outlets = 9;

const font = require("qz_font.js");
const scanner = require("qz_scan.js");
const me = this;

// ------------------------------------------------------------------------------------------------ constants
const BANDS = 64, COLS = 72, ROWS = 512, RATE = 60;        // sound history: 64 bands + 8 extra columns, 512 rows at 60 rows per second
const AUDIO = [".wav", ".aif", ".aiff", ".mp3", ".m4a", ".flac", ".aac", ".caf", ".mp4", ".ogg"];
const WORLDS = [null,
    { name: "SINGULARITY", how: "ANGLE = PITCH   DISTANCE = TIME", A: [1, 0.62, 0.25], B: [0.95, 0.22, 0.06], C: [1, 0.93, 0.82] },
    { name: "HYPERSPACE", how: "HEIGHT = PITCH   DEPTH = TIME", A: [0.35, 0.80, 1], B: [0.52, 0.24, 1], C: [0.92, 0.97, 1] },
    { name: "TITAN CITY", how: "ACROSS = PITCH   DEPTH = TIME", A: [1, 0.48, 0.16], B: [0.10, 0.85, 0.95], C: [1, 0.90, 0.74] }];
const PADS = [
    { id: "gravity", key: "Z", label: "GRAVITY", hint: "HOLD Z   TIME SLOWS DOWN, THE PITCH FALLS ONE OCTAVE" },
    { id: "vacuum", key: "X", label: "VACUUM", hint: "HOLD X   THE LOW END LEAVES THROUGH THE AIRLOCK" },
    { id: "glitch", key: "C", label: "GLITCH", hint: "HOLD C   THE BEAT REPEATS, SHORTER AND SHORTER" }];

// ------------------------------------------------------------------------------------------------ state
const tap = new Buffer("qz_tap");
const decks = [{ buf: new Buffer("qz_a"), tr: null, ready: false }, { buf: new Buffer("qz_b"), tr: null, ready: false }];
let tracks = [], cur = -1, live = 0;
let recording = false, recName = "", playing = false, loopOne = false, volume = 0.8, worldMode = 0, world = 1;
let jump = null, preloadIn = 0, scanJob = null, seekId = 0;
let pos = 0, tape = 0, lastClock = -1, stale = 99, waitPos = 0;
let waiting = 0, hideIn = 0, cleanIn = 0, last = 0, real = 0, music = 100, written = 6000, fps = 60;
const want = { gravity: 0, vacuum: 0, glitch: 0 }, now_ = { gravity: 0, vacuum: 0, glitch: 0 }, sent = {};
const S = new Float32Array(BANDS), own = new Float32Array(BANDS).fill(-24), tilt = new Float32Array(BANDS);
for (let i = 0; i < BANDS; i++) tilt[i] = i * 9 / 63 * 2.0;
let ref = -24, level = 0, bass = 0, kick = 0, snare = 0, hats = 0, power = 0, flash = 0;
let yaw = 0, pitch = 0, yawTo = 0, pitchTo = 0;
const row = new Float32Array(COLS), hist = new JitterMatrix("qz_histm", 1, "float32", COLS, ROWS), histData = new Float32Array(COLS * ROWS);
const waveM = new JitterMatrix("qz_wavem", 4, "float32", scanner.BINS, 1), waveData = new Float32Array(scanner.BINS * 4);
let waveOf = null, waveSeen = -1;

// view and interface
let focus = true, vw = 1280, vh = 720, dpi = 2, full = false, screenW = 1470, screenH = 956, started = false;
let quality = 0.7, slow = 0, mg = null, hud = null, mgClock = null, clockM = null, clockW = 0, clockH = 0, hudW = 0, hudH = 0, dirty = true, lastDraw = 0, lastText = "", hudMs = 0;
let shownTape = 1, zones = [], hover = null, hoverPos = -1, drag = null, idle = 0, letters = 1, ring = 1, hidden = false, message = "", messageT = 0;

function clamp(v, a, b) { return v < a ? a : (v > b ? b : v); }
function smooth(x) { x = clamp(x, 0, 1); return x * x * (3 - 2 * x); }
function ease(from, to, dt, t) { return from + (to - from) * (1 - Math.exp(-dt / t)); }
function root() { const f = me.patcher.filepath; return f ? f.substring(0, f.lastIndexOf("/") + 1) : ""; }
// changes made by the player itself (window size, full screen) must not make Max ask "save changes?"
function keepClean() { if (cleanIn <= 0 && !me.patcher.wind.dirty) cleanIn = 1.5; }
function say(s) { message = s; messageT = 4; dirty = true; }
function set(out, name, v) { const k = out + name; if (sent[k] !== v) { sent[k] = v; outlet(out, name, v); } }

// ------------------------------------------------------------------------------------------------ playlist
function isAudio(n) { const s = n.toLowerCase(); return AUDIO.some(function (e) { return s.endsWith(e); }); }
function makeTrack(path, meta) {
    const file = path.substring(path.lastIndexOf("/") + 1), base = file.replace(/\.[^.]+$/, "").replace(/^\d+[\s._-]+/, "").replace(/_/g, " ");
    meta = meta || {};
    return { path: path, file: file, title: meta.title || base, note: meta.note || "", bpm: meta.bpm || 0, offset: meta.offset || 0, world: meta.world || 0, type: file.substring(file.lastIndexOf(".") + 1).toUpperCase(), dur: 0, sr: 44100, wave: null, scanned: 0, loudest: 1 };
}
function readText(path) {
    const f = new File(path, "read"); if (!f.isopen) return "";
    let s = ""; while (f.position < f.eof) { const p = f.readstring(8000); if (!p) break; s += p; } f.close(); return s;
}
function addFolder(dir) {
    if (dir.charAt(dir.length - 1) != "/") dir += "/";
    const names = [], f = new Folder(dir); let meta = {};
    f.reset(); while (!f.end) { if (isAudio(f.filename) && f.filename.charAt(0) != ".") names.push(f.filename); f.next(); } f.close();
    try { const t = readText(dir + "tracks.json"); if (t) meta = JSON.parse(t); } catch (e) { post("quasar: tracks.json could not be read:", String(e), "\n"); }
    names.sort(); names.forEach(function (n) { tracks.push(makeTrack(dir + n, meta[n])); });
    return names.length;
}
function add() {                                             // files or folders, from the open dialog, drag and drop, or a message
    const path = arrayfromargs(arguments).join(" "), before = tracks.length;
    if (isAudio(path)) tracks.push(makeTrack(path)); else { try { addFolder(path); } catch (e) { } }
    if (tracks.length == before) { say("NO AUDIO FILE FOUND"); return; }
    say((tracks.length - before) + (tracks.length - before == 1 ? " TRACK ADDED" : " TRACKS ADDED")); track(before + 1);
}
function nextIndex(d) { return tracks.length ? (cur + d + tracks.length) % tracks.length : -1; }
function worldFor(i) { const t = tracks[i]; return worldMode || (t && t.world) || (i % 3) + 1; }

function load(d, i) {                                        // read a file into deck d; buffer~ answers with "loaded d"
    const k = decks[d]; if (scanJob && scanJob.deck == d) scanJob = null;
    k.tr = tracks[i]; k.ready = false; outlet(2 + d, "replace", k.tr.path);
}
function loaded(d) {
    const k = decks[d]; if (!k.tr) return; const n = k.buf.framecount(), ms = k.buf.length();
    if (n < 100) return;
    k.tr.sr = ms > 0 ? Math.round(n / ms * 1000) : 44100; k.tr.dur = n / k.tr.sr; k.tr.channels = k.buf.channelcount(); k.ready = true;
    outlet(0, d ? "srb" : "sra", k.tr.sr); if (d == live) goLive(true); dirty = true;
}
function grid() {                                            // tell the deck where the beats are
    const t = tracks[cur]; if (!t) return; const b = t.bpm > 0 ? t.bpm : 120; outlet(0, "beatlen", 60 / b * t.sr); outlet(0, "beatzero", t.offset * t.sr);
}
function goLive(first) { preloadIn = 1.5; waveSeen = -1; grid(); if (first && playing) audio(); }

function go(i, quick) {                                      // jump to track i through hyperspace
    if (i < 0 || i >= tracks.length) return; const d = 1 - live;
    if (jump && jump.phase == 2) jump = null;
    if (decks[d].tr !== tracks[i]) load(d, i);
    jump = { to: i, deck: d, t: 0, phase: 1, dur: quick || !playing ? 0.35 : 0.9, from: jump ? jump.amount : 0, amount: 0 };
    playing = true; audio(); dirty = true;
}
function swap() {
    live = jump.deck; cur = jump.to; world = worldFor(cur); outlet(0, live ? "cueb" : "cuea", 0); outlet(0, "deck", live);
    pos = 0; waitPos = 6; flash = 1; music = 100; written = 6000; histData.fill(0); own.fill(-24); ref = -24; yawTo = pitchTo = 0; colours(); goLive(false); jump.phase = 2; jump.t = 0; dirty = true;
}
function track(n) { go(Math.round(n) - 1, false); }
function next() { go(nextIndex(1), false); }
function prev() { if (pos > 3 * (tracks[cur] ? tracks[cur].sr : 44100)) seek(0); else go(nextIndex(-1), false); }

// ------------------------------------------------------------------------------------------------ transport and effects
function audio() { outlet(8, "on"); }
function stamp() { const d = new Date(), z = function (n) { return (n < 10 ? "0" : "") + n; }; return "quasar_" + d.getFullYear() + z(d.getMonth() + 1) + z(d.getDate()) + "_" + z(d.getHours()) + z(d.getMinutes()) + z(d.getSeconds()); }
function record(v) {                                         // what you hear, with the effects, before the volume control
    const on = v === undefined ? !recording : v > 0; if (on == recording) return; recording = on;
    if (on) { audio(); recName = stamp() + ".wav"; outlet(8, "rec", "samptype", "int24"); outlet(8, "rec", "open", root() + "recordings/" + recName); outlet(8, "rec", 1); say("RECORDING"); } else { outlet(8, "rec", 0); say("SAVED  RECORDINGS/" + recName.toUpperCase()); }
}
function play() { if (!tracks.length) return; playing = true; audio(); dirty = true; }
function pause() { playing = false; dirty = true; }
function toggle() { if (playing) pause(); else play(); }
function seek(x) { const t = tracks[cur]; if (!t || !t.dur) return; seekTo(clamp(x, 0, 0.9995) * t.dur * t.sr); }
function seekTo(p) { outlet(0, "seekto", p); outlet(0, "seekid", ++seekId % 100000); pos = p; waitPos = 3; dirty = true; }
function skip(sec) { const t = tracks[cur]; if (t && t.dur) seekTo(clamp(pos + sec * t.sr, 0, t.dur * t.sr * 0.9995)); }
function gravity(v) { want.gravity = clamp(v, 0, 1); dirty = true; }
function vacuum(v) { want.vacuum = clamp(v, 0, 1); dirty = true; }
function glitch(v) { want.glitch = v > 0 ? 1 : 0; dirty = true; }
function setvolume(v) { volume = clamp(v, 0, 1); outlet(1, "volume", volume); dirty = true; }
function loop() { loopOne = !loopOne; say(loopOne ? "LOOP ONE" : "LOOP ALL"); }
function setworld(n) { worldMode = clamp(Math.round(n), 0, 3); const w = worldFor(cur); if (w != world) { world = w; flash = Math.max(flash, 0.75); yawTo = pitchTo = 0; colours(); } dirty = true; }
function setfull(v) {
    full = v > 0; keepClean();
    if (full) { outlet(7, "full", "enable", 1); outlet(7, "full", "visible", 1); outlet(7, "full", "sendwindow", "idlemouse", 1); outlet(7, "full", "fsmenubar", 0); outlet(7, "full", "fullscreen", 1); }
    else { outlet(7, "full", "fullscreen", 0); hideIn = 0.9; }                                    // the window closes when it has shrunk
    resize(true);
}
function sethud(v) { hidden = !(v > 0); idle = 0; dirty = true; }
function picture() {                                         // save the current frame as a PNG
    const a = arrayfromargs(arguments).join(" "); outlet(6, "picture", a || root() + "recordings/" + stamp()); if (!a) say("PICTURE SAVED IN RECORDINGS");
}
function screen() { const a = arrayfromargs(arguments); if (a.length >= 4) { screenW = a[2] - a[0]; screenH = a[3] - a[1]; } }
function status() {                                          // one line about the state, to the Max console
    const t = tracks[cur]; post("quasar:", playing ? "playing" : "paused", "| track", cur + 1, "of", tracks.length, t ? t.title : "-", "| position", t ? (pos / t.sr).toFixed(2) : 0, "s | tempo", t ? t.bpm : 0, "| world", world, "| fps", fps.toFixed(1), "| interface", hudMs.toFixed(1), "ms | level", level.toFixed(2), "bass", bass.toFixed(2), "| bands", Array.from(S).map(function (x) { return Math.round(x * 9); }).join(""), "\n");
}

// messages whose names would hide JavaScript or Max functions arrive here
function anything() {
    const a = arrayfromargs(arguments);
    switch (messagename) {
        case "mouse": case "mouseidle": case "mouseidleout": pointer(messagename, a); break;
        case "volume": setvolume(a[0]); break;
        case "world": setworld(a[0]); break;
        case "full": setfull(a.length ? a[0] : !full); break;
        case "hud": sethud(a[0]); break;
        case "size": if (inlet == 2 && full && a[0] > 700) { screenW = a[0]; screenH = a[1]; } break;                     // real size of the full-screen window
                default: if (inlet == 0 && messagename.indexOf("/") >= 0) add([messagename].concat(a).join(" "));
    }
}

// ------------------------------------------------------------------------------------------------ keyboard
function active(v) { focus = v > 0; if (!focus) want.gravity = want.vacuum = want.glitch = 0; }
function key(c) {
    if (!focus && !full) return;
    idle = 0;
    switch (c) {
        case 32: toggle(); break;
        case 28: skip(-5); break; case 29: skip(5); break;
        case 30: setvolume(volume + 0.05); break; case 31: setvolume(volume - 0.05); break;
        case 110: case 78: next(); break; case 112: case 80: prev(); break;
        case 122: case 90: gravity(1); break; case 120: case 88: vacuum(1); break; case 99: case 67: glitch(1); break;
        case 49: case 50: case 51: setworld(c - 48); break; case 48: case 97: case 65: setworld(0); break;
        case 102: case 70: setfull(!full); break; case 27: if (full) setfull(0); break;
        case 104: case 72: sethud(hidden ? 1 : 0); break; case 111: case 79: loop(); break;
        case 108: case 76: outlet(7, "open"); break; case 115: case 83: picture(); break; case 114: case 82: record(); break;
    }
}
function keyup(c) { if (c == 122 || c == 90) gravity(0); else if (c == 120 || c == 88) vacuum(0); else if (c == 99 || c == 67) glitch(0); }

// ------------------------------------------------------------------------------------------------ mouse
function layout() {
    const k = clamp(Math.min(vw / 1280, vh / 720), 0.5, 2.2);
    return { k: k, cx: vw / 2, cy: vh * 0.469, R: Math.min(vh * 0.345, vw * 0.30) };
}
function zoneAt(x, y) { for (let i = zones.length - 1; i >= 0; i--) { const z = zones[i]; if (x >= z.x0 && x <= z.x1 && y >= z.y0 && y <= z.y1) return z; } return null; }
function orbitAt(x, y, g) {                                  // position on the time line, or -1
    const dx = x - g.cx, dy = y - g.cy, r = Math.hypot(dx, dy); if (r < g.R - 14 * g.k || r > g.R + 38 * g.k) return -1;
    let a = Math.atan2(dx, -dy) / (2 * Math.PI); if (a < 0) a += 1; return clamp((a - 0.01) / 0.98, 0, 1);
}
function pointer(kind, a) {
    if (kind == "mouseidleout") { hover = null; hoverPos = -1; dirty = true; return; }
    const x = a[0], y = a[1], down = kind == "mouse" && a[2] > 0, g = layout(); idle = 0;
    if (kind == "mouseidle") {
        const z = hidden ? null : zoneAt(x, y), id = z ? z.id + z.arg : "", old = hover ? hover.id + hover.arg : "", h = z ? -1 : orbitAt(x, y, g);
        if (id != old || (h >= 0) != (hoverPos >= 0) || (h >= 0 && Math.abs(h - hoverPos) > 0.0004)) dirty = true;
        hover = z; hoverPos = h; return;
    }
    if (down && !drag) {                                     // press
        const z = hidden ? null : zoneAt(x, y), o = z ? -1 : orbitAt(x, y, g);
        drag = { x: x, y: y, x0: x, y0: y, moved: 0, zone: z, kind: z ? z.id : (o >= 0 ? "orbit" : "camera"), t: 0 };
        if (z) press(z, x); else if (o >= 0) seek(o);
        return;
    }
    if (down && drag) {                                      // drag
        const dx = x - drag.x, dy = y - drag.y; drag.moved += Math.abs(dx) + Math.abs(dy); drag.x = x; drag.y = y;
        if (drag.kind == "camera") { yawTo = clamp(yawTo + dx * 0.0042, -3.1, 3.1); pitchTo = clamp(pitchTo + dy * 0.0034, -0.9, 1.1); }
        else if (drag.kind == "volume") setvolume((x - drag.zone.x0) / (drag.zone.x1 - drag.zone.x0));
        else if (drag.kind == "orbit") { const o = orbitAt(x, y, { k: 40, cx: g.cx, cy: g.cy, R: g.R }); if (o >= 0) { hoverPos = o; if (real - drag.t > 0.12) { drag.t = real; seek(o); } } }
        return;
    }
    if (!down && drag) {                                     // release
        const d = drag; drag = null;
        if (d.zone && d.zone.hold) want[d.zone.id] = 0;
        if (d.kind == "orbit" && d.moved > 3 && hoverPos >= 0) seek(hoverPos);
        if (d.kind == "camera" && d.moved < 4 && Math.hypot(x - g.cx, y - g.cy) < g.R - 14 * g.k) toggle();
        dirty = true;
    }
}
function press(z, x) {
    if (z.hold) { want[z.id] = 1; dirty = true; return; }
    switch (z.id) {
        case "play": toggle(); break; case "next": next(); break; case "prev": prev(); break;
        case "track": if (z.arg != cur) go(z.arg, false); break; case "world": setworld(z.arg); break;
        case "volume": setvolume((x - z.x0) / (z.x1 - z.x0)); break; case "load": outlet(7, "open"); drag = null; break;
        case "loop": loop(); break; case "rec": record(); break; case "full": setfull(!full); drag = null; break;
    }
}

// ------------------------------------------------------------------------------------------------ one frame
function bang() {
    if (inlet != 1) return;
    if (!started) { if (++waiting > 90) begin(); return; }                 // normally loadbang starts the player
    const t0 = Date.now(), dt = clamp((t0 - last) / 1000, 0.001, 0.1); last = t0; real += dt; idle += dt; fps = ease(fps, 1 / dt, dt, 0.5);
    if (Math.floor(real * 4) != Math.floor((real - dt) * 4)) { if (full) outlet(7, "full", "getsize"); resize(false); }
    if (hideIn > 0 && (hideIn -= dt) <= 0 && !full) { outlet(7, "full", "visible", 0); outlet(7, "full", "enable", 0); }
    if (cleanIn > 0 && (cleanIn -= dt) <= 0) outlet(7, "clean");
    slow = fps < 46 ? slow + dt : Math.max(0, slow - dt); if (slow > 2.5 && quality > 0.36) { quality *= 0.8; slow = 0; resize(true); }      // a slower computer gets a smaller world picture

    // what the ears heard
    const v = tap.peek(1, 0, COLS), clock = v[71]; stale = clock == lastClock ? stale + 1 : 0; lastClock = clock; const on = stale < 12;
    if (on) { if (waitPos > 0) waitPos--; else pos = Math.max(0, v[69] * 65536); tape = v[70]; } else tape = ease(tape, 0, dt, 0.15);
    let top = -90, sum = 0, low = 0;
    for (let i = 0; i < BANDS; i++) { const d = 20 * Math.log10((on ? v[i] : 0) + 1e-6) + tilt[i]; row[i] = d; if (d > top) top = d; }
    ref = Math.max(ref - 3 * dt, top, -24);
    for (let i = 0; i < BANDS; i++) {
        own[i] = Math.max(own[i] - 2.4 * dt, row[i]);
        const s = Math.pow(clamp((row[i] - 0.45 * ref - 0.55 * Math.max(own[i], ref - 24) + 30) / 30, 0, 1), 1.5); S[i] = s; row[i] = s; sum += s; if (i >= 4 && i < 14) low += s;
    }
    kick = on ? v[64] : 0; snare = on ? v[65] : 0; hats = ease(hats, on ? v[66] : 0, dt, 0.02);
    level = ease(level, Math.min(1, sum / BANDS * 1.5), dt, 0.06); bass = ease(bass, low / 10, dt, 0.05);

    // time passes at the speed of the tape; when it stands still the worlds drift on very slowly
    music += dt * Math.max(tape, 0.05); row[64] = kick; row[65] = snare; row[66] = hats; row[67] = level;
    for (let goal = Math.floor(music * RATE), n = 0; written < goal && n < 12; written++, n++) histData.set(row, (written % ROWS) * COLS);
    if (written < Math.floor(music * RATE)) written = Math.floor(music * RATE);
    hist.copyarraytomatrix(histData);

    transport(dt);
    for (const f of ["gravity", "vacuum", "glitch"]) now_[f] = ease(now_[f], want[f], dt, f == "glitch" ? 0.02 : want[f] ? 0.28 : 0.20);
    const j = jump ? jump.amount : 0, gz = now_.gravity < 0.002 ? 0 : now_.gravity, vz = now_.vacuum < 0.002 ? 0 : now_.vacuum;
    set(0, "play", playing ? 1 : 0); set(0, "speed", (1 - 0.5 * gz) * (jump && jump.phase == 1 ? 1 + 0.4 * j : 1)); set(0, "loopon", want.glitch);
    set(1, "gravity", gz); set(1, "vacuum", Math.max(vz, jump && jump.phase == 1 ? 0.55 * j : 0)); set(1, "crush", now_.glitch < 0.01 ? 0 : 0.55 * now_.glitch); set(1, "jump", on ? j : 0);
    power = ease(power, playing ? 1 : 0, dt, playing ? 0.15 : 0.6); flash = flash < 0.004 ? 0 : ease(flash, 0, dt, 0.16);
    if (!drag && idle > 6) { yawTo = ease(yawTo, 0, dt, 3); pitchTo = ease(pitchTo, 0, dt, 3); } yaw = ease(yaw, yawTo, dt, 0.14); pitch = ease(pitch, pitchTo, dt, 0.14);
    const quiet = playing && idle > 5 && !drag; letters = ease(letters, hidden ? 0 : quiet ? 0 : 1, dt, 0.35); ring = ease(ring, hidden ? 0 : quiet ? 0.62 : 1, dt, 0.35);
    if (messageT > 0) { messageT -= dt; if (messageT <= 0) { message = ""; dirty = true; } }

    scanSlice();
    if (dirty && t0 - lastDraw > 40) { lastDraw = t0; draw(); hudMs = ease(hudMs, Date.now() - t0, 1, 4); } else if (letters > 0.02 && clockText() != lastText) drawClock();
    if (playing && Math.abs(tape - shownTape) > 0.015) { shownTape = tape; dirty = true; }
    const head = ((music * RATE - 1) % ROWS + ROWS) % ROWS, tr = tracks[cur], p = function (n, x) { outlet(4, world, "param", n, x); }, f = function (n, x) { outlet(5, "param", n, x); };
    f("uPos", tr && tr.dur ? clamp(pos / (tr.dur * tr.sr), 0, 1) : 0); f("uScan", tr ? tr.scanned / scanner.BINS : 0); f("uHover", hoverPos); f("uHud", letters); f("uRing", ring); f("uPower", power); f("uKick", kick); f("uLevel", level);
    f("uGravity", now_.gravity); f("uVacuum", now_.vacuum); f("uGlitch", now_.glitch); f("uJump", j); f("uFlash", flash); f("uReal", real % 1000); f("uHead", head);
    p("uHead", head); p("uTime", music); p("uReal", real % 1000); p("uLevel", level); p("uBass", bass); p("uKick", kick); p("uSnare", snare); p("uHat", hats);
    p("uGravity", now_.gravity); p("uVacuum", now_.vacuum); p("uJump", j); p("uYaw", yaw); p("uPitch", pitch); p("uAspect", vw / vh);
    outlet(6, "world", world); outlet(6, "history", "jit_matrix", hist.name);                                             // this starts the drawing of the frame
}
function transport(dt) {
    const t = tracks[cur];
    if (jump) {
        jump.t += dt;
        if (jump.phase == 1) { jump.amount = Math.max(jump.from * (1 - jump.t / jump.dur), smooth(jump.t / jump.dur)); if (jump.t >= jump.dur && decks[jump.deck].ready) swap(); }
        else { jump.amount = 1 - smooth(jump.t / 0.75); if (jump.t >= 0.75) jump = null; }
    } else if (playing && t && t.dur && waitPos == 0 && pos >= t.dur * t.sr - 40) {                                        // end of the track
        if (loopOne || tracks.length < 2) seekTo(0); else go(nextIndex(1), true);
    }
    if (preloadIn > 0 && !jump && !scanJob) { preloadIn -= dt; if (preloadIn <= 0 && tracks.length > 1) { const n = tracks[nextIndex(1)]; if (decks[1 - live].tr !== n) load(1 - live, nextIndex(1)); } }
}
function scanSlice() {                                       // overview and tempo, a few milliseconds per frame, the live deck first
    if (!scanJob) for (const d of [live, 1 - live]) { const k = decks[d]; if (k.ready && k.tr && k.tr.scanned < scanner.BINS && !(jump && d != jump.deck)) { scanJob = { deck: d, tr: k.tr, it: scanner.scan(k.buf, k.tr) }; break; } }
    if (scanJob) { const t = Date.now(); let r; try { do r = scanJob.it.next(); while (!r.done && Date.now() - t < 3); } catch (e) { post("quasar: scan", String(e), "\n"); r = { done: true }; } if (r.done) { if (scanJob.tr === tracks[cur]) grid(); scanJob = null; dirty = true; } }
    const t = tracks[cur];
    if (t && t.wave && (waveOf !== t || waveSeen != t.scanned)) { waveOf = t; waveSeen = t.scanned; for (let i = 0; i < scanner.BINS; i++) { waveData[4 * i] = t.wave[4 * i]; waveData[4 * i + 1] = t.wave[4 * i + 1] / (t.loudest || 1); waveData[4 * i + 2] = t.wave[4 * i + 2]; waveData[4 * i + 3] = 1; } waveM.copyarraytomatrix(waveData); outlet(6, "wave", "jit_matrix", waveM.name); }
}
function colours() {
    const w = WORLDS[world], p = function (n, c) { outlet(4, world, "param", n, c[0], c[1], c[2]); }; p("uColA", w.A); p("uColB", w.B); p("uColC", w.C);
    outlet(5, "param", "uInk", w.C[0], w.C[1], w.C[2]); outlet(5, "param", "uAcc", w.A[0], w.A[1], w.A[2]); dirty = true;
}
function resize(force) {
    let w, h; if (full) { w = screenW; h = screenH; } else { const s = me.patcher.wind.size; w = Math.max(320, Math.round(s[0])); h = Math.max(200, Math.round(s[1])); }
    if (!force && w == vw && h == vh) return;
    if (started) keepClean(); vw = w; vh = h; dpi = Math.min(2, 2880 / vw); const pw = Math.round(vw * dpi / 2) * 2, ph = Math.round(vh * dpi / 2) * 2, g = layout(), q = Math.min(quality, 2016 / pw);
    if (!full) outlet(7, "view", "presentation_rect", 0, 0, vw, vh);
    outlet(5, "dim", pw, ph); outlet(5, "param", "uRes", pw, ph); outlet(5, "param", "uPx", dpi); outlet(5, "param", "uOrbit", g.cx, g.cy, g.R); outlet(5, "param", "uScale", g.k);
    for (let i = 1; i <= 3; i++) outlet(4, i, "dim", Math.round(pw * q), Math.round(ph * q));
    dirty = true;
}

// ------------------------------------------------------------------------------------------------ interface
function clockText() { const t = tracks[cur]; if (!t) return ""; const s = Math.max(0, pos / t.sr), m = Math.floor(s / 60), r = s - 60 * m; return (m < 10 ? "0" : "") + m + ":" + (r < 9.95 ? "0" : "") + (Math.floor(r * 10) / 10).toFixed(1); }
function mmss(s) { s = Math.floor(s + 0.001); return Math.floor(s / 60) + ":" + (s % 60 < 10 ? "0" : "") + (s % 60); }
function colour(c, a) { mg.set_source_rgba(c[0], c[1], c[2], a); }
const SYSTEM = max.os == "windows" ? "Microsoft YaHei" : "PingFang SC";
function width(s, size, track) { if (font.known(s)) return font.measure(s, size, track); mg.select_font_face(SYSTEM); mg.set_font_size(size * 1.42); const m = mg.text_measure(s); return m ? m[0] : s.length * size; }
function text(s, x, y, size, c, a, o) {                      // o: align "r" or "c", track, weight, max width, min = how far it may shrink
    o = o || {}; let track = o.track === undefined ? 2.6 : o.track, w = width(s, size, track);
    if (o.max && w > o.max) { size *= Math.max(o.min || 0.55, o.max / w); w = width(s, size, track); while (w > o.max && s.length > 4) { s = s.substring(0, s.length - 2).trim() + "."; w = width(s, size, track); } }
    if (o.align == "r") x -= w; else if (o.align == "c") x -= w / 2;
    colour(c, a);
    if (font.known(s)) font.draw(mg, s, x, y, size, track, o.weight || Math.max(1, size * 0.105)); else { mg.select_font_face(SYSTEM); mg.set_font_size(size * 1.42); mg.move_to(x, y); mg.show_text(s); }
    return w;
}
function zone(id, arg, x0, y0, x1, y1, hold) { zones.push({ id: id, arg: arg, x0: x0, y0: y0, x1: x1, y1: y1, hold: !!hold }); }
function over(id, arg) { return hover && hover.id == id && hover.arg == arg; }
function line(x0, y0, x1, y1, w) { mg.set_line_width(w); mg.move_to(x0, y0); mg.line_to(x1, y1); mg.stroke(); }

// the running clock is a small picture of its own, so the rest is only redrawn when something changes
function drawClock() {
    const g = layout(), k = g.k, W = Math.round(110 * k * dpi), H = Math.round(26 * k * dpi), old = mg; lastText = clockText();
    if (!mgClock || W != clockW || H != clockH) { clockW = W; clockH = H; mgClock = new JitterObject("jit.mgraphics", W, H); clockM = new JitterMatrix("qz_clockm", 4, "char", W, H); }
    outlet(5, "param", "uClock", 28 * k, vh - 119 * k, W / dpi, H / dpi);
    mg = mgClock; mg.clear_surface(); mg.identity_matrix(); mg.scale(dpi, dpi); mg.set_line_cap("round"); mg.set_line_join("round");
    text(lastText, 6 * k, 18 * k, 12 * k, WORLDS[world].A, 1, { track: 2.2, weight: 1.45 * k }); mg.matrixcalc(clockM, clockM); mg = old; outlet(6, "clock", "jit_matrix", clockM.name);
}

function draw() {
    const W = Math.round(vw * dpi / 2) * 2, H = Math.round(vh * dpi / 2) * 2;
    if (!mg || W != hudW || H != hudH) { hudW = W; hudH = H; mg = new JitterObject("jit.mgraphics", W, H); hud = new JitterMatrix("qz_hudm", 4, "char", W, H); mg.set_line_cap("round"); mg.set_line_join("round"); }
    dirty = false; drawClock(); zones = []; mg.clear_surface(); mg.identity_matrix(); mg.scale(W / vw, H / vh); mg.set_line_cap("round"); mg.set_line_join("round");
    const g = layout(), k = g.k, w = WORLDS[world], ink = w.C, acc = w.A, m = 34 * k, t = tracks[cur], u = function (v) { return v * k; };

    // top left: name, world, and what the picture means
    text("QUASAR", m, m + u(15), u(15), ink, 1, { track: 7.5, weight: u(2.1) });
    text("WORLD " + world + "  " + w.name, m, m + u(39), u(7.5), acc, 1, { track: 3 });
    text(w.how, m, m + u(55), u(6.4), ink, 0.78, { track: 3 });

    // top right: playlist
    const rows = Math.min(9, tracks.length), first = clamp(cur - 4, 0, Math.max(0, tracks.length - rows));
    for (let r = 0; r < rows; r++) {
        const i = first + r, q = tracks[i], y = m + u(9) + r * u(21), on = i == cur, h = over("track", i), a = on ? 1 : h ? 0.95 : 0.76, x1 = vw - m;
        if (q.dur) text(mmss(q.dur), x1, y, u(7.5), ink, a * 0.8, { align: "r" });
        const tw = text(q.title, x1 - u(44), y, u(7.5), on ? acc : ink, a, { align: "r", max: u(230), min: 0.94, track: 3 });
        if (on) { colour(acc, 1); mg.ellipse(x1 - u(44) - tw - u(14), y - u(5.8), u(4), u(4)); mg.fill(); }
        zone("track", i, x1 - u(44) - tw - u(18), y - u(14), x1 + u(8), y + u(7));
    }
    if (tracks.length > rows) text((first + 1) + "-" + (first + rows) + " OF " + tracks.length, vw - m, m + u(9) + rows * u(21), u(6), ink, 0.5, { align: "r" });

    // bottom left: time, title, facts
    if (t) {
        text(t.dur ? "/ " + mmss(t.dur) : "", m + u(100), vh - u(101), u(8), ink, 0.75);
        text(t.title, m, vh - u(60), u(24), ink, 1, { track: 2.4, weight: u(2.5), max: Math.max(u(200), g.cx - u(110) - m) });
        const facts = []; if (t.bpm) facts.push((t.detected ? "~" : "") + (Math.round(t.bpm * 10) / 10) + " BPM"); if (t.note) facts.push(t.note);
        if (t.dur) facts.push((t.sr / 1000) + " KHZ " + t.type); if (Math.abs(tape - 1) > 0.02 && playing) facts.push("SPEED ×" + tape.toFixed(2)); if (t.scanned < scanner.BINS) facts.push(t.dur ? "SCANNING " + Math.round(100 * t.scanned / scanner.BINS) + "%" : "LOADING");
        text(facts.join("   ").replace("~", ""), m, vh - m, u(7.2), ink, 0.88, { track: 3 });
    }

    // bottom centre: transport
    const cy = vh - u(56), ch = over("play", 0), sp = u(58);
    colour(ch ? acc : ink, 1); mg.set_line_width(u(1.6)); mg.ellipse(g.cx - u(20), cy - u(20), u(40), u(40)); mg.stroke();
    if (playing) { line(g.cx - u(4.6), cy - u(6.5), g.cx - u(4.6), cy + u(6.5), u(2.8)); line(g.cx + u(4.6), cy - u(6.5), g.cx + u(4.6), cy + u(6.5), u(2.8)); }
    else { mg.move_to(g.cx - u(4.5), cy - u(7.5)); mg.line_to(g.cx + u(8), cy); mg.line_to(g.cx - u(4.5), cy + u(7.5)); mg.close_path(); mg.fill(); }
    zone("play", 0, g.cx - u(24), cy - u(24), g.cx + u(24), cy + u(24));
    for (const s of [-1, 1]) {
        const id = s > 0 ? "next" : "prev", x = g.cx + s * sp, h = over(id, 0); colour(h ? acc : ink, h ? 1 : 0.85);
        for (const o of [-6, 2]) { mg.move_to(x + s * u(o), cy - u(5.5)); mg.line_to(x + s * u(o + 7), cy); mg.line_to(x + s * u(o), cy + u(5.5)); mg.close_path(); mg.fill(); }
        zone(id, 0, x - u(18), cy - u(18), x + u(18), cy + u(18));
    }

    // bottom right: volume, worlds, functions, effect pads
    const pw = u(94), pg = u(8), x1 = vw - m, x0 = x1 - 3 * pw - 2 * pg, py = vh - m - u(36) + u(5);
    let y = py - u(66); text("VOLUME", x0, y, u(6.8), ink, 0.88, { track: 3 });
    const v0 = x0 + u(66), v1 = x1 - u(34), vx = v0 + (v1 - v0) * volume; colour(ink, 0.35); line(v0, y - u(3.2), v1, y - u(3.2), u(1.2)); colour(acc, 1); line(v0, y - u(3.2), vx, y - u(3.2), u(2)); colour(ink, 1); mg.ellipse(vx - u(4), y - u(7.2), u(8), u(8)); mg.fill();
    text(String(Math.round(volume * 100)), x1, y, u(6.8), ink, 0.85, { align: "r" }); zone("volume", 0, v0, y - u(14), v1, y + u(8));
    y = py - u(42); text("WORLD", x0, y, u(6.8), ink, 0.88, { track: 3 }); let x = x0 + u(66);
    for (const o of [["AUTO", 0], ["1", 1], ["2", 2], ["3", 3]]) { const on = worldMode == o[1], h = over("world", o[1]), ww = text(o[0], x, y, u(6.8), on ? acc : ink, on || h ? 1 : 0.85, { track: 3 }); if (on) { colour(acc, 1); line(x, y + u(5), x + Math.max(ww, u(2)), y + u(5), u(1.2)); } zone("world", o[1], x - u(6), y - u(14), x + ww + u(6), y + u(9)); x += ww + u(17); }
    y = py - u(18); text("MUSIC", x0, y, u(6.8), ink, 0.88, { track: 3 }); x = x0 + u(66); for (const o of [["load", "LOAD"], ["loop", loopOne ? "LOOP ONE" : "LOOP ALL"], ["full", full ? "EXIT" : "FULL"], ["rec", "REC"]]) { const h = over(o[0], 0) || (o[0] == "rec" && recording), ww = text(o[1], x, y, u(6.8), o[0] == "rec" && recording ? [1, 0.25, 0.2] : h ? acc : ink, h ? 1 : 0.92, { track: 3 }); zone(o[0], 0, x - u(6), y - u(14), x + ww + u(6), y + u(9)); x += ww + u(17); }
    PADS.forEach(function (p, i) {
        const px = x0 + i * (pw + pg), on = want[p.id] > 0, h = over(p.id, 0), ph = u(31);
        colour(on ? acc : [0.02, 0.02, 0.03], on ? 0.9 : 0.38); mg.rectangle_rounded(px, py, pw, ph, u(9), u(9)); mg.fill();
        colour(on || h ? acc : ink, on || h ? 1 : 0.5); mg.set_line_width(u(1.1)); mg.rectangle_rounded(px, py, pw, ph, u(9), u(9)); mg.stroke();
        text(p.key, px + u(11), py + u(19.2), u(7.4), on ? [0.04, 0.03, 0.03] : acc, 1, { weight: u(1.1) }); text(p.label, px + u(28), py + u(19.2), u(6.9), on ? [0.04, 0.03, 0.03] : ink, 1, { track: 2.4 });
        zone(p.id, 0, px, py, px + pw, py + ph, true);
    });

    // centre: only when the player waits
    if (!playing) { text(tracks.length ? "PRESS SPACE" : "DROP MUSIC HERE", g.cx, g.cy + u(1), u(9), ink, 0.95, { align: "c", track: 5, weight: u(1.1) }); if (tracks.length) text("OR CLICK TO PLAY", g.cx, g.cy + u(19), u(6.2), ink, 0.65, { align: "c", track: 3.5 }); }
    // time under the pointer
    if (hoverPos >= 0 && t && t.dur) { const a = (0.01 + hoverPos * 0.98) * 2 * Math.PI, r = g.R + u(54); text(mmss(hoverPos * t.dur), g.cx + r * Math.sin(a), g.cy - r * Math.cos(a) + u(3.5), u(7.5), ink, 1, { align: "c" }); }
    // one line of help
    let hint = message; if (!hint && hover) { const p = PADS.find(function (q) { return q.id == hover.id; }); hint = p ? p.hint : { play: "SPACE", next: "N   JUMP TO THE NEXT TRACK", prev: "P   BACK", load: "L   OPEN MUSIC, OR DROP FILES ON THE PICTURE", loop: "O   ONE TRACK OR ALL", rec: "R   RECORD WHAT YOU HEAR", full: "F   FULL SCREEN, ESC RETURNS", volume: "UP / DOWN", world: "0 1 2 3" }[hover.id] || ""; } if (!hint && hoverPos >= 0) hint = "CLICK THE ORBIT TO MOVE IN TIME";
    if (hint) text(hint, g.cx, vh - u(15), u(6.4), ink, 0.85, { align: "c", track: 3 });
    mg.matrixcalc(hud, hud); outlet(6, "hud", "jit_matrix", hud.name);
}

// ------------------------------------------------------------------------------------------------ start and stop
function loadbang() { const t = new Task(begin, me); t.schedule(400); }
function begin() {
    if (started) return; last = Date.now(); tracks = [];
    try { addFolder(root() + "tracks/"); } catch (e) { post("quasar: no tracks folder found\n"); }
    outlet(0, "deck", 0); outlet(0, "play", 0); outlet(0, "speed", 1); outlet(1, "volume", volume); outlet(7, "screen");
    cur = tracks.length ? 0 : -1; world = worldFor(Math.max(0, cur)); if (cur >= 0) load(0, 0);
    started = true; for (let i = 1; i <= 3; i++) { const w = world; world = i; colours(); world = w; } colours(); resize(true);
}
function notifydeleted() { for (const o of [mg, hud, mgClock, clockM]) if (o) o.freepeer(); hist.freepeer(); waveM.freepeer(); }
