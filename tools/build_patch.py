"""Builds quasar_player.maxpat (Max 9) from the sound modules in ../source.

Run:  python3 tools/build_patch.py          (Python 3, no packages)
Note: this OVERWRITES ../quasar_player.maxpat. If you have edited the patch in Max, save it under another name first.
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
APP = {"major": 9, "minor": 1, "revision": 5, "architecture": "x64", "modernui": 1}
INK, DIM, ACC = [0.95, 0.90, 0.82, 1.0], [0.62, 0.62, 0.68, 1.0], [1.0, 0.62, 0.25, 1.0]


class Patch:
    def __init__(self):
        self.boxes, self.lines, self.n = [], [], 0

    def box(self, maxclass, text, x, y, w, h=22, ins=1, outs=0, types=None, **kw):
        self.n += 1
        b = {"id": f"obj-{self.n}", "maxclass": maxclass, "numinlets": ins, "numoutlets": outs, "patching_rect": [float(x), float(y), float(w), float(h)]}
        if outs:
            b["outlettype"] = types or [""] * outs
        if text is not None:
            b["text"] = text
        b.update(kw)
        self.boxes.append({"box": b})
        return b["id"]

    def obj(self, text, x, y, w=None, ins=1, outs=1, types=None, **kw):
        return self.box("newobj", text, x, y, w or max(44, 6.6 * len(text) + 16), 22, ins, outs, types, **kw)

    def msg(self, text, x, y, w=None):
        return self.box("message", text, x, y, w or max(40, 6.6 * len(text) + 16), 22, 2, 1)

    def note(self, text, x, y, w, size=12.0, color=DIM, bold=False):
        n = text.count("\n") + 1
        return self.box("comment", text, x, y, w, n * size * 1.36 + 7, 1, 0, fontsize=size, textcolor=color, linecount=n, **({"fontface": 1} if bold else {}))

    def area(self, x, y, w, h, title):
        self.box("panel", None, x, y, w, h, 1, 0, bgcolor=[0.115, 0.115, 0.145, 1.0], border=1, bordercolor=[0.24, 0.24, 0.29, 1.0], rounded=8, mode=0, background=1)
        self.note(title, x + 12, y + 8, 320, 13.0, ACC, True)

    def con(self, a, o, b, i=0):
        self.lines.append({"patchline": {"source": [a, o], "destination": [b, i]}})

    def patcher(self, rect, cls="box", **kw):
        return dict({"fileversion": 1, "appversion": APP, "classnamespace": cls, "rect": rect, "gridsize": [15.0, 15.0], "boxes": self.boxes, "lines": self.lines}, **kw)

    def gen(self, name, nin, nout, x, y, w):
        code = open(os.path.join(ROOT, "source", name + ".genexpr"), encoding="utf-8").read()
        s = Patch()
        cb = s.box("codebox", None, 30, 70, 940, 640, nin, nout, code=code, fontface=0, fontname="<Monospaced>", fontsize=12.0)
        for k in range(nin):
            s.con(s.obj(f"in {k + 1}", 30 + k * 70, 25, 45, 0, 1), 0, cb, k)
        for k in range(nout):
            s.con(cb, k, s.obj(f"out {k + 1}", 30 + k * 70, 730, 50, 1, 0), 0)
        return self.obj(f"gen~ @title {name}", x, y, w, nin, nout, ["signal"] * nout, patcher=s.patcher([80.0, 80.0, 1010.0, 820.0], "dsp.gen"))


SLAB = "@type float16 @rectangle 0"


def bloom():
    """Six halvings of the picture and back up again: a wide, soft glow."""
    s = Patch()
    s.note("BLOOM: the bright parts of the picture are shrunk six times, then blurred and added on the way back up.", 20, 8, 760, color=INK)
    a = s.box("inlet", None, 30, 40, 30, 30, 0, 1, comment="world picture")
    b = s.box("inlet", None, 330, 40, 30, 30, 0, 1, comment="interface")
    down, up = [], []
    for i in range(6):
        t = f"jit.gl.slab qz @file qz_bloom_down.jxs {SLAB} @dimscale 0.5 0.5" + (" @param uAdd 0.6" if i == 0 else "")
        down.append(s.obj(t, 30, 90 + i * 60, 560, 2, 2))
        if i < 5:
            up.append(s.obj(f"jit.gl.slab qz @file qz_bloom_up.jxs {SLAB} @dimscale 2 2", 640, 90 + i * 60 + 28, 440, 2, 2))
    s.con(a, 0, down[0], 0)
    s.con(b, 0, down[0], 1)
    for i in range(5):
        t = s.obj("t l l", 30, 90 + i * 60 + 28, 60, 1, 2)
        s.con(down[i], 0, t)
        s.con(t, 0, down[i + 1], 0)
        s.con(t, 1, up[i], 1)
    s.con(down[5], 0, up[4], 0)
    for i in range(4, 0, -1):
        s.con(up[i], 0, up[i - 1], 0)
    o = s.box("outlet", None, 640, 60, 30, 30, 1, 0, comment="glow")
    s.con(up[0], 0, o)
    return s.patcher([120.0, 120.0, 1120.0, 520.0])


def build():
    p = Patch()
    # ------------------------------------------------------------------ player (presentation mode): a drop area and the picture
    full_rect = [0.0, 0.0, 1280.0, 720.0]
    drop = p.box("dropfile", None, 1330, 112, 110, 40, 1, 2, ["", ""], presentation=1, presentation_rect=full_rect, border=0.0, bordercolor=[0, 0, 0, 0], ignoreclick=1)
    view = p.box("jit.pwindow", None, 620, 852, 256, 144, 1, 2, ["jit_matrix", ""], presentation=1, presentation_rect=full_rect, name="qz_view", idlemouse=1, border=0.0, sync=1)

    p.note("QUASAR", 24, 10, 300, 26.0, ACC, True)
    p.note("Electronic sci-fi music player. The whole picture is made from the sound that is playing.\nThis is the engine room. Cmd-Alt-E (Ctrl-Alt-E on Windows) switches between this view and the player.", 164, 12, 660, 12.0, INK)

    # ------------------------------------------------------------------ 1 control
    p.area(20, 62, 1440, 208, "1  CONTROL")
    r, rb = p.obj("r quasar", 40, 118, 70, 0, 1), p.obj("r qz_back", 124, 118, 76, 0, 1)
    ky, ku = p.obj("key", 220, 118, 44, 0, 4, ["int"] * 4), p.obj("keyup", 330, 118, 50, 0, 4, ["int"] * 4)
    ac = p.obj("active", 460, 118, 50, 0, 1, ["int"])
    k1, k2, k3 = p.obj("prepend key", 220, 150, 90), p.obj("prepend keyup", 330, 150, 104), p.obj("prepend active", 460, 150, 108)
    p.note("Any message to [send quasar] works like a button: play, next, seek 0.5, gravity 0.7, world 2 ...\n(full list at the top of quasar.js). So a sensor, a MIDI controller or OSC can play the player.", 600, 112, 560)
    p.note("files dropped on\nthe picture", 1226, 112, 104)
    ad = p.obj("prepend add", 1330, 160, 90)
    js = p.obj("v8 quasar.js", 40, 196, 1400, 3, 9)
    rf, rm = p.obj("r qz_frame", 740, 164, 82, 0, 1), p.obj("r qz_mouse", 1236, 164, 84, 0, 1)
    for a, b in ((ky, k1), (ku, k2), (ac, k3), (drop, ad)):
        p.con(a, 0, b)
    for a in (r, rb, k1, k2, k3, ad):
        p.con(a, 0, js, 0)
    p.con(rf, 0, js, 1)
    p.con(rm, 0, js, 2)
    for k, n in enumerate(("deck", "effects", "buffer_a", "buffer_b", "worlds", "final", "textures", "window", "audio")):
        x = 40 + k * (1400 - 10) / 8.0
        p.con(js, k, p.obj(f"s qz_{n}", min(x, 1350), 234, 92, 1, 0))

    # ------------------------------------------------------------------ 2 sound
    p.area(20, 284, 560, 730, "2  SOUND")
    p.note("two tape decks: one plays, the other\nloads the next track", 360, 344, 210)
    ba, bb = p.obj("buffer~ qz_a 1000 2", 40, 350, 130, 1, 2, ["float", "bang"]), p.obj("buffer~ qz_b 1000 2", 200, 350, 130, 1, 2, ["float", "bang"])
    m0, m1 = p.msg("loaded 0", 151, 382, 64), p.msg("loaded 1", 311, 382, 64)
    sb = p.obj("s qz_back", 200, 416, 76, 1, 0)
    p.con(p.obj("r qz_buffer_a", 40, 322, 92, 0, 1), 0, ba)
    p.con(p.obj("r qz_buffer_b", 200, 322, 92, 0, 1), 0, bb)
    for a, b in ((ba, m0), (bb, m1)):
        p.con(a, 1, b)
        p.con(b, 0, sb)
    deck = p.gen("deck", 1, 4, 40, 494, 200)
    fx = p.gen("effects", 2, 4, 40, 600, 200)
    ears = p.gen("ears", 4, 1, 310, 690, 240)
    p.con(p.obj("r qz_deck", 40, 464, 76, 0, 1), 0, deck)
    p.con(p.obj("r qz_effects", 40, 566, 86, 0, 1), 0, fx)
    p.note("playback with tape inertia, seek, beat loop,\ncross-fade. Out 3 = position, out 4 = speed", 310, 488, 260)
    p.note("effects: GRAVITY, VACUUM, GLITCH, jump sound,\nspace, volume. Out 1-2 go to the speakers,\nout 3-4 are taken before the volume", 270, 806, 290)
    p.note("64 bands and beat pulses, written to\nbuffer~ qz_tap. quasar.js reads it every frame", 310, 716, 268)
    p.obj("buffer~ qz_tap @samps 128", 310, 758, 170, 1, 2, ["float", "bang"])
    ra, on = p.obj("route on rec", 40, 852, 90, 1, 3), p.msg("startwindow", 40, 884, 84)
    dac, rec = p.obj("dac~ 1 2", 40, 940, 70, 2, 0), p.obj("sfrecord~ 2", 180, 940, 84, 2, 1, ["signal"])
    p.note("key R records to recordings/", 270, 942, 200)
    p.con(p.obj("r qz_audio", 40, 820, 80, 0, 1), 0, ra)
    p.con(ra, 0, on)
    p.con(ra, 1, rec)
    p.con(on, 0, dac)
    for a, o, b, i in ((deck, 0, fx, 0), (deck, 1, fx, 1), (deck, 2, ears, 2), (deck, 3, ears, 3), (fx, 0, dac, 0), (fx, 1, dac, 1), (fx, 2, ears, 0), (fx, 3, ears, 1), (fx, 2, rec, 0), (fx, 3, rec, 1)):
        p.con(a, o, b, i)

    # ------------------------------------------------------------------ 3 picture
    p.area(600, 284, 860, 510, "3  PICTURE")
    rt = p.obj("route world history wave hud clock picture", 620, 350, 330, 1, 7)
    p.con(p.obj("r qz_textures", 620, 322, 92, 0, 1), 0, rt)
    th = p.obj("jit.gl.texture qz @name qz_history @type float32 @rectangle 0 @filter linear linear @wrap clampedge repeat clampedge", 990, 322, 452, 1, 2)
    tw = p.obj("jit.gl.texture qz @name qz_wave @type float32 @rectangle 0", 990, 372, 380, 1, 2)
    tu = p.obj("jit.gl.texture qz @name qz_hud @type char @rectangle 0", 990, 402, 380, 1, 2)
    tk = p.obj("jit.gl.texture qz @name qz_clock @type char @rectangle 0", 990, 432, 380, 1, 2)
    p.boxes[[i for i, q in enumerate(p.boxes) if q["box"]["id"] == th][0]]["box"]["patching_rect"][3] = 36.0
    t2, gt = p.obj("t l l", 720, 400, 60, 1, 2), p.obj("gate 3", 620, 436, 119, 2, 3)
    rw = p.obj("route 1 2 3", 790, 472, 119, 1, 4)
    p.con(p.obj("r qz_worlds", 790, 440, 84, 0, 1), 0, rw)
    worlds = [p.obj(f"jit.gl.slab qz @file {f} @inputs 1 @adapt 0 @dim 1600 900 {SLAB}", 620, 512 + 29 * i, 560, 1, 2) for i, f in enumerate(("qz_world1_singularity.jxs", "qz_world2_hyperspace.jxs", "qz_world3_titan.jxs"))]
    t3 = p.obj("t l l", 620, 618, 60, 1, 2)
    bl = p.obj("p bloom", 620, 652, 70, 2, 1, patcher=bloom())
    fin = p.obj("jit.gl.slab qz @file qz_final.jxs @inputs 6 @adapt 0 @dim 2560 1440 @type char @rectangle 0", 620, 712, 520, 6, 2)
    p.con(p.obj("r qz_final", 720, 682, 72, 0, 1), 0, fin)
    out = p.obj("s qz_picture", 620, 752, 84, 1, 0)
    for i in range(3):
        p.con(rw, i, worlds[i])
        p.con(gt, i, worlds[i])
        p.con(worlds[i], 0, t3)
    for a, o, b, i in ((rt, 0, gt, 0), (rt, 1, th, 0), (rt, 2, tw, 0), (rt, 3, tu, 0), (rt, 4, tk, 0), (th, 0, t2, 0), (t2, 1, fin, 4), (t2, 0, gt, 1), (tw, 0, fin, 3), (tu, 0, fin, 2), (tu, 0, bl, 1), (tk, 0, fin, 5), (t3, 1, fin, 1), (t3, 0, bl, 0), (bl, 0, fin, 0), (fin, 0, out, 0)):
        p.con(a, o, b, i)

    # save a picture: let one frame through to a matrix, then write it to disk
    p.note("key S: save the picture", 1210, 500, 200)
    ps_, rps = p.obj("s qz_save", 1100, 470, 76, 1, 0), p.obj("r qz_save", 1210, 524, 76, 0, 1)
    p.con(rt, 5, ps_)
    reg, zl = p.obj("t b s", 1210, 554, 60, 1, 2, ["bang", ""]), p.obj("zl reg", 1251, 652, 56, 2, 2)
    tb, dl, tz = p.obj("t b 1", 1210, 584, 60, 1, 2, ["bang", "int"]), p.obj("delay 200", 1210, 614, 66, 2, 1, ["bang"]), p.obj("t b 0", 1170, 652, 60, 1, 2, ["bang", "int"])
    pg, rp = p.obj("gate", 1330, 652, 60, 2, 1), p.obj("r qz_picture", 1362, 614, 84, 0, 1)
    ex, pm = p.msg("exportimage $1 png", 1170, 700, 130), p.obj("jit.matrix 4 char 1280 720 @adapt 1", 1210, 752, 236, 1, 2)
    for a, o, b, i in ((rps, 0, reg, 0), (reg, 1, zl, 1), (reg, 0, tb, 0), (tb, 1, pg, 0), (tb, 0, dl, 0), (dl, 0, tz, 0), (tz, 1, pg, 0), (tz, 0, zl, 0), (zl, 0, ex, 0), (ex, 0, pm, 0), (rp, 0, pg, 1), (pg, 0, pm, 0)):
        p.con(a, o, b, i)

    # ------------------------------------------------------------------ 4 window
    p.area(600, 808, 860, 206, "4  WINDOW")
    p.con(p.obj("r qz_picture", 760, 824, 84, 0, 1), 0, view)
    p.con(view, 1, p.obj("s qz_mouse", 890, 976, 84, 1, 0))
    rv = p.obj("route view full open screen clean", 990, 852, 250, 1, 6)
    p.con(p.obj("r qz_window", 990, 824, 86, 0, 1), 0, rv)
    sv, rvd = p.obj("s qz_view_rect", 890, 884, 98, 1, 0), p.obj("r qz_view_rect", 1100, 92, 98, 0, 1)
    p.con(rv, 0, view)
    p.con(rv, 0, sv)
    p.con(rvd, 0, drop)
    sfu = p.obj("s qz_full_window", 1000, 884, 112, 1, 0)
    od, po = p.obj("opendialog sound", 1124, 884, 108, 1, 2), p.obj("prepend add", 1124, 914, 84)
    ss, ps = p.obj("screensize", 1246, 884, 74, 1, 2), p.obj("prepend screen", 1246, 914, 98)
    cl, tp = p.msg("clean", 1362, 884, 46), p.obj("thispatcher", 1362, 914, 80, 1, 2)
    sb2 = p.obj("s qz_back", 1190, 944, 76, 1, 0)
    for a, o, b, i in ((rv, 1, sfu, 0), (rv, 2, od, 0), (rv, 3, ss, 0), (rv, 4, cl, 0), (cl, 0, tp, 0), (od, 0, po, 0), (po, 0, sb2, 0), (ss, 0, ps, 0), (ps, 0, sb2, 0)):
        p.con(a, o, b, i)

    p.area(20, 1028, 1440, 116, "5  3D ENGINE AND FULL SCREEN")
    world = p.obj("jit.world qz @enable 1 @visible 0 @displaylink 1 @sync 1 @erase_color 0 0 0 1", 40, 1068, 440, 1, 3)
    sf = p.obj("s qz_frame", 253, 1104, 82, 1, 0)
    p.note("draws off screen and sends one\nbang before every frame", 345, 1096, 210)
    p.con(world, 1, sf)
    rfu, rfp = p.obj("r qz_full_window", 620, 1068, 110, 0, 1), p.obj("r qz_picture", 830, 1068, 84, 0, 1)
    rfw, fg = p.obj("route visible", 740, 1068, 80, 1, 2), p.obj("gate", 740, 1104, 109, 2, 1)
    full = p.obj("jit.world qz_full @enable 0 @visible 0 @fsmenubar 0 @esc_fullscreen 0 @size 640 360", 930, 1104, 510, 1, 3)
    p.con(rfu, 0, rfw)
    p.con(rfu, 0, full)
    p.con(rfw, 0, fg, 0)
    p.con(rfp, 0, fg, 1)
    p.con(fg, 0, full)
    p.con(full, 2, p.obj("s qz_mouse", 1356, 1068, 84, 1, 0))
    p.note("full screen has a window of its own", 930, 1070, 230)

    p.boxes = [q for q in p.boxes if q["box"]["maxclass"] != "panel"] + [q for q in p.boxes if q["box"]["maxclass"] == "panel"]      # panels behind everything
    top = p.patcher([60.0, 80.0, 1280.0, 720.0], openinpresentation=1, toolbarvisible=0, enablehscroll=1, enablevscroll=1, statusbarvisible=0,
                    default_fontsize=12.0, title="QUASAR", bgcolor=[0.0, 0.0, 0.0, 1.0], editing_bgcolor=[0.07, 0.07, 0.09, 1.0], locked_bgcolor=[0.0, 0.0, 0.0, 1.0],
                    description="QUASAR - electronic sci-fi music player", digest="Audio-reactive music player with three worlds made from the sound")
    path = os.path.join(ROOT, "quasar_player.maxpat")
    json.dump({"patcher": top}, open(path, "w", encoding="utf-8"), indent=1, ensure_ascii=False)
    print("wrote", path, len(p.boxes), "objects")


if __name__ == "__main__":
    build()
