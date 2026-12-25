{
 "patcher": {
  "fileversion": 1,
  "appversion": {
   "major": 9,
   "minor": 1,
   "revision": 5,
   "architecture": "x64",
   "modernui": 1
  },
  "classnamespace": "box",
  "rect": [
   60.0,
   80.0,
   1280.0,
   720.0
  ],
  "gridsize": [
   15.0,
   15.0
  ],
  "boxes": [
   {
    "box": {
     "id": "obj-1",
     "maxclass": "dropfile",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1330.0,
      112.0,
      110.0,
      40.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "presentation": 1,
     "presentation_rect": [
      0.0,
      0.0,
      1280.0,
      720.0
     ],
     "border": 0.0,
     "bordercolor": [
      0,
      0,
      0,
      0
     ],
     "ignoreclick": 1
    }
   },
   {
    "box": {
     "id": "obj-2",
     "maxclass": "jit.pwindow",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      620.0,
      852.0,
      256.0,
      144.0
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "presentation": 1,
     "presentation_rect": [
      0.0,
      0.0,
      1280.0,
      720.0
     ],
     "name": "qz_view",
     "idlemouse": 1,
     "border": 0.0,
     "sync": 1
    }
   },
   {
    "box": {
     "id": "obj-3",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      24.0,
      10.0,
      300.0,
      42.36
     ],
     "text": "QUASAR",
     "fontsize": 26.0,
     "textcolor": [
      1.0,
      0.62,
      0.25,
      1.0
     ],
     "linecount": 1,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-4",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      164.0,
      12.0,
      660.0,
      39.64
     ],
     "text": "Electronic sci-fi music player. The whole picture is made from the sound that is playing.\nThis is the engine room. Cmd-Alt-E (Ctrl-Alt-E on Windows) switches between this view and the player.",
     "fontsize": 12.0,
     "textcolor": [
      0.95,
      0.9,
      0.82,
      1.0
     ],
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-6",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      32.0,
      70.0,
      320.0,
      24.68
     ],
     "text": "1  CONTROL",
     "fontsize": 13.0,
     "textcolor": [
      1.0,
      0.62,
      0.25,
      1.0
     ],
     "linecount": 1,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-7",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      40.0,
      118.0,
      70.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r quasar"
    }
   },
   {
    "box": {
     "id": "obj-8",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      124.0,
      118.0,
      76.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_back"
    }
   },
   {
    "box": {
     "id": "obj-9",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 4,
     "patching_rect": [
      220.0,
      118.0,
      44.0,
      22.0
     ],
     "outlettype": [
      "int",
      "int",
      "int",
      "int"
     ],
     "text": "key"
    }
   },
   {
    "box": {
     "id": "obj-10",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 4,
     "patching_rect": [
      330.0,
      118.0,
      50.0,
      22.0
     ],
     "outlettype": [
      "int",
      "int",
      "int",
      "int"
     ],
     "text": "keyup"
    }
   },
   {
    "box": {
     "id": "obj-11",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      460.0,
      118.0,
      50.0,
      22.0
     ],
     "outlettype": [
      "int"
     ],
     "text": "active"
    }
   },
   {
    "box": {
     "id": "obj-12",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      220.0,
      150.0,
      90.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend key"
    }
   },
   {
    "box": {
     "id": "obj-13",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      330.0,
      150.0,
      104.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend keyup"
    }
   },
   {
    "box": {
     "id": "obj-14",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      460.0,
      150.0,
      108.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend active"
    }
   },
   {
    "box": {
     "id": "obj-15",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      600.0,
      112.0,
      560.0,
      39.64
     ],
     "text": "Any message to [send quasar] works like a button: play, next, seek 0.5, gravity 0.7, world 2 ...\n(full list at the top of quasar.js). So a sensor, a MIDI controller or OSC can play the player.",
     "fontsize": 12.0,
     "textcolor": [
      0.62,
      0.62,
      0.68,
      1.0
     ],
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-16",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1226.0,
      112.0,
      104.0,
      39.64
     ],
     "text": "files dropped on\nthe picture",
     "fontsize": 12.0,
     "textcolor": [
      0.62,
      0.62,
      0.68,
      1.0
     ],
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-17",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      1330.0,
      160.0,
      90.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend add"
    }
   },
   {
    "box": {
     "id": "obj-18",
     "maxclass": "newobj",
     "numinlets": 3,
     "numoutlets": 9,
     "patching_rect": [
      40.0,
      196.0,
      1400.0,
      22.0
     ],
     "outlettype": [
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      ""
     ],
     "text": "v8 quasar.js"
    }
   },
   {
    "box": {
     "id": "obj-19",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      740.0,
      164.0,
      82.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_frame"
    }
   },
   {
    "box": {
     "id": "obj-20",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      1236.0,
      164.0,
      84.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_mouse"
    }
   },
   {
    "box": {
     "id": "obj-21",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      40.0,
      234.0,
      92.0,
      22.0
     ],
     "text": "s qz_deck"
    }
   },
   {
    "box": {
     "id": "obj-22",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      213.75,
      234.0,
      92.0,
      22.0
     ],
     "text": "s qz_effects"
    }
   },
   {
    "box": {
     "id": "obj-23",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      387.5,
      234.0,
      92.0,
      22.0
     ],
     "text": "s qz_buffer_a"
    }
   },
   {
    "box": {
     "id": "obj-24",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      561.25,
      234.0,
      92.0,
      22.0
     ],
     "text": "s qz_buffer_b"
    }
   },
   {
    "box": {
     "id": "obj-25",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      735.0,
      234.0,
      92.0,
      22.0
     ],
     "text": "s qz_worlds"
    }
   },
   {
    "box": {
     "id": "obj-26",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      908.75,
      234.0,
      92.0,
      22.0
     ],
     "text": "s qz_final"
    }
   },
   {
    "box": {
     "id": "obj-27",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1082.5,
      234.0,
      92.0,
      22.0
     ],
     "text": "s qz_textures"
    }
   },
   {
    "box": {
     "id": "obj-28",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1256.25,
      234.0,
      92.0,
      22.0
     ],
     "text": "s qz_window"
    }
   },
   {
    "box": {
     "id": "obj-29",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1350.0,
      234.0,
      92.0,
      22.0
     ],
     "text": "s qz_audio"
    }
   },
   {
    "box": {
     "id": "obj-31",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      32.0,
      292.0,
      320.0,
      24.68
     ],
     "text": "2  SOUND",
     "fontsize": 13.0,
     "textcolor": [
      1.0,
      0.62,
      0.25,
      1.0
     ],
     "linecount": 1,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-32",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      360.0,
      344.0,
      210.0,
      39.64
     ],
     "text": "two tape decks: one plays, the other\nloads the next track",
     "fontsize": 12.0,
     "textcolor": [
      0.62,
      0.62,
      0.68,
      1.0
     ],
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-33",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      40.0,
      350.0,
      130.0,
      22.0
     ],
     "outlettype": [
      "float",
      "bang"
     ],
     "text": "buffer~ qz_a 1000 2"
    }
   },
   {
    "box": {
     "id": "obj-34",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      200.0,
      350.0,
      130.0,
      22.0
     ],
     "outlettype": [
      "float",
      "bang"
     ],
     "text": "buffer~ qz_b 1000 2"
    }
   },
   {
    "box": {
     "id": "obj-35",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      151.0,
      382.0,
      64.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "loaded 0"
    }
   },
   {
    "box": {
     "id": "obj-36",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      311.0,
      382.0,
      64.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "loaded 1"
    }
   },
   {
    "box": {
     "id": "obj-37",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      200.0,
      416.0,
      76.0,
      22.0
     ],
     "text": "s qz_back"
    }
   },
   {
    "box": {
     "id": "obj-38",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      40.0,
      322.0,
      92.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_buffer_a"
    }
   },
   {
    "box": {
     "id": "obj-39",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      200.0,
      322.0,
      92.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_buffer_b"
    }
   },
   {
    "box": {
     "id": "obj-40",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 4,
     "patching_rect": [
      40.0,
      494.0,
      200.0,
      22.0
     ],
     "outlettype": [
      "signal",
      "signal",
      "signal",
      "signal"
     ],
     "text": "gen~ @title deck",
     "patcher": {
      "fileversion": 1,
      "appversion": {
       "major": 9,
       "minor": 1,
       "revision": 5,
       "architecture": "x64",
       "modernui": 1
      },
      "classnamespace": "dsp.gen",
      "rect": [
       80.0,
       80.0,
       1010.0,
       820.0
      ],
      "gridsize": [
       15.0,
       15.0
      ],
      "boxes": [
       {
        "box": {
         "id": "obj-1",
         "maxclass": "codebox",
         "numinlets": 1,
         "numoutlets": 4,
         "patching_rect": [
          30.0,
          70.0,
          940.0,
          640.0
         ],
         "outlettype": [
          "",
          "",
          "",
          ""
         ],
         "code": "// DECK  -  two tape decks (buffer~ qz_a, qz_b) with one transport.\n// in1 = not used.  out1/out2 = stereo, out3 = position of the live deck in samples of its file, out4 = tape speed.\n// Pausing brakes the tape, so the pitch falls to zero; starting spins it up again.\nBuffer bufa(\"qz_a\");\nBuffer bufb(\"qz_b\");\nParam deck(0);                      // live deck: 0 = A, 1 = B (a change cross-fades)\nParam play(0);                      // 1 = run, 0 = brake\nParam speed(1);                     // tape speed; GRAVITY lowers it to 0.5 (one octave down)\nParam sra(44100); Param srb(44100); // sample rates of the two files\nParam cuea(0); Param cueb(0);       // start point of a deck when it goes live, samples\nParam seekto(0); Param seekid(0);   // jump to seekto whenever seekid changes\nParam loopon(0);                    // GLITCH: beat-synchronous loop; the tape keeps running underneath\nParam beatlen(22050); Param beatzero(0); // beat grid of the live file, samples\n\nHistory tape(0);\nHistory posa(0); History posb(0);\nHistory cross(0);\nHistory duckc(0);\nHistory loops(0);\nHistory lastdeck(0); History lastseek(0); History lastloop(0);\n\n// tape inertia: quick to start, slower to stop\ntarget = play*speed;\ndif = target - tape;\ncoef = dif > 0 ? 1 - exp(-1/(0.07*samplerate)) : 1 - exp(-1/(0.17*samplerate));\ntp = tape + dif*coef;\ntp = abs(target - tp) < 0.0005 ? target : tp;\n\npa = posa;\npb = posb;\nif (deck != lastdeck) {             // a deck goes live at its cue point\n\tif (deck < 0.5) { pa = cuea; } else { pb = cueb; }\n}\n\n// a seek: 6 ms fade out, move, 6 ms fade in\nfade = 0.006*samplerate;\ndc = seekid != lastseek ? 2*fade : duckc;\nmoving = dc > fade && dc - 1 <= fade;\ndc = max(dc - 1, 0);\nif (moving) {\n\tif (deck < 0.5) { pa = seekto; } else { pb = seekto; }\n}\ngs = dc > fade ? (dc - fade)/fade : 1 - dc/fade;\n\n// deck cross-fade, 0.25 s\ninc = 1/(0.25*samplerate);\ncr = cross + clamp(deck - cross, -inc, inc);\nga = cos(cr*pi*0.5);\ngb = sin(cr*pi*0.5);\n\n// beat loop: 1/2 beat, then 1/4, then 1/8 (it starts on the sixteenth-note grid)\nlive = deck < 0.5 ? pa : pb;\nsixteenth = max(beatlen*0.25, 64);\nls = loops;\nif (loopon > 0.5 && lastloop < 0.5) { ls = beatzero + floor((live - beatzero)/sixteenth)*sixteenth; }\nel = (live - ls)/max(beatlen, 256);\nln = (el < 2 ? 0.5 : (el < 4 ? 0.25 : 0.125))*max(beatlen, 256);\nph = (live - ls) - floor((live - ls)/ln)*ln;\nwl = loopon > 0.5 ? clamp(min(ph, ln - ph)/90, 0, 1) : 1;\nrd = loopon > 0.5 ? ls + ph : live;\nra = deck < 0.5 ? rd : pa;\nrb = deck < 0.5 ? pb : rd;\n\ncha = channels(bufa) > 1 ? 1 : 0;\nchb = channels(bufb) > 1 ? 1 : 0;\nal = peek(bufa, ra, 0, interp=\"cubic\");\nar = peek(bufa, ra, cha, interp=\"cubic\");\nbl = peek(bufb, rb, 0, interp=\"cubic\");\nbr = peek(bufb, rb, chb, interp=\"cubic\");\n\ngt = clamp(tp*6, 0, 1)*gs*wl;\nout1 = (al*ga + bl*gb)*gt;\nout2 = (ar*ga + br*gb)*gt;\nout3 = live;\nout4 = tp;\n\n// at normal speed the tape settles on whole samples, so playback is bit-exact\nif (tp == 1 && loopon < 0.5) {\n\tif (sra == samplerate) { pa = pa + (round(pa) - pa)*0.002; }\n\tif (srb == samplerate) { pb = pb + (round(pb) - pb)*0.002; }\n}\nposa = pa + tp*sra/samplerate;\nposb = pb + tp*srb/samplerate;\ntape = tp;\ncross = cr;\nduckc = dc;\nloops = ls;\nlastdeck = deck;\nlastseek = seekid;\nlastloop = loopon;\n",
         "fontface": 0,
         "fontname": "<Monospaced>",
         "fontsize": 12.0
        }
       },
       {
        "box": {
         "id": "obj-2",
         "maxclass": "newobj",
         "numinlets": 0,
         "numoutlets": 1,
         "patching_rect": [
          30.0,
          25.0,
          45.0,
          22.0
         ],
         "outlettype": [
          ""
         ],
         "text": "in 1"
        }
       },
       {
        "box": {
         "id": "obj-3",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          30.0,
          730.0,
          50.0,
          22.0
         ],
         "text": "out 1"
        }
       },
       {
        "box": {
         "id": "obj-4",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          100.0,
          730.0,
          50.0,
          22.0
         ],
         "text": "out 2"
        }
       },
       {
        "box": {
         "id": "obj-5",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          170.0,
          730.0,
          50.0,
          22.0
         ],
         "text": "out 3"
        }
       },
       {
        "box": {
         "id": "obj-6",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          240.0,
          730.0,
          50.0,
          22.0
         ],
         "text": "out 4"
        }
       }
      ],
      "lines": [
       {
        "patchline": {
         "source": [
          "obj-2",
          0
         ],
         "destination": [
          "obj-1",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-1",
          0
         ],
         "destination": [
          "obj-3",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-1",
          1
         ],
         "destination": [
          "obj-4",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-1",
          2
         ],
         "destination": [
          "obj-5",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-1",
          3
         ],
         "destination": [
          "obj-6",
          0
         ]
        }
       }
      ]
     }
    }
   },
   {
    "box": {
     "id": "obj-41",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 4,
     "patching_rect": [
      40.0,
      600.0,
      200.0,
      22.0
     ],
     "outlettype": [
      "signal",
      "signal",
      "signal",
      "signal"
     ],
     "text": "gen~ @title effects",
     "patcher": {
      "fileversion": 1,
      "appversion": {
       "major": 9,
       "minor": 1,
       "revision": 5,
       "architecture": "x64",
       "modernui": 1
      },
      "classnamespace": "dsp.gen",
      "rect": [
       80.0,
       80.0,
       1010.0,
       820.0
      ],
      "gridsize": [
       15.0,
       15.0
      ],
      "boxes": [
       {
        "box": {
         "id": "obj-1",
         "maxclass": "codebox",
         "numinlets": 2,
         "numoutlets": 4,
         "patching_rect": [
          30.0,
          70.0,
          940.0,
          640.0
         ],
         "outlettype": [
          "",
          "",
          "",
          ""
         ],
         "code": "// EFFECTS  -  GRAVITY, VACUUM, GLITCH and the JUMP sound, a feedback-delay-network space, volume.\n// With all effects at zero the signal passes through unchanged.\n// in1/in2 = stereo.  out1/out2 = after the volume (to the speakers), out3/out4 = before it (analysis, recorder).\nParam gravity(0);                   // 0..1  the low-pass closes and the space opens (the deck slows down at the same time)\nParam vacuum(0);                    // 0..1  the high-pass rises and the sound floats in a long space\nParam crush(0);                     // 0..1  sample-and-hold and bit reduction\nParam jump(0);                      // 0..1  hyperspace whoosh between two tracks\nParam volume(0.8);\n\nHistory gs(0); History vs(0); History cs(0); History js(0); History ls(0);\n// state: glitch\nHistory hc(0); History hl(0); History hr(0);\n// state: gravity low-pass\nHistory a1(0); History a2(0); History a3(0); History a4(0);\nHistory b1(0); History b2(0); History b3(0); History b4(0);\n// state: vacuum high-pass\nHistory e1(0); History e2(0); History e3(0); History e4(0);\nHistory f1(0); History f2(0); History f3(0); History f4(0);\n// state: jump sound\nHistory n1(0); History n2(0); History n3(0); History n4(0); History ep(0); History eq(0);\n// state: space\nDelay z1(8192); Delay z2(8192); Delay z3(8192); Delay z4(8192);\nDelay z5(8192); Delay z6(8192); Delay z7(8192); Delay z8(8192);\nHistory l1(0); History l2(0); History l3(0); History l4(0);\nHistory l5(0); History l6(0); History l7(0); History l8(0);\nHistory q1l(0); History q2l(0); History q1r(0); History q2r(0);\n\nks = 1 - exp(-1/(0.03*samplerate));\ngv = gs + (clamp(gravity, 0, 1) - gs)*ks;\nvv = vs + (clamp(vacuum, 0, 1) - vs)*ks;\ncv = cs + (clamp(crush, 0, 1) - cs)*ks;\njv = js + (clamp(jump, 0, 1) - js)*ks;\nvl = ls + (clamp(volume, 0, 1) - ls)*ks;\ngs = gv; vs = vv; cs = cv; js = jv; ls = vl;\n\nxl = in1;\nxr = in2;\n\n// GLITCH: sample-and-hold plus quantisation\nhn = hc - 1;\ntake = hn <= 0;\nhn = take ? 1 + floor(cv*13) : hn;\nhz = pow(2, 12 - 7*cv);\nhql = take ? round(xl*hz)/hz : hl;\nhqr = take ? round(xr*hz)/hz : hr;\nhc = hn; hl = hql; hr = hqr;\nxl = mix(xl, hql, clamp(cv*0.8, 0, 1));\nxr = mix(xr, hqr, clamp(cv*0.8, 0, 1));\n\n// GRAVITY: resonant 24 dB low-pass, 18 kHz down to 380 Hz\nfl = 18000*pow(380/18000, pow(gv, 0.7));\ng = tan(pi*min(fl, 0.45*samplerate)/samplerate);\nk = 1.42 - 0.5*gv;\nd1 = 1/(1 + g*(g + k)); d2 = g*d1; d3 = g*d2;\nt3 = xl - a2; t1 = d1*a1 + d2*t3; t2 = a2 + d2*a1 + d3*t3; a1 = 2*t1 - a1; a2 = 2*t2 - a2; fa = t2;\nt3 = fa - a4; t1 = d1*a3 + d2*t3; t2 = a4 + d2*a3 + d3*t3; a3 = 2*t1 - a3; a4 = 2*t2 - a4; fa = t2;\nu3 = xr - b2; u1 = d1*b1 + d2*u3; u2 = b2 + d2*b1 + d3*u3; b1 = 2*u1 - b1; b2 = 2*u2 - b2; fb = u2;\nu3 = fb - b4; u1 = d1*b3 + d2*u3; u2 = b4 + d2*b3 + d3*u3; b3 = 2*u1 - b3; b4 = 2*u2 - b4; fb = u2;\nml = clamp(gv*14, 0, 1);\nxl = mix(xl, fa*(1 - 0.25*gv), ml);\nxr = mix(xr, fb*(1 - 0.25*gv), ml);\n\n// VACUUM: 24 dB high-pass, 20 Hz up to 1.9 kHz\nfh = 20*pow(1900/20, pow(vv, 0.6));\ng = tan(pi*fh/samplerate);\nk = 1.2;\nd1 = 1/(1 + g*(g + k)); d2 = g*d1; d3 = g*d2;\nt3 = xl - e2; t1 = d1*e1 + d2*t3; t2 = e2 + d2*e1 + d3*t3; e1 = 2*t1 - e1; e2 = 2*t2 - e2; fa = xl - k*t1 - t2;\nt3 = fa - e4; t1 = d1*e3 + d2*t3; t2 = e4 + d2*e3 + d3*t3; e3 = 2*t1 - e3; e4 = 2*t2 - e4; fa = fa - k*t1 - t2;\nu3 = xr - f2; u1 = d1*f1 + d2*u3; u2 = f2 + d2*f1 + d3*u3; f1 = 2*u1 - f1; f2 = 2*u2 - f2; fb = xr - k*u1 - u2;\nu3 = fb - f4; u1 = d1*f3 + d2*u3; u2 = f4 + d2*f3 + d3*u3; f3 = 2*u1 - f3; f4 = 2*u2 - f4; fb = fb - k*u1 - u2;\nmh = clamp(vv*14, 0, 1);\nxl = mix(xl, fa, mh);\nxr = mix(xr, fb, mh);\n\n// JUMP: rising noise band and an engine tone\ng = tan(pi*min(260*pow(2, 5*jv), 0.4*samplerate)/samplerate);\nk = 0.55;\nd1 = 1/(1 + g*(g + k)); d2 = g*d1; d3 = g*d2;\nt3 = noise() - n2; t1 = d1*n1 + d2*t3; t2 = n2 + d2*n1 + d3*t3; n1 = 2*t1 - n1; n2 = 2*t2 - n2; wa = t1*k;\nu3 = noise() - n4; u1 = d1*n3 + d2*u3; u2 = n4 + d2*n3 + d3*u3; n3 = 2*u1 - n3; n4 = 2*u2 - n4; wb = u1*k;\nq1 = fract(ep + 55*pow(2, 3*jv)/samplerate); ep = q1;\nq2 = fract(eq + 55.6*pow(2, 3*jv)/samplerate); eq = q2;\neng = sin(twopi*q1 + 2*sin(twopi*q2))*0.10;\nja = jv*jv;\nxl = xl + ja*(0.85*wa + eng);\nxr = xr + ja*(0.85*wb - eng*0.7);\n\n// SPACE: eight-line feedback delay network, only fed by GRAVITY, VACUUM and JUMP\nsr = samplerate/44100;\nkd = 1 - exp(-twopi*(5200 - 2600*gv)/samplerate);\nr1 = l1 + (z1.read(1789*sr) - l1)*kd; l1 = r1;\nr2 = l2 + (z2.read(2143*sr) - l2)*kd; l2 = r2;\nr3 = l3 + (z3.read(2503*sr) - l3)*kd; l3 = r3;\nr4 = l4 + (z4.read(2897*sr) - l4)*kd; l4 = r4;\nr5 = l5 + (z5.read(3251*sr) - l5)*kd; l5 = r5;\nr6 = l6 + (z6.read(3613*sr) - l6)*kd; l6 = r6;\nr7 = l7 + (z7.read(4007*sr) - l7)*kd; l7 = r7;\nr8 = l8 + (z8.read(4447*sr) - l8)*kd; l8 = r8;\ns1 = r1 + r2; s2 = r1 - r2; s3 = r3 + r4; s4 = r3 - r4; s5 = r5 + r6; s6 = r5 - r6; s7 = r7 + r8; s8 = r7 - r8;\nm1 = s1 + s3; m2 = s2 + s4; m3 = s1 - s3; m4 = s2 - s4; m5 = s5 + s7; m6 = s6 + s8; m7 = s5 - s7; m8 = s6 - s8;\nfbk = 0.353553*(0.86 + 0.09*max(vv, gv*0.5));\nsend = clamp(0.32*gv + 0.62*vv + 0.35*jv, 0, 1);\nkq = 1 - exp(-twopi*190/samplerate);                // no bass in the space, so it never piles up\nq1l = q1l + (xl - q1l)*kq; wl = xl - q1l; q2l = q2l + (wl - q2l)*kq; wl = (wl - q2l)*send;\nq1r = q1r + (xr - q1r)*kq; wr = xr - q1r; q2r = q2r + (wr - q2r)*kq; wr = (wr - q2r)*send;\nz1.write(wl + fbk*(m1 + m5)); z2.write(wr + fbk*(m2 + m6));\nz3.write(wl + fbk*(m3 + m7)); z4.write(wr + fbk*(m4 + m8));\nz5.write(fbk*(m1 - m5) - wl); z6.write(fbk*(m2 - m6) - wr);\nz7.write(fbk*(m3 - m7) - wl); z8.write(fbk*(m4 - m8) - wr);\nxl = xl + 0.34*(r1 + r3 - r5 - r7);\nxr = xr + 0.34*(r2 + r4 - r6 - r8);\n\n// soft ceiling: only touches peaks above -0.9 dBFS\nal = abs(xl); ar = abs(xr);\nyl = al < 0.9 ? xl : sign(xl)*(0.9 + 0.1*tanh((al - 0.9)*10));\nyr = ar < 0.9 ? xr : sign(xr)*(0.9 + 0.1*tanh((ar - 0.9)*10));\nout1 = yl*vl*vl;\nout2 = yr*vl*vl;\nout3 = yl;\nout4 = yr;\n",
         "fontface": 0,
         "fontname": "<Monospaced>",
         "fontsize": 12.0
        }
       },
       {
        "box": {
         "id": "obj-2",
         "maxclass": "newobj",
         "numinlets": 0,
         "numoutlets": 1,
         "patching_rect": [
          30.0,
          25.0,
          45.0,
          22.0
         ],
         "outlettype": [
          ""
         ],
         "text": "in 1"
        }
       },
       {
        "box": {
         "id": "obj-3",
         "maxclass": "newobj",
         "numinlets": 0,
         "numoutlets": 1,
         "patching_rect": [
          100.0,
          25.0,
          45.0,
          22.0
         ],
         "outlettype": [
          ""
         ],
         "text": "in 2"
        }
       },
       {
        "box": {
         "id": "obj-4",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          30.0,
          730.0,
          50.0,
          22.0
         ],
         "text": "out 1"
        }
       },
       {
        "box": {
         "id": "obj-5",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          100.0,
          730.0,
          50.0,
          22.0
         ],
         "text": "out 2"
        }
       },
       {
        "box": {
         "id": "obj-6",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          170.0,
          730.0,
          50.0,
          22.0
         ],
         "text": "out 3"
        }
       },
       {
        "box": {
         "id": "obj-7",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          240.0,
          730.0,
          50.0,
          22.0
         ],
         "text": "out 4"
        }
       }
      ],
      "lines": [
       {
        "patchline": {
         "source": [
          "obj-2",
          0
         ],
         "destination": [
          "obj-1",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-3",
          0
         ],
         "destination": [
          "obj-1",
          1
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-1",
          0
         ],
         "destination": [
          "obj-4",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-1",
          1
         ],
         "destination": [
          "obj-5",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-1",
          2
         ],
         "destination": [
          "obj-6",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-1",
          3
         ],
         "destination": [
          "obj-7",
          0
         ]
        }
       }
      ]
     }
    }
   },
   {
    "box": {
     "id": "obj-42",
     "maxclass": "newobj",
     "numinlets": 4,
     "numoutlets": 1,
     "patching_rect": [
      310.0,
      690.0,
      240.0,
      22.0
     ],
     "outlettype": [
      "signal"
     ],
     "text": "gen~ @title ears",
     "patcher": {
      "fileversion": 1,
      "appversion": {
       "major": 9,
       "minor": 1,
       "revision": 5,
       "architecture": "x64",
       "modernui": 1
      },
      "classnamespace": "dsp.gen",
      "rect": [
       80.0,
       80.0,
       1010.0,
       820.0
      ],
      "gridsize": [
       15.0,
       15.0
      ],
      "boxes": [
       {
        "box": {
         "id": "obj-1",
         "maxclass": "codebox",
         "numinlets": 4,
         "numoutlets": 1,
         "patching_rect": [
          30.0,
          70.0,
          940.0,
          640.0
         ],
         "outlettype": [
          ""
         ],
         "code": "// EARS  -  what the picture hears.  64 constant-Q bands (32 Hz .. 16 kHz, seven per octave), beat pulses, levels.\n// The values are written to buffer~ qz_tap; quasar.js reads them once per video frame.\n//   0-63 band envelopes | 64 kick | 65 snare | 66 hats | 67 level L | 68 level R | 69 position | 70 tape speed | 71 sample clock\n// in1/in2 = stereo after the effects, in3 = position, in4 = tape speed.\nBuffer tap(\"qz_tap\");\nData c1(64); Data c2(64); Data c3(64); Data ck(64); Data at(64);   // filter coefficients, computed once\nData s1(64); Data s2(64); Data s3(64); Data s4(64); Data ev(64);   // filter states and envelopes\nHistory ready(0); History count(0); History clock(0);\n// state: beat pulses\nHistory lo(0); History lo2(0); History ef(0); History es(0); History kp(0); History kw(0);\nHistory h1(0); History h2(0); History sf(0); History ss(0); History sp(0); History sw(0);\nHistory t1(0); History hf(0); History hs(0); History hp(0);\nHistory ll(0); History lr(0);\n\nif (ready != samplerate) {\n\tfor (i = 0; i < 64; i += 1) {\n\t\tf = 32*pow(2, i*9/63);\n\t\tq = 3 + 5*clamp(i/40, 0, 1);\n\t\tg = tan(pi*f/samplerate);\n\t\tk = 1/q;\n\t\ta = 1/(1 + g*(g + k));\n\t\tpoke(c1, a, i); poke(c2, g*a, i); poke(c3, g*g*a, i); poke(ck, k, i);\n\t\tpoke(at, 1 - exp(-1/(samplerate*(0.002 + 0.25/f))), i);\n\t}\n\tready = samplerate;\n}\n\nm = 0.5*(in1 + in2);\nrel = exp(-1/(0.085*samplerate));\nfor (i = 0; i < 64; i += 1) {\n\ta1 = peek(c1, i); a2 = peek(c2, i); a3 = peek(c3, i); k = peek(ck, i);\n\tz1 = peek(s1, i); z2 = peek(s2, i);\n\tv3 = m - z2; v1 = a1*z1 + a2*v3; v2 = z2 + a2*z1 + a3*v3;\n\tpoke(s1, 2*v1 - z1, i); poke(s2, 2*v2 - z2, i);\n\tx = v1*k;\n\tz3 = peek(s3, i); z4 = peek(s4, i);\n\tv3 = x - z4; v1 = a1*z3 + a2*v3; v2 = z4 + a2*z3 + a3*v3;\n\tpoke(s3, 2*v1 - z3, i); poke(s4, 2*v2 - z4, i);\n\tx = abs(v1*k);\n\told = peek(ev, i);\n\tpoke(ev, x > old ? old + (x - old)*peek(at, i) : old*rel, i);\n}\n\n// beat pulses: a short envelope that jumps above its own slow average\nkl = 1 - exp(-twopi*105/samplerate);\nlo = lo + (m - lo)*kl;\nlo2 = lo2 + (lo - lo2)*kl;\nx = abs(lo2);\nef = max(x, ef*exp(-1/(0.045*samplerate)));\nes = es + (ef - es)*(1 - exp(-1/(0.35*samplerate)));\nhit = ef > es*1.45 && ef > 0.03 && kw <= 0;\nkw = hit ? 0.17*samplerate : max(kw - 1, 0);\nkp = hit ? 1 : kp*exp(-1/(0.16*samplerate));\n\nh1 = h1 + (m - h1)*(1 - exp(-twopi*1900/samplerate));\nh2 = h2 + ((m - h1) - h2)*(1 - exp(-twopi*6000/samplerate));\nx = abs(h2);\nsf = max(x, sf*exp(-1/(0.03*samplerate)));\nss = ss + (sf - ss)*(1 - exp(-1/(0.4*samplerate)));\nhit = sf > ss*2.1 && sf > 0.02 && sw <= 0;\nsw = hit ? 0.14*samplerate : max(sw - 1, 0);\nsp = hit ? 1 : sp*exp(-1/(0.12*samplerate));\n\nt1 = t1 + (m - t1)*(1 - exp(-twopi*9000/samplerate));\nx = abs(m - t1);\nhf = max(x, hf*exp(-1/(0.015*samplerate)));\nhs = hs + (hf - hs)*(1 - exp(-1/(0.25*samplerate)));\nhp = max(clamp((hf/max(hs, 0.0005) - 1.3)*0.8, 0, 1), hp*exp(-1/(0.05*samplerate)));\n\nkv = 1 - exp(-1/(0.05*samplerate));\nll = ll + (in1*in1 - ll)*kv;\nlr = lr + (in2*in2 - lr)*kv;\n\nclock = clock + 1;\ncount = count + 1;\nif (count >= 128) {\n\tcount = 0;\n\tfor (i = 0; i < 64; i += 1) { poke(tap, peek(ev, i), i); }\n\tpoke(tap, kp, 64); poke(tap, sp, 65); poke(tap, hp, 66);\n\tpoke(tap, sqrt(ll), 67); poke(tap, sqrt(lr), 68);\n\tpoke(tap, in3/65536, 69); poke(tap, in4, 70); poke(tap, clock - floor(clock/1000000)*1000000, 71);\n}\nout1 = kp;\n",
         "fontface": 0,
         "fontname": "<Monospaced>",
         "fontsize": 12.0
        }
       },
       {
        "box": {
         "id": "obj-2",
         "maxclass": "newobj",
         "numinlets": 0,
         "numoutlets": 1,
         "patching_rect": [
          30.0,
          25.0,
          45.0,
          22.0
         ],
         "outlettype": [
          ""
         ],
         "text": "in 1"
        }
       },
       {
        "box": {
         "id": "obj-3",
         "maxclass": "newobj",
         "numinlets": 0,
         "numoutlets": 1,
         "patching_rect": [
          100.0,
          25.0,
          45.0,
          22.0
         ],
         "outlettype": [
          ""
         ],
         "text": "in 2"
        }
       },
       {
        "box": {
         "id": "obj-4",
         "maxclass": "newobj",
         "numinlets": 0,
         "numoutlets": 1,
         "patching_rect": [
          170.0,
          25.0,
          45.0,
          22.0
         ],
         "outlettype": [
          ""
         ],
         "text": "in 3"
        }
       },
       {
        "box": {
         "id": "obj-5",
         "maxclass": "newobj",
         "numinlets": 0,
         "numoutlets": 1,
         "patching_rect": [
          240.0,
          25.0,
          45.0,
          22.0
         ],
         "outlettype": [
          ""
         ],
         "text": "in 4"
        }
       },
       {
        "box": {
         "id": "obj-6",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          30.0,
          730.0,
          50.0,
          22.0
         ],
         "text": "out 1"
        }
       }
      ],
      "lines": [
       {
        "patchline": {
         "source": [
          "obj-2",
          0
         ],
         "destination": [
          "obj-1",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-3",
          0
         ],
         "destination": [
          "obj-1",
          1
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-4",
          0
         ],
         "destination": [
          "obj-1",
          2
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-5",
          0
         ],
         "destination": [
          "obj-1",
          3
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-1",
          0
         ],
         "destination": [
          "obj-6",
          0
         ]
        }
       }
      ]
     }
    }
   },
   {
    "box": {
     "id": "obj-43",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      40.0,
      464.0,
      76.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_deck"
    }
   },
   {
    "box": {
     "id": "obj-44",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      40.0,
      566.0,
      86.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_effects"
    }
   },
   {
    "box": {
     "id": "obj-45",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      310.0,
      488.0,
      260.0,
      39.64
     ],
     "text": "playback with tape inertia, seek, beat loop,\ncross-fade. Out 3 = position, out 4 = speed",
     "fontsize": 12.0,
     "textcolor": [
      0.62,
      0.62,
      0.68,
      1.0
     ],
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-46",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      270.0,
      806.0,
      290.0,
      55.96
     ],
     "text": "effects: GRAVITY, VACUUM, GLITCH, jump sound,\nspace, volume. Out 1-2 go to the speakers,\nout 3-4 are taken before the volume",
     "fontsize": 12.0,
     "textcolor": [
      0.62,
      0.62,
      0.68,
      1.0
     ],
     "linecount": 3
    }
   },
   {
    "box": {
     "id": "obj-47",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      310.0,
      716.0,
      268.0,
      39.64
     ],
     "text": "64 bands and beat pulses, written to\nbuffer~ qz_tap. quasar.js reads it every frame",
     "fontsize": 12.0,
     "textcolor": [
      0.62,
      0.62,
      0.68,
      1.0
     ],
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-48",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      310.0,
      758.0,
      170.0,
      22.0
     ],
     "outlettype": [
      "float",
      "bang"
     ],
     "text": "buffer~ qz_tap @samps 128"
    }
   },
   {
    "box": {
     "id": "obj-49",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "patching_rect": [
      40.0,
      852.0,
      90.0,
      22.0
     ],
     "outlettype": [
      "",
      "",
      ""
     ],
     "text": "route on rec"
    }
   },
   {
    "box": {
     "id": "obj-50",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      40.0,
      884.0,
      84.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "startwindow"
    }
   },
   {
    "box": {
     "id": "obj-51",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 0,
     "patching_rect": [
      40.0,
      940.0,
      70.0,
      22.0
     ],
     "text": "dac~ 1 2"
    }
   },
   {
    "box": {
     "id": "obj-52",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      180.0,
      940.0,
      84.0,
      22.0
     ],
     "outlettype": [
      "signal"
     ],
     "text": "sfrecord~ 2"
    }
   },
   {
    "box": {
     "id": "obj-53",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      270.0,
      942.0,
      200.0,
      23.32
     ],
     "text": "key R records to recordings/",
     "fontsize": 12.0,
     "textcolor": [
      0.62,
      0.62,
      0.68,
      1.0
     ],
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-54",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      40.0,
      820.0,
      80.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_audio"
    }
   },
   {
    "box": {
     "id": "obj-56",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      612.0,
      292.0,
      320.0,
      24.68
     ],
     "text": "3  PICTURE",
     "fontsize": 13.0,
     "textcolor": [
      1.0,
      0.62,
      0.25,
      1.0
     ],
     "linecount": 1,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-57",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 7,
     "patching_rect": [
      620.0,
      350.0,
      330.0,
      22.0
     ],
     "outlettype": [
      "",
      "",
      "",
      "",
      "",
      "",
      ""
     ],
     "text": "route world history wave hud clock picture"
    }
   },
   {
    "box": {
     "id": "obj-58",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      620.0,
      322.0,
      92.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_textures"
    }
   },
   {
    "box": {
     "id": "obj-59",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      990.0,
      322.0,
      452.0,
      36.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.texture qz @name qz_history @type float32 @rectangle 0 @filter linear linear @wrap clampedge repeat clampedge"
    }
   },
   {
    "box": {
     "id": "obj-60",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      990.0,
      372.0,
      380.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.texture qz @name qz_wave @type float32 @rectangle 0"
    }
   },
   {
    "box": {
     "id": "obj-61",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      990.0,
      402.0,
      380.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.texture qz @name qz_hud @type char @rectangle 0"
    }
   },
   {
    "box": {
     "id": "obj-62",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      990.0,
      432.0,
      380.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.texture qz @name qz_clock @type char @rectangle 0"
    }
   },
   {
    "box": {
     "id": "obj-63",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      720.0,
      400.0,
      60.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "t l l"
    }
   },
   {
    "box": {
     "id": "obj-64",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      620.0,
      436.0,
      119.0,
      22.0
     ],
     "outlettype": [
      "",
      "",
      ""
     ],
     "text": "gate 3"
    }
   },
   {
    "box": {
     "id": "obj-65",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 4,
     "patching_rect": [
      790.0,
      472.0,
      119.0,
      22.0
     ],
     "outlettype": [
      "",
      "",
      "",
      ""
     ],
     "text": "route 1 2 3"
    }
   },
   {
    "box": {
     "id": "obj-66",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      790.0,
      440.0,
      84.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_worlds"
    }
   },
   {
    "box": {
     "id": "obj-67",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      620.0,
      512.0,
      560.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.slab qz @file qz_world1_singularity.jxs @inputs 1 @adapt 0 @dim 1600 900 @type float16 @rectangle 0"
    }
   },
   {
    "box": {
     "id": "obj-68",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      620.0,
      541.0,
      560.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.slab qz @file qz_world2_hyperspace.jxs @inputs 1 @adapt 0 @dim 1600 900 @type float16 @rectangle 0"
    }
   },
   {
    "box": {
     "id": "obj-69",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      620.0,
      570.0,
      560.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.slab qz @file qz_world3_titan.jxs @inputs 1 @adapt 0 @dim 1600 900 @type float16 @rectangle 0"
    }
   },
   {
    "box": {
     "id": "obj-70",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      620.0,
      618.0,
      60.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "t l l"
    }
   },
   {
    "box": {
     "id": "obj-71",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      620.0,
      652.0,
      70.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "p bloom",
     "patcher": {
      "fileversion": 1,
      "appversion": {
       "major": 9,
       "minor": 1,
       "revision": 5,
       "architecture": "x64",
       "modernui": 1
      },
      "classnamespace": "box",
      "rect": [
       120.0,
       120.0,
       1120.0,
       520.0
      ],
      "gridsize": [
       15.0,
       15.0
      ],
      "boxes": [
       {
        "box": {
         "id": "obj-1",
         "maxclass": "comment",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          20.0,
          8.0,
          760.0,
          23.32
         ],
         "text": "BLOOM: the bright parts of the picture are shrunk six times, then blurred and added on the way back up.",
         "fontsize": 12.0,
         "textcolor": [
          0.95,
          0.9,
          0.82,
          1.0
         ],
         "linecount": 1
        }
       },
       {
        "box": {
         "id": "obj-2",
         "maxclass": "inlet",
         "numinlets": 0,
         "numoutlets": 1,
         "patching_rect": [
          30.0,
          40.0,
          30.0,
          30.0
         ],
         "outlettype": [
          ""
         ],
         "comment": "world picture"
        }
       },
       {
        "box": {
         "id": "obj-3",
         "maxclass": "inlet",
         "numinlets": 0,
         "numoutlets": 1,
         "patching_rect": [
          330.0,
          40.0,
          30.0,
          30.0
         ],
         "outlettype": [
          ""
         ],
         "comment": "interface"
        }
       },
       {
        "box": {
         "id": "obj-4",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 2,
         "patching_rect": [
          30.0,
          90.0,
          560.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "jit.gl.slab qz @file qz_bloom_down.jxs @type float16 @rectangle 0 @dimscale 0.5 0.5 @param uAdd 0.6"
        }
       },
       {
        "box": {
         "id": "obj-5",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 2,
         "patching_rect": [
          640.0,
          118.0,
          440.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "jit.gl.slab qz @file qz_bloom_up.jxs @type float16 @rectangle 0 @dimscale 2 2"
        }
       },
       {
        "box": {
         "id": "obj-6",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 2,
         "patching_rect": [
          30.0,
          150.0,
          560.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "jit.gl.slab qz @file qz_bloom_down.jxs @type float16 @rectangle 0 @dimscale 0.5 0.5"
        }
       },
       {
        "box": {
         "id": "obj-7",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 2,
         "patching_rect": [
          640.0,
          178.0,
          440.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "jit.gl.slab qz @file qz_bloom_up.jxs @type float16 @rectangle 0 @dimscale 2 2"
        }
       },
       {
        "box": {
         "id": "obj-8",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 2,
         "patching_rect": [
          30.0,
          210.0,
          560.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "jit.gl.slab qz @file qz_bloom_down.jxs @type float16 @rectangle 0 @dimscale 0.5 0.5"
        }
       },
       {
        "box": {
         "id": "obj-9",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 2,
         "patching_rect": [
          640.0,
          238.0,
          440.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "jit.gl.slab qz @file qz_bloom_up.jxs @type float16 @rectangle 0 @dimscale 2 2"
        }
       },
       {
        "box": {
         "id": "obj-10",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 2,
         "patching_rect": [
          30.0,
          270.0,
          560.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "jit.gl.slab qz @file qz_bloom_down.jxs @type float16 @rectangle 0 @dimscale 0.5 0.5"
        }
       },
       {
        "box": {
         "id": "obj-11",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 2,
         "patching_rect": [
          640.0,
          298.0,
          440.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "jit.gl.slab qz @file qz_bloom_up.jxs @type float16 @rectangle 0 @dimscale 2 2"
        }
       },
       {
        "box": {
         "id": "obj-12",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 2,
         "patching_rect": [
          30.0,
          330.0,
          560.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "jit.gl.slab qz @file qz_bloom_down.jxs @type float16 @rectangle 0 @dimscale 0.5 0.5"
        }
       },
       {
        "box": {
         "id": "obj-13",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 2,
         "patching_rect": [
          640.0,
          358.0,
          440.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "jit.gl.slab qz @file qz_bloom_up.jxs @type float16 @rectangle 0 @dimscale 2 2"
        }
       },
       {
        "box": {
         "id": "obj-14",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 2,
         "patching_rect": [
          30.0,
          390.0,
          560.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "jit.gl.slab qz @file qz_bloom_down.jxs @type float16 @rectangle 0 @dimscale 0.5 0.5"
        }
       },
       {
        "box": {
         "id": "obj-15",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 2,
         "patching_rect": [
          30.0,
          118.0,
          60.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "t l l"
        }
       },
       {
        "box": {
         "id": "obj-16",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 2,
         "patching_rect": [
          30.0,
          178.0,
          60.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "t l l"
        }
       },
       {
        "box": {
         "id": "obj-17",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 2,
         "patching_rect": [
          30.0,
          238.0,
          60.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "t l l"
        }
       },
       {
        "box": {
         "id": "obj-18",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 2,
         "patching_rect": [
          30.0,
          298.0,
          60.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "t l l"
        }
       },
       {
        "box": {
         "id": "obj-19",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 2,
         "patching_rect": [
          30.0,
          358.0,
          60.0,
          22.0
         ],
         "outlettype": [
          "",
          ""
         ],
         "text": "t l l"
        }
       },
       {
        "box": {
         "id": "obj-20",
         "maxclass": "outlet",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          640.0,
          60.0,
          30.0,
          30.0
         ],
         "comment": "glow"
        }
       }
      ],
      "lines": [
       {
        "patchline": {
         "source": [
          "obj-2",
          0
         ],
         "destination": [
          "obj-4",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-3",
          0
         ],
         "destination": [
          "obj-4",
          1
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-4",
          0
         ],
         "destination": [
          "obj-15",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-15",
          0
         ],
         "destination": [
          "obj-6",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-15",
          1
         ],
         "destination": [
          "obj-5",
          1
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-6",
          0
         ],
         "destination": [
          "obj-16",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-16",
          0
         ],
         "destination": [
          "obj-8",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-16",
          1
         ],
         "destination": [
          "obj-7",
          1
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-8",
          0
         ],
         "destination": [
          "obj-17",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-17",
          0
         ],
         "destination": [
          "obj-10",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-17",
          1
         ],
         "destination": [
          "obj-9",
          1
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-10",
          0
         ],
         "destination": [
          "obj-18",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-18",
          0
         ],
         "destination": [
          "obj-12",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-18",
          1
         ],
         "destination": [
          "obj-11",
          1
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-12",
          0
         ],
         "destination": [
          "obj-19",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-19",
          0
         ],
         "destination": [
          "obj-14",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-19",
          1
         ],
         "destination": [
          "obj-13",
          1
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-14",
          0
         ],
         "destination": [
          "obj-13",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-13",
          0
         ],
         "destination": [
          "obj-11",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-11",
          0
         ],
         "destination": [
          "obj-9",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-9",
          0
         ],
         "destination": [
          "obj-7",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-7",
          0
         ],
         "destination": [
          "obj-5",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "obj-5",
          0
         ],
         "destination": [
          "obj-20",
          0
         ]
        }
       }
      ]
     }
    }
   },
   {
    "box": {
     "id": "obj-72",
     "maxclass": "newobj",
     "numinlets": 6,
     "numoutlets": 2,
     "patching_rect": [
      620.0,
      712.0,
      520.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.slab qz @file qz_final.jxs @inputs 6 @adapt 0 @dim 2560 1440 @type char @rectangle 0"
    }
   },
   {
    "box": {
     "id": "obj-73",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      720.0,
      682.0,
      72.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_final"
    }
   },
   {
    "box": {
     "id": "obj-74",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      620.0,
      752.0,
      84.0,
      22.0
     ],
     "text": "s qz_picture"
    }
   },
   {
    "box": {
     "id": "obj-75",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1210.0,
      500.0,
      200.0,
      23.32
     ],
     "text": "key S: save the picture",
     "fontsize": 12.0,
     "textcolor": [
      0.62,
      0.62,
      0.68,
      1.0
     ],
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-76",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1100.0,
      470.0,
      76.0,
      22.0
     ],
     "text": "s qz_save"
    }
   },
   {
    "box": {
     "id": "obj-77",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      1210.0,
      524.0,
      76.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_save"
    }
   },
   {
    "box": {
     "id": "obj-78",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1210.0,
      554.0,
      60.0,
      22.0
     ],
     "outlettype": [
      "bang",
      ""
     ],
     "text": "t b s"
    }
   },
   {
    "box": {
     "id": "obj-79",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      1251.0,
      652.0,
      56.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "zl reg"
    }
   },
   {
    "box": {
     "id": "obj-80",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1210.0,
      584.0,
      60.0,
      22.0
     ],
     "outlettype": [
      "bang",
      "int"
     ],
     "text": "t b 1"
    }
   },
   {
    "box": {
     "id": "obj-81",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1210.0,
      614.0,
      66.0,
      22.0
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 200"
    }
   },
   {
    "box": {
     "id": "obj-82",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1170.0,
      652.0,
      60.0,
      22.0
     ],
     "outlettype": [
      "bang",
      "int"
     ],
     "text": "t b 0"
    }
   },
   {
    "box": {
     "id": "obj-83",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1330.0,
      652.0,
      60.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "gate"
    }
   },
   {
    "box": {
     "id": "obj-84",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      1362.0,
      614.0,
      84.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_picture"
    }
   },
   {
    "box": {
     "id": "obj-85",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1170.0,
      700.0,
      130.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "exportimage $1 png"
    }
   },
   {
    "box": {
     "id": "obj-86",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1210.0,
      752.0,
      236.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.matrix 4 char 1280 720 @adapt 1"
    }
   },
   {
    "box": {
     "id": "obj-88",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      612.0,
      816.0,
      320.0,
      24.68
     ],
     "text": "4  WINDOW",
     "fontsize": 13.0,
     "textcolor": [
      1.0,
      0.62,
      0.25,
      1.0
     ],
     "linecount": 1,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-89",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      760.0,
      824.0,
      84.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_picture"
    }
   },
   {
    "box": {
     "id": "obj-90",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      890.0,
      976.0,
      84.0,
      22.0
     ],
     "text": "s qz_mouse"
    }
   },
   {
    "box": {
     "id": "obj-91",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 6,
     "patching_rect": [
      990.0,
      852.0,
      250.0,
      22.0
     ],
     "outlettype": [
      "",
      "",
      "",
      "",
      "",
      ""
     ],
     "text": "route view full open screen clean"
    }
   },
   {
    "box": {
     "id": "obj-92",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      990.0,
      824.0,
      86.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_window"
    }
   },
   {
    "box": {
     "id": "obj-93",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      890.0,
      884.0,
      98.0,
      22.0
     ],
     "text": "s qz_view_rect"
    }
   },
   {
    "box": {
     "id": "obj-94",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      92.0,
      98.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_view_rect"
    }
   },
   {
    "box": {
     "id": "obj-95",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1000.0,
      884.0,
      112.0,
      22.0
     ],
     "text": "s qz_full_window"
    }
   },
   {
    "box": {
     "id": "obj-96",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1124.0,
      884.0,
      108.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "opendialog sound"
    }
   },
   {
    "box": {
     "id": "obj-97",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      1124.0,
      914.0,
      84.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend add"
    }
   },
   {
    "box": {
     "id": "obj-98",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1246.0,
      884.0,
      74.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "screensize"
    }
   },
   {
    "box": {
     "id": "obj-99",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      1246.0,
      914.0,
      98.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend screen"
    }
   },
   {
    "box": {
     "id": "obj-100",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1362.0,
      884.0,
      46.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "clean"
    }
   },
   {
    "box": {
     "id": "obj-101",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1362.0,
      914.0,
      80.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "thispatcher"
    }
   },
   {
    "box": {
     "id": "obj-102",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1190.0,
      944.0,
      76.0,
      22.0
     ],
     "text": "s qz_back"
    }
   },
   {
    "box": {
     "id": "obj-104",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      32.0,
      1036.0,
      320.0,
      24.68
     ],
     "text": "5  3D ENGINE AND FULL SCREEN",
     "fontsize": 13.0,
     "textcolor": [
      1.0,
      0.62,
      0.25,
      1.0
     ],
     "linecount": 1,
     "fontface": 1
    }
   },
   {
    "box": {
     "id": "obj-105",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "patching_rect": [
      40.0,
      1068.0,
      440.0,
      22.0
     ],
     "outlettype": [
      "",
      "",
      ""
     ],
     "text": "jit.world qz @enable 1 @visible 0 @displaylink 1 @sync 1 @erase_color 0 0 0 1"
    }
   },
   {
    "box": {
     "id": "obj-106",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      253.0,
      1104.0,
      82.0,
      22.0
     ],
     "text": "s qz_frame"
    }
   },
   {
    "box": {
     "id": "obj-107",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      345.0,
      1096.0,
      210.0,
      39.64
     ],
     "text": "draws off screen and sends one\nbang before every frame",
     "fontsize": 12.0,
     "textcolor": [
      0.62,
      0.62,
      0.68,
      1.0
     ],
     "linecount": 2
    }
   },
   {
    "box": {
     "id": "obj-108",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      620.0,
      1068.0,
      110.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_full_window"
    }
   },
   {
    "box": {
     "id": "obj-109",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      830.0,
      1068.0,
      84.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "r qz_picture"
    }
   },
   {
    "box": {
     "id": "obj-110",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      740.0,
      1068.0,
      80.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "route visible"
    }
   },
   {
    "box": {
     "id": "obj-111",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      740.0,
      1104.0,
      109.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "gate"
    }
   },
   {
    "box": {
     "id": "obj-112",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "patching_rect": [
      930.0,
      1104.0,
      510.0,
      22.0
     ],
     "outlettype": [
      "",
      "",
      ""
     ],
     "text": "jit.world qz_full @enable 0 @visible 0 @fsmenubar 0 @esc_fullscreen 0 @size 640 360"
    }
   },
   {
    "box": {
     "id": "obj-113",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1356.0,
      1068.0,
      84.0,
      22.0
     ],
     "text": "s qz_mouse"
    }
   },
   {
    "box": {
     "id": "obj-114",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      930.0,
      1070.0,
      230.0,
      23.32
     ],
     "text": "full screen has a window of its own",
     "fontsize": 12.0,
     "textcolor": [
      0.62,
      0.62,
      0.68,
      1.0
     ],
     "linecount": 1
    }
   },
   {
    "box": {
     "id": "obj-5",
     "maxclass": "panel",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20.0,
      62.0,
      1440.0,
      208.0
     ],
     "bgcolor": [
      0.115,
      0.115,
      0.145,
      1.0
     ],
     "border": 1,
     "bordercolor": [
      0.24,
      0.24,
      0.29,
      1.0
     ],
     "rounded": 8,
     "mode": 0,
     "background": 1
    }
   },
   {
    "box": {
     "id": "obj-30",
     "maxclass": "panel",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20.0,
      284.0,
      560.0,
      730.0
     ],
     "bgcolor": [
      0.115,
      0.115,
      0.145,
      1.0
     ],
     "border": 1,
     "bordercolor": [
      0.24,
      0.24,
      0.29,
      1.0
     ],
     "rounded": 8,
     "mode": 0,
     "background": 1
    }
   },
   {
    "box": {
     "id": "obj-55",
     "maxclass": "panel",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      600.0,
      284.0,
      860.0,
      510.0
     ],
     "bgcolor": [
      0.115,
      0.115,
      0.145,
      1.0
     ],
     "border": 1,
     "bordercolor": [
      0.24,
      0.24,
      0.29,
      1.0
     ],
     "rounded": 8,
     "mode": 0,
     "background": 1
    }
   },
   {
    "box": {
     "id": "obj-87",
     "maxclass": "panel",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      600.0,
      808.0,
      860.0,
      206.0
     ],
     "bgcolor": [
      0.115,
      0.115,
      0.145,
      1.0
     ],
     "border": 1,
     "bordercolor": [
      0.24,
      0.24,
      0.29,
      1.0
     ],
     "rounded": 8,
     "mode": 0,
     "background": 1
    }
   },
   {
    "box": {
     "id": "obj-103",
     "maxclass": "panel",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20.0,
      1028.0,
      1440.0,
      116.0
     ],
     "bgcolor": [
      0.115,
      0.115,
      0.145,
      1.0
     ],
     "border": 1,
     "bordercolor": [
      0.24,
      0.24,
      0.29,
      1.0
     ],
     "rounded": 8,
     "mode": 0,
     "background": 1
    }
   }
  ],
  "lines": [
   {
    "patchline": {
     "source": [
      "obj-9",
      0
     ],
     "destination": [
      "obj-12",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-10",
      0
     ],
     "destination": [
      "obj-13",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-11",
      0
     ],
     "destination": [
      "obj-14",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-1",
      0
     ],
     "destination": [
      "obj-17",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-7",
      0
     ],
     "destination": [
      "obj-18",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-8",
      0
     ],
     "destination": [
      "obj-18",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-12",
      0
     ],
     "destination": [
      "obj-18",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-13",
      0
     ],
     "destination": [
      "obj-18",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-14",
      0
     ],
     "destination": [
      "obj-18",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-17",
      0
     ],
     "destination": [
      "obj-18",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-19",
      0
     ],
     "destination": [
      "obj-18",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-20",
      0
     ],
     "destination": [
      "obj-18",
      2
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-18",
      0
     ],
     "destination": [
      "obj-21",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-18",
      1
     ],
     "destination": [
      "obj-22",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-18",
      2
     ],
     "destination": [
      "obj-23",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-18",
      3
     ],
     "destination": [
      "obj-24",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-18",
      4
     ],
     "destination": [
      "obj-25",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-18",
      5
     ],
     "destination": [
      "obj-26",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-18",
      6
     ],
     "destination": [
      "obj-27",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-18",
      7
     ],
     "destination": [
      "obj-28",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-18",
      8
     ],
     "destination": [
      "obj-29",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-38",
      0
     ],
     "destination": [
      "obj-33",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-39",
      0
     ],
     "destination": [
      "obj-34",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-33",
      1
     ],
     "destination": [
      "obj-35",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-35",
      0
     ],
     "destination": [
      "obj-37",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-34",
      1
     ],
     "destination": [
      "obj-36",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-36",
      0
     ],
     "destination": [
      "obj-37",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-43",
      0
     ],
     "destination": [
      "obj-40",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-44",
      0
     ],
     "destination": [
      "obj-41",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-54",
      0
     ],
     "destination": [
      "obj-49",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-49",
      0
     ],
     "destination": [
      "obj-50",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-49",
      1
     ],
     "destination": [
      "obj-52",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-50",
      0
     ],
     "destination": [
      "obj-51",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-40",
      0
     ],
     "destination": [
      "obj-41",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-40",
      1
     ],
     "destination": [
      "obj-41",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-40",
      2
     ],
     "destination": [
      "obj-42",
      2
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-40",
      3
     ],
     "destination": [
      "obj-42",
      3
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-41",
      0
     ],
     "destination": [
      "obj-51",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-41",
      1
     ],
     "destination": [
      "obj-51",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-41",
      2
     ],
     "destination": [
      "obj-42",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-41",
      3
     ],
     "destination": [
      "obj-42",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-41",
      2
     ],
     "destination": [
      "obj-52",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-41",
      3
     ],
     "destination": [
      "obj-52",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-58",
      0
     ],
     "destination": [
      "obj-57",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-66",
      0
     ],
     "destination": [
      "obj-65",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-73",
      0
     ],
     "destination": [
      "obj-72",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-65",
      0
     ],
     "destination": [
      "obj-67",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-64",
      0
     ],
     "destination": [
      "obj-67",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-67",
      0
     ],
     "destination": [
      "obj-70",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-65",
      1
     ],
     "destination": [
      "obj-68",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-64",
      1
     ],
     "destination": [
      "obj-68",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-68",
      0
     ],
     "destination": [
      "obj-70",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-65",
      2
     ],
     "destination": [
      "obj-69",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-64",
      2
     ],
     "destination": [
      "obj-69",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-69",
      0
     ],
     "destination": [
      "obj-70",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-57",
      0
     ],
     "destination": [
      "obj-64",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-57",
      1
     ],
     "destination": [
      "obj-59",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-57",
      2
     ],
     "destination": [
      "obj-60",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-57",
      3
     ],
     "destination": [
      "obj-61",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-57",
      4
     ],
     "destination": [
      "obj-62",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-59",
      0
     ],
     "destination": [
      "obj-63",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-63",
      1
     ],
     "destination": [
      "obj-72",
      4
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-63",
      0
     ],
     "destination": [
      "obj-64",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-60",
      0
     ],
     "destination": [
      "obj-72",
      3
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-61",
      0
     ],
     "destination": [
      "obj-72",
      2
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-61",
      0
     ],
     "destination": [
      "obj-71",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-62",
      0
     ],
     "destination": [
      "obj-72",
      5
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-70",
      1
     ],
     "destination": [
      "obj-72",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-70",
      0
     ],
     "destination": [
      "obj-71",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-71",
      0
     ],
     "destination": [
      "obj-72",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-72",
      0
     ],
     "destination": [
      "obj-74",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-57",
      5
     ],
     "destination": [
      "obj-76",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-77",
      0
     ],
     "destination": [
      "obj-78",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-78",
      1
     ],
     "destination": [
      "obj-79",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-78",
      0
     ],
     "destination": [
      "obj-80",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-80",
      1
     ],
     "destination": [
      "obj-83",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-80",
      0
     ],
     "destination": [
      "obj-81",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-81",
      0
     ],
     "destination": [
      "obj-82",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-82",
      1
     ],
     "destination": [
      "obj-83",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-82",
      0
     ],
     "destination": [
      "obj-79",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-79",
      0
     ],
     "destination": [
      "obj-85",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-85",
      0
     ],
     "destination": [
      "obj-86",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-84",
      0
     ],
     "destination": [
      "obj-83",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-83",
      0
     ],
     "destination": [
      "obj-86",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-89",
      0
     ],
     "destination": [
      "obj-2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-2",
      1
     ],
     "destination": [
      "obj-90",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-92",
      0
     ],
     "destination": [
      "obj-91",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-91",
      0
     ],
     "destination": [
      "obj-2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-91",
      0
     ],
     "destination": [
      "obj-93",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-94",
      0
     ],
     "destination": [
      "obj-1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-91",
      1
     ],
     "destination": [
      "obj-95",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-91",
      2
     ],
     "destination": [
      "obj-96",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-91",
      3
     ],
     "destination": [
      "obj-98",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-91",
      4
     ],
     "destination": [
      "obj-100",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-100",
      0
     ],
     "destination": [
      "obj-101",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-96",
      0
     ],
     "destination": [
      "obj-97",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-97",
      0
     ],
     "destination": [
      "obj-102",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-98",
      0
     ],
     "destination": [
      "obj-99",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-99",
      0
     ],
     "destination": [
      "obj-102",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-105",
      1
     ],
     "destination": [
      "obj-106",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-108",
      0
     ],
     "destination": [
      "obj-110",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-108",
      0
     ],
     "destination": [
      "obj-112",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-110",
      0
     ],
     "destination": [
      "obj-111",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-109",
      0
     ],
     "destination": [
      "obj-111",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-111",
      0
     ],
     "destination": [
      "obj-112",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "obj-112",
      2
     ],
     "destination": [
      "obj-113",
      0
     ]
    }
   }
  ],
  "openinpresentation": 1,
  "toolbarvisible": 0,
  "enablehscroll": 1,
  "enablevscroll": 1,
  "statusbarvisible": 0,
  "default_fontsize": 12.0,
  "title": "QUASAR",
  "bgcolor": [
   0.0,
   0.0,
   0.0,
   1.0
  ],
  "editing_bgcolor": [
   0.07,
   0.07,
   0.09,
   1.0
  ],
  "locked_bgcolor": [
   0.0,
   0.0,
   0.0,
   1.0
  ],
  "description": "QUASAR - electronic sci-fi music player",
  "digest": "Audio-reactive music player with three worlds made from the sound"
 }
}