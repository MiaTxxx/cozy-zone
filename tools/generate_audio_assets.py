#!/usr/bin/env python3
"""Generate warm, cozy 16-bit mono 22050 Hz WAV audio assets for Cozy Zone.

Pure Python standard library (no numpy). Produces:
  - 7 seamless BGM loops in assets/audio/bgm/: spring, summer, autumn, winter, mine, town, ski
  - 18 tactile SFX clips in assets/audio/sfx/: axe_chop, tree_fall, pickaxe_hit, rock_break,
    sword_swing, slime_hit, slime_die, water_splash, hoe_dig, seed_plant, harvest_pop,
    fish_cast, fish_bite, fish_catch, coin_clink, eat_crunch, cook_sizzle, animal_happy
"""
import math
import os
import random
import struct
import wave

SR = 22050
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BGM_DIR = os.path.join(ROOT, "assets", "audio", "bgm")
SFX_DIR = os.path.join(ROOT, "assets", "audio", "sfx")

NOTE_FREQ = {
    "C3": 130.81, "D3": 146.83, "Eb3": 155.56, "E3": 164.81, "F3": 174.61, "G3": 196.00, "A3": 220.00, "Bb3": 233.08, "B3": 246.94,
    "C4": 261.63, "D4": 293.66, "Eb4": 311.13, "E4": 329.63, "F4": 349.23, "F#4": 369.99, "G4": 392.00, "Ab4": 415.30, "A4": 440.00, "Bb4": 466.16, "B4": 493.88,
    "C5": 523.25, "D5": 587.33, "Eb5": 622.25, "E5": 659.25, "F5": 698.46, "F#5": 739.99, "G5": 783.99, "A5": 880.00, "B5": 987.77,
    "C6": 1046.50, "D6": 1174.66, "E6": 1318.51, "G6": 1567.98,
}


def clamp(x: float) -> float:
    return -0.96 if x < -0.96 else (0.96 if x > 0.96 else x)


def save_wav(path: str, samples: list[float]) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    peak = max((abs(s) for s in samples), default=1.0)
    scale = 0.86 / peak if peak > 0.86 else 1.0
    raw = bytearray()
    for s in samples:
        v = int(max(-1.0, min(1.0, s * scale)) * 32767.0)
        raw += struct.pack("<h", v)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(bytes(raw))


def lowpass(samples: list[float], alpha: float = 0.25) -> list[float]:
    out = [0.0] * len(samples)
    y = 0.0
    for i, x in enumerate(samples):
        y += alpha * (x - y)
        out[i] = y
    return out


def env_ad(t: float, dur: float, attack: float = 0.012, decay_p: float = 1.8) -> float:
    if t < 0.0 or t >= dur:
        return 0.0
    if t < attack:
        return t / max(1e-5, attack)
    u = (t - attack) / max(1e-5, dur - attack)
    return max(0.0, (1.0 - u) ** decay_p)


def add_note(buf: list[float], t0: float, dur: float, freq: float, amp: float, kind: str = "harp") -> None:
    n = len(buf)
    i0 = int(t0 * SR)
    length = int(dur * SR)
    w = 2.0 * math.pi * freq / SR
    for k in range(length):
        t = k / SR
        if kind == "harp":
            e = env_ad(t, dur, 0.010, 2.2)
            s = math.sin(w * k) + 0.35 * math.sin(2.0 * w * k) * math.exp(-t * 4.5) + 0.12 * math.sin(3.0 * w * k) * math.exp(-t * 7.0)
        elif kind == "flute":
            e = min(1.0, t / 0.07) * min(1.0, (dur - t) / 0.12)
            vib = 0.004 * math.sin(2.0 * math.pi * 5.2 * t)
            s = math.sin(w * k * (1.0 + vib)) + 0.18 * math.sin(2.0 * w * k)
        elif kind == "bell":
            e = env_ad(t, dur, 0.006, 3.0)
            s = math.sin(w * k) + 0.42 * math.sin(2.756 * w * k) * math.exp(-t * 5.5) + 0.18 * math.sin(5.404 * w * k) * math.exp(-t * 9.0)
        elif kind == "pad":
            e = min(1.0, t / 0.25) * min(1.0, (dur - t) / 0.30)
            s = 0.7 * math.sin(w * k) + 0.2 * math.sin(2.0 * w * k) + 0.08 * math.sin(1.5 * w * k)
        else:
            e = env_ad(t, dur, 0.008, 2.5)
            s = math.sin(w * k) + 0.25 * math.sin(2.0 * w * k)
        idx = (i0 + k) % n  # wrap tail cleanly for seamless loop
        buf[idx] += s * e * amp


def build_bgm(name: str, bpm: float, beats: int, chords: list[list[str]], melody: list[tuple[float, float, str]], mel_kind: str, chord_kind: str, vol: float = 0.42) -> None:
    beat_sec = 60.0 / bpm
    total_sec = beats * beat_sec
    buf = [0.0] * int(round(total_sec * SR))
    ch_beats = beats / max(1, len(chords))
    for ci, ch in enumerate(chords):
        t0 = ci * ch_beats * beat_sec
        dur = ch_beats * beat_sec
        # Soft bass + gentle arpeggiated chord bed
        add_note(buf, t0, dur * 1.04, NOTE_FREQ[ch[0]] * 0.5, 0.18 * vol, "pad")
        for bi, note in enumerate(ch):
            add_note(buf, t0 + bi * beat_sec * 0.5, min(dur, 1.3), NOTE_FREQ[note], 0.13 * vol, chord_kind)
    for b_pos, b_dur, note in melody:
        add_note(buf, b_pos * beat_sec, b_dur * beat_sec, NOTE_FREQ[note], 0.26 * vol, mel_kind)
    # Soft loop-safe cross-smoothing
    buf = lowpass(buf, 0.34 if name != "mine" else 0.18)
    save_wav(os.path.join(BGM_DIR, f"bgm_{name}.wav"), buf)
    print(f"BGM bgm_{name}.wav ({total_sec:.1f}s)")


def make_all_bgm() -> None:
    # Spring: pastoral harp & flute in C major (16s @ 96 bpm = 25.6? keep crisp 24 beats ~ 15s)
    build_bgm(
        "spring", 96, 24,
        [["C4", "E4", "G4"], ["G3", "B3", "D4"], ["A3", "C4", "E4"], ["F3", "A3", "C4"]],
        [(0, 1.5, "E5"), (1.5, 0.5, "G5"), (2, 2, "A5"), (4, 1.5, "G5"), (5.5, 0.5, "E5"), (6, 2, "D5"),
         (8, 1.5, "E5"), (9.5, 0.5, "F5"), (10, 2, "G5"), (12, 1.5, "E5"), (13.5, 0.5, "D5"), (14, 2, "C5"),
         (16, 1.5, "A4"), (17.5, 0.5, "C5"), (18, 2, "E5"), (20, 1.5, "D5"), (21.5, 0.5, "B4"), (22, 2, "C5")],
        "flute", "harp", 0.52,
    )
    # Summer: sunny warm pluck in D major
    build_bgm(
        "summer", 112, 24,
        [["D4", "F#4", "A4"], ["G3", "B3", "D4"], ["A3", "D4", "F#4"], ["A3", "C4", "E4"]],
        [(0, 1, "F#5"), (1, 1, "A5"), (2, 1.5, "G5"), (3.5, 0.5, "F#5"), (4, 2, "E5"),
         (6, 1, "D5"), (7, 1, "F#5"), (8, 1.5, "A5"), (9.5, 0.5, "G5"), (10, 2, "F#5"),
         (12, 1, "E5"), (13, 1, "D5"), (14, 1.5, "F#5"), (15.5, 0.5, "E5"), (16, 2, "D5"),
         (18, 1, "E5"), (19, 1, "F#5"), (20, 1.5, "G5"), (21.5, 0.5, "E5"), (22, 2, "D5")],
        "harp", "harp", 0.50,
    )
    # Autumn: wistful celesta waltz in A minor / F major
    build_bgm(
        "autumn", 84, 18,
        [["A3", "C4", "E4"], ["F3", "A3", "C4"], ["C4", "E4", "G4"], ["G3", "B3", "D4"], ["A3", "C4", "E4"], ["E3", "G3", "B3"]],
        [(0, 1.5, "E5"), (1.5, 1.5, "D5"), (3, 2.5, "C5"), (6, 1.5, "D5"), (7.5, 1.5, "E5"), (9, 2.5, "A4"),
         (12, 1.5, "C5"), (13.5, 1.5, "B4"), (15, 2.5, "A4")],
        "bell", "pad", 0.44,
    )
    # Winter: crystalline bells in G/Em
    build_bgm(
        "winter", 76, 16,
        [["G3", "B3", "D4"], ["E3", "G3", "B3"], ["C4", "E4", "G4"], ["D3", "F#4", "A4"]],
        [(0, 2, "B5"), (2, 1.5, "G5"), (3.5, 0.5, "A5"), (4, 2, "G5"), (6, 2, "E5"),
         (8, 2, "G5"), (10, 1.5, "F#5"), (11.5, 0.5, "D5"), (12, 4, "G5")],
        "bell", "bell", 0.36,
    )
    # Mine: deep ambient cavern drone + echoing crystal drips
    total_sec = 14.0
    buf = [0.0] * int(round(total_sec * SR))
    rng = random.Random(42)
    add_note(buf, 0.0, total_sec, NOTE_FREQ["D3"] * 0.5, 0.24, "pad")
    add_note(buf, 0.0, total_sec, NOTE_FREQ["A3"] * 0.5, 0.14, "pad")
    for dt, note in [(1.1, "A4"), (3.4, "F4"), (5.8, "D5"), (8.2, "E4"), (10.5, "A4"), (12.4, "D4")]:
        add_note(buf, dt, 1.6, NOTE_FREQ[note], 0.18, "bell")
        add_note(buf, dt + 0.35, 1.2, NOTE_FREQ[note], 0.07, "bell")
        add_note(buf, dt + 0.72, 0.9, NOTE_FREQ[note], 0.03, "bell")
    for i in range(len(buf)):
        buf[i] += rng.uniform(-0.008, 0.008)
    buf = lowpass(buf, 0.16)
    save_wav(os.path.join(BGM_DIR, "bgm_mine.wav"), buf)
    print(f"BGM bgm_mine.wav ({total_sec:.1f}s)")
    # Town: cheerful stroll in F major
    build_bgm(
        "town", 116, 24,
        [["F3", "A3", "C4"], ["C4", "E4", "G4"], ["D3", "F3", "A3"], ["Bb3", "D4", "F4"]],
        [(0, 1, "A4"), (1, 1, "C5"), (2, 1, "F5"), (3, 1, "E5"), (4, 1.5, "D5"), (5.5, 0.5, "C5"), (6, 2, "G5"),
         (8, 1, "F5"), (9, 1, "E5"), (10, 1, "D5"), (11, 1, "C5"), (12, 2, "D5"), (14, 2, "E5"),
         (16, 1, "F5"), (17, 1, "C5"), (18, 1, "D5"), (19, 1, "E5"), (20, 2, "C5"), (22, 2, "F5")],
        "harp", "harp", 0.46,
    )
    # Ski: crisp alpine bounce in G major
    build_bgm(
        "ski", 128, 24,
        [["G3", "B3", "D4"], ["D3", "F#4", "A4"], ["E3", "G3", "B3"], ["C4", "E4", "G4"]],
        [(0, 1, "G5"), (1, 0.5, "A5"), (1.5, 0.5, "B5"), (2, 1, "D6"), (3, 1, "B5"), (4, 2, "A5"),
         (6, 1, "F#5"), (7, 1, "G5"), (8, 1, "A5"), (9, 1, "B5"), (10, 2, "G5"),
         (12, 1, "E5"), (13, 1, "G5"), (14, 1, "B5"), (15, 1, "E6"), (16, 2, "D6"),
         (18, 1, "C5"), (19, 1, "E5"), (20, 2, "G5"), (22, 2, "D5")],
        "bell", "harp", 0.42,
    )


def make_sfx(name: str, dur: float, fn) -> None:
    n = int(round(dur * SR))
    buf = [clamp(fn(i / SR, dur)) for i in range(n)]
    save_wav(os.path.join(SFX_DIR, f"sfx_{name}.wav"), buf)
    print(f"SFX sfx_{name}.wav ({dur:.2f}s)")


def make_all_sfx() -> None:
    rng = random.Random(101)
    make_sfx("axe_chop", 0.14, lambda t, d: (math.sin(2 * math.pi * (170 - 95 * (t / d)) * t) * 0.65 + rng.uniform(-0.35, 0.35)) * env_ad(t, d, 0.004, 3.0))
    make_sfx("tree_fall", 0.55, lambda t, d: (math.sin(2 * math.pi * (95 - 52 * (t / d)) * t) * 0.62 + rng.uniform(-0.42, 0.42) * math.exp(-t * 4.5)) * env_ad(t, d, 0.01, 1.8))
    make_sfx("pickaxe_hit", 0.16, lambda t, d: (math.sin(2 * math.pi * 1180 * t) * 0.4 + math.sin(2 * math.pi * 1790 * t) * 0.28 + rng.uniform(-0.22, 0.22)) * env_ad(t, d, 0.003, 3.6))
    make_sfx("rock_break", 0.30, lambda t, d: (math.sin(2 * math.pi * (150 - 70 * t / d) * t) * 0.5 + rng.uniform(-0.55, 0.55) * math.exp(-t * 7.0)) * env_ad(t, d, 0.004, 2.2))
    make_sfx("sword_swing", 0.15, lambda t, d: (rng.uniform(-0.45, 0.45) * math.sin(math.pi * t / d) + 0.18 * math.sin(2 * math.pi * (520 - 320 * t / d) * t)) * env_ad(t, d, 0.01, 1.6))
    make_sfx("slime_hit", 0.14, lambda t, d: (math.sin(2 * math.pi * (280 + 180 * math.sin(38 * t)) * t) * 0.58 + rng.uniform(-0.18, 0.18)) * env_ad(t, d, 0.005, 2.5))
    make_sfx("slime_die", 0.28, lambda t, d: (math.sin(2 * math.pi * (380 - 260 * t / d) * t) * 0.52 + rng.uniform(-0.25, 0.25) * math.exp(-t * 8.0)) * env_ad(t, d, 0.005, 2.1))
    make_sfx("water_splash", 0.28, lambda t, d: (rng.uniform(-0.45, 0.45) * (0.4 + 0.6 * math.sin(26 * t)) + 0.18 * math.sin(2 * math.pi * (620 - 240 * t / d) * t)) * env_ad(t, d, 0.012, 2.2))
    make_sfx("hoe_dig", 0.18, lambda t, d: (math.sin(2 * math.pi * (145 - 65 * t / d) * t) * 0.45 + rng.uniform(-0.42, 0.42)) * env_ad(t, d, 0.008, 2.6))
    make_sfx("seed_plant", 0.12, lambda t, d: (math.sin(2 * math.pi * (420 + 260 * t / d) * t) * 0.46) * env_ad(t, d, 0.006, 2.8))
    make_sfx("harvest_pop", 0.18, lambda t, d: (math.sin(2 * math.pi * (520 + 480 * min(1.0, t / 0.09)) * t) * 0.52 + 0.2 * math.sin(2 * math.pi * 1040 * t)) * env_ad(t, d, 0.005, 2.5))
    make_sfx("fish_cast", 0.28, lambda t, d: (rng.uniform(-0.35, 0.35) * math.exp(-t * 9.0) + math.sin(2 * math.pi * (480 + 520 * (t / d)) * t) * 0.22) * env_ad(t, d, 0.01, 2.0))
    make_sfx("fish_bite", 0.24, lambda t, d: (math.sin(2 * math.pi * (880 if t < 0.10 else 1175) * t) * 0.55) * env_ad(t, d, 0.004, 2.4))
    make_sfx("fish_catch", 0.42, lambda t, d: (math.sin(2 * math.pi * (523.25 if t < 0.12 else (659.25 if t < 0.24 else 783.99)) * t) * 0.48 + 0.16 * math.sin(2 * math.pi * 1568 * t) * math.exp(-t * 6.0)) * env_ad(t, d, 0.006, 1.8))
    make_sfx("coin_clink", 0.26, lambda t, d: (math.sin(2 * math.pi * (1568 if t < 0.075 else 2093) * t) * 0.46 + 0.15 * math.sin(2 * math.pi * 3136 * t) * math.exp(-t * 11.0)) * env_ad(t, d, 0.003, 3.0))
    make_sfx("eat_crunch", 0.28, lambda t, d: (rng.uniform(-0.55, 0.55) * (1.0 if ((int(t * 22) % 2) == 0) else 0.18)) * env_ad(t, d, 0.005, 1.6))
    make_sfx("cook_sizzle", 0.42, lambda t, d: (rng.uniform(-0.32, 0.32) * (0.65 + 0.35 * math.sin(55 * t))) * env_ad(t, d, 0.02, 1.4))
    make_sfx("animal_happy", 0.26, lambda t, d: (math.sin(2 * math.pi * (620 + 280 * math.sin(math.pi * t / d)) * t) * 0.44 + 0.18 * math.sin(2 * math.pi * 1240 * t)) * env_ad(t, d, 0.015, 2.0))


if __name__ == "__main__":
    make_all_bgm()
    make_all_sfx()
    print("Audio generation complete.")
