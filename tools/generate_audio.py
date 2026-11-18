#!/usr/bin/env python3
"""Procedural pastoral BGM, ambient nature loops, and SFX synthesizer for Cozy Zone.

Generates 21 deterministic 44.1 kHz 16-bit PCM .wav assets using numpy, scipy, and wave.
"""

from __future__ import annotations

import math
import os
import wave
from pathlib import Path
import numpy as np
from scipy import signal

SR = 44100
TAIL_SEC = 1.5
ROOT_DIR = Path(__file__).resolve().parent.parent


def db_to_linear(db: float) -> float:
    return float(10.0 ** (db / 20.0))


def midi_to_hz(midi_note: float) -> float:
    return 440.0 * (2.0 ** ((midi_note - 69.0) / 12.0))


NOTE_OFFSETS = {
    "C": 0, "C#": 1, "Db": 1,
    "D": 2, "D#": 3, "Eb": 3,
    "E": 4,
    "F": 5, "F#": 6, "Gb": 6,
    "G": 7, "G#": 8, "Ab": 8,
    "A": 9, "A#": 10, "Bb": 10,
    "B": 11,
}


def note_hz(name: str) -> float:
    if len(name) >= 3 and name[1] in ("#", "b"):
        pitch = name[:2]
        octave = int(name[2:])
    else:
        pitch = name[:1]
        octave = int(name[1:])
    midi = (octave + 1) * 12 + NOTE_OFFSETS[pitch]
    return midi_to_hz(midi)


def pan_gains(pan: float) -> tuple[float, float]:
    """Equal-power stereo pan for pan in [-1.0, 1.0]."""
    angle = (np.clip(pan, -1.0, 1.0) + 1.0) * (math.pi / 4.0)
    return math.cos(angle), math.sin(angle)


def add_stereo(buf: np.ndarray, start_idx: int, mono: np.ndarray, pan: float = 0.0, gain: float = 1.0) -> None:
    if start_idx >= buf.shape[0] or mono.size == 0:
        return
    if start_idx < 0:
        mono = mono[-start_idx:]
        start_idx = 0
    end_idx = min(buf.shape[0], start_idx + mono.size)
    n = end_idx - start_idx
    if n <= 0:
        return
    gl, gr = pan_gains(pan)
    seg = mono[:n] * gain
    buf[start_idx:end_idx, 0] += seg * gl
    buf[start_idx:end_idx, 1] += seg * gr


def apply_continuous_loop_window(bed: np.ndarray, loop_samples: int, tail_samples: int) -> np.ndarray:
    """Shapes a continuous [0 .. loop+tail] signal so tail-wrap yields seamless C0 continuity and constant power."""
    out = bed.copy()
    u = np.linspace(0.0, 1.0, tail_samples, endpoint=False, dtype=np.float64)
    fade_in = np.sin(0.5 * math.pi * u)
    fade_out = np.cos(0.5 * math.pi * u)
    if out.ndim == 2:
        out[:tail_samples] *= fade_in[:, None]
        out[loop_samples:loop_samples + tail_samples] *= fade_out[:, None]
    else:
        out[:tail_samples] *= fade_in
        out[loop_samples:loop_samples + tail_samples] *= fade_out
    return out


def wrap_tail_and_normalize(buf: np.ndarray, loop_samples: int, tail_samples: int, target_db: float) -> np.ndarray:
    out = buf[:loop_samples].copy()
    out += 0.0
    out[:tail_samples] += buf[loop_samples:loop_samples + tail_samples]
    # Remove any sub-audible DC offset per channel
    out -= np.mean(out, axis=0, keepdims=True)
    peak = float(np.max(np.abs(out)))
    if peak > 1e-9:
        out = out * (db_to_linear(target_db) / peak)
    return out


def apply_warm_reverb_stereo(buf: np.ndarray, mix: float = 0.18) -> np.ndarray:
    """Lightweight multi-tap pastoral room reflection within the 1.5s tail budget."""
    taps = [
        (int(0.043 * SR), 0.34, True),
        (int(0.079 * SR), 0.26, False),
        (int(0.131 * SR), 0.20, True),
        (int(0.211 * SR), 0.14, False),
        (int(0.337 * SR), 0.09, True),
        (int(0.491 * SR), 0.05, False),
    ]
    wet = np.zeros_like(buf)
    for delay, g, swap in taps:
        if delay >= buf.shape[0]:
            continue
        src = buf[:-delay, ::-1] if swap else buf[:-delay]
        wet[delay:] += src * g
    sos = signal.butter(2, 2600.0, btype="lowpass", fs=SR, output="sos")
    wet = signal.sosfilt(sos, wet, axis=0)
    return buf * (1.0 - mix * 0.35) + wet * mix


def write_wav(path: Path, data: np.ndarray) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    clipped = np.clip(data, -0.9999, 0.9999)
    pcm = np.round(clipped * 32767.0).astype("<i2")
    channels = 1 if pcm.ndim == 1 else pcm.shape[1]
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(channels)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())


# ---------------------------------------------------------------------------
# Instrument Voice Synthesizers
# ---------------------------------------------------------------------------

def synth_acoustic_guitar(freq: float, dur: float = 1.35, brightness: float = 0.55) -> np.ndarray:
    """Warm plucked acoustic nylon/steel hybrid tone with body resonance."""
    n = int(dur * SR)
    t = np.arange(n, dtype=np.float64) / SR
    out = np.zeros(n, dtype=np.float64)
    harmonics = [
        (1.0, 1.00, 2.2),
        (2.0, 0.52 * brightness + 0.15, 3.4),
        (3.0, 0.28 * brightness, 5.0),
        (4.0, 0.14 * brightness, 7.2),
        (5.0, 0.07 * brightness, 9.5),
    ]
    for mult, amp, decay in harmonics:
        f = freq * mult
        if f >= SR * 0.45:
            continue
        # Slight inharmonicity + micro pitch settle on pluck
        f_inst = f * (1.0 + 0.0018 * np.exp(-t * 35.0))
        phase = 2.0 * math.pi * np.cumsum(f_inst) / SR
        out += amp * np.sin(phase) * np.exp(-t * decay)
    # Soft finger-pluck transient
    rng = np.random.default_rng(int(freq * 100) % 99991)
    pluck = rng.standard_normal(min(n, int(0.018 * SR)))
    sos = signal.butter(2, min(2800.0, max(500.0, freq * 4.0)), btype="lowpass", fs=SR, output="sos")
    pluck = signal.sosfilt(sos, pluck) * np.exp(-np.linspace(0.0, 6.0, pluck.size))
    out[:pluck.size] += pluck * 0.12
    attack = np.minimum(1.0, t / 0.004)
    end_fade = np.minimum(1.0, (dur - t) / 0.04)
    return out * attack * end_fade


def synth_music_box(freq: float, dur: float = 1.25) -> np.ndarray:
    """Delicate warm celesta / music-box tine with subtle bell overtone."""
    n = int(dur * SR)
    t = np.arange(n, dtype=np.float64) / SR
    out = (
        1.00 * np.sin(2.0 * math.pi * freq * t) * np.exp(-t * 2.8)
        + 0.24 * np.sin(2.0 * math.pi * freq * 2.0 * t) * np.exp(-t * 5.5)
        + 0.14 * np.sin(2.0 * math.pi * freq * 4.02 * t) * np.exp(-t * 11.0)
        + 0.06 * np.sin(2.0 * math.pi * freq * 6.15 * t) * np.exp(-t * 18.0)
    )
    attack = np.minimum(1.0, t / 0.0025)
    end_fade = np.minimum(1.0, (dur - t) / 0.04)
    return out * attack * end_fade


def synth_harp_epiano(freq: float, dur: float = 1.35) -> np.ndarray:
    """Warm pastoral harp / Rhodes hybrid voice."""
    n = int(dur * SR)
    t = np.arange(n, dtype=np.float64) / SR
    mod = 0.45 * np.exp(-t * 6.5) * np.sin(2.0 * math.pi * freq * 2.0 * t)
    out = (
        0.95 * np.sin(2.0 * math.pi * freq * t + mod) * np.exp(-t * 2.4)
        + 0.22 * np.sin(2.0 * math.pi * freq * 3.0 * t) * np.exp(-t * 5.2)
    )
    attack = np.minimum(1.0, t / 0.005)
    end_fade = np.minimum(1.0, (dur - t) / 0.04)
    return out * attack * end_fade


def synth_wood_flute(freq: float, dur: float, rng: np.random.Generator) -> np.ndarray:
    """Gentle breathy wooden recorder / ocarina lead voice."""
    n = int(dur * SR)
    t = np.arange(n, dtype=np.float64) / SR
    vib_env = np.clip((t - 0.12) / 0.18, 0.0, 1.0)
    vibrato = 0.0045 * vib_env * np.sin(2.0 * math.pi * 5.1 * t)
    f_inst = freq * (1.0 + vibrato)
    phase = 2.0 * math.pi * np.cumsum(f_inst) / SR

    tone = (
        1.00 * np.sin(phase)
        + 0.22 * np.sin(2.0 * phase + 0.3)
        + 0.09 * np.sin(3.0 * phase)
    )
    breath = rng.standard_normal(n)
    sos = signal.butter(2, [max(350.0, freq * 1.4), min(4200.0, freq * 3.2)], btype="bandpass", fs=SR, output="sos")
    breath = signal.sosfilt(sos, breath) * 0.06

    att = np.minimum(1.0, t / 0.055)
    rel = np.minimum(1.0, (dur - t) / min(0.11, dur * 0.35))
    sustain = 0.88 + 0.12 * np.exp(-t * 2.0)
    return (tone + breath) * att * rel * sustain


def synth_plucked_bass(freq: float, dur: float = 1.2) -> np.ndarray:
    """Warm acoustic upright/fingered bass."""
    n = int(dur * SR)
    t = np.arange(n, dtype=np.float64) / SR
    out = (
        1.00 * np.sin(2.0 * math.pi * freq * t) * np.exp(-t * 2.1)
        + 0.42 * np.sin(2.0 * math.pi * freq * 2.0 * t) * np.exp(-t * 3.6)
        + 0.15 * np.sin(2.0 * math.pi * freq * 3.0 * t) * np.exp(-t * 6.0)
    )
    att = np.minimum(1.0, t / 0.008)
    rel = np.minimum(1.0, (dur - t) / 0.05)
    return out * att * rel


def synth_warm_pad_chord(freqs: list[float], dur: float) -> np.ndarray:
    """Soft stereo warm string/organ pad for a single bar with gentle swell."""
    n = int(dur * SR)
    t = np.arange(n, dtype=np.float64) / SR
    left = np.zeros(n, dtype=np.float64)
    right = np.zeros(n, dtype=np.float64)
    for idx, f in enumerate(freqs):
        detune = 1.0022 if idx % 2 == 0 else 0.9978
        w1 = np.sin(2.0 * math.pi * f * t) + 0.25 * np.sin(2.0 * math.pi * f * 2.0 * t)
        w2 = np.sin(2.0 * math.pi * f * detune * t + 0.7) + 0.25 * np.sin(2.0 * math.pi * f * 2.0 * detune * t + 0.4)
        left += w1
        right += w2
    sos = signal.butter(2, 1100.0, btype="lowpass", fs=SR, output="sos")
    stereo = np.column_stack([left, right]) / max(1, len(freqs))
    stereo = signal.sosfilt(sos, stereo, axis=0)
    att = np.sin(0.5 * math.pi * np.clip(t / 0.45, 0.0, 1.0))
    rel = np.sin(0.5 * math.pi * np.clip((dur - t) / 0.55, 0.0, 1.0))
    env = (att * rel)[:, None]
    return stereo * env


# ---------------------------------------------------------------------------
# 1. BGM Tracks (Stereo, -7 dBFS, 1.5s loop tail wrap)
# ---------------------------------------------------------------------------

def build_bgm_title() -> np.ndarray:
    """24.0s, 80 BPM (8 bars of 4/4 = 24.0s), C major: music box + acoustic guitar + soft pad."""
    dur = 24.0
    beat = 60.0 / 80.0  # 0.75s
    loop_n = int(round(dur * SR))
    tail_n = int(round(TAIL_SEC * SR))
    buf = np.zeros((loop_n + tail_n, 2), dtype=np.float64)

    chords = [
        (["C3", "G3", "B3", "E4", "G4"], ["C4", "E4", "G4", "B4"]),   # Cmaj7
        (["B2", "G3", "D4", "G4", "B4"], ["B3", "D4", "G4", "A4"]),   # G/B
        (["A2", "E3", "A3", "C4", "E4"], ["A3", "C4", "E4", "G4"]),   # Am7
        (["G2", "E3", "B3", "E4", "G4"], ["G3", "B3", "E4", "G4"]),   # Em/G
        (["F2", "C3", "A3", "C4", "F4"], ["F3", "A3", "C4", "E4"]),   # Fmaj7
        (["E2", "C3", "G3", "C4", "E4"], ["E3", "G3", "C4", "E4"]),   # C/E
        (["D3", "A3", "C4", "F4", "A4"], ["D4", "F4", "A4", "C5"]),   # Dm7
        (["G2", "D3", "G3", "C4", "D4"], ["G3", "B3", "D4", "F4"]),   # G7sus4 -> G7
    ]

    arp_pattern = [0, 1, 2, 3, 4, 3, 2, 1]
    for bar, (gtr_notes, pad_notes) in enumerate(chords):
        bar_t = bar * 4.0 * beat
        # Soft warm pad per bar (lasts 4 beats + 0.5s overlap into tail)
        pad = synth_warm_pad_chord([note_hz(n) for n in pad_notes], 4.0 * beat + 0.5)
        s_idx = int(round(bar_t * SR))
        e_idx = min(buf.shape[0], s_idx + pad.shape[0])
        buf[s_idx:e_idx] += pad[:e_idx - s_idx] * 0.16

        # Acoustic guitar eighth-note arpeggio
        for step, note_i in enumerate(arp_pattern):
            t_on = bar_t + step * 0.5 * beat
            vel = 0.34 if step in (0, 4) else 0.24
            dur_n = 1.45 if step == 0 else 1.10
            pan = -0.22 if step % 2 == 0 else 0.18
            voice = synth_acoustic_guitar(note_hz(gtr_notes[note_i]), dur=dur_n, brightness=0.52)
            add_stereo(buf, int(round(t_on * SR)), voice, pan=pan, gain=vel)

    # Music-box main melody (beat offset from 0..32, note, gain)
    melody = [
        (0.0, "E5", 0.36), (1.5, "G5", 0.30), (2.0, "D5", 0.32), (3.0, "C5", 0.28),
        (4.0, "D5", 0.34), (5.5, "G5", 0.28), (6.0, "B4", 0.31),
        (8.0, "C5", 0.35), (9.0, "E5", 0.30), (10.0, "A5", 0.34), (11.0, "G5", 0.29),
        (12.0, "E5", 0.34), (14.0, "B4", 0.27), (15.0, "C5", 0.28),
        (16.0, "A4", 0.34), (17.0, "C5", 0.30), (18.0, "F5", 0.35), (19.5, "E5", 0.29),
        (20.0, "D5", 0.33), (21.0, "C5", 0.30), (22.0, "G4", 0.28),
        (24.0, "A4", 0.33), (25.0, "C5", 0.30), (26.0, "D5", 0.34), (27.0, "E5", 0.31),
        (28.0, "D5", 0.35), (30.0, "B4", 0.28), (31.0, "D5", 0.26),
    ]
    for b_pos, n_name, gain in melody:
        t_on = b_pos * beat
        voice = synth_music_box(note_hz(n_name), dur=1.35)
        add_stereo(buf, int(round(t_on * SR)), voice, pan=0.08, gain=gain)

    buf = apply_warm_reverb_stereo(buf, mix=0.22)
    return wrap_tail_and_normalize(buf, loop_n, tail_n, target_db=-7.0)


def build_bgm_meadow() -> np.ndarray:
    """25.6s, 75 BPM (8 bars of 4/4 = 25.6s), G major pentatonic: fingerstyle guitar + wood flute + bass."""
    dur = 25.6
    beat = 60.0 / 75.0  # 0.8s
    loop_n = int(round(dur * SR))
    tail_n = int(round(TAIL_SEC * SR))
    buf = np.zeros((loop_n + tail_n, 2), dtype=np.float64)
    rng = np.random.default_rng(20260401)

    chords = [
        ("G2", ["G3", "B3", "D4", "G4", "A4"]),   # G(add9)
        ("F#2", ["A3", "D4", "F#4", "A4", "D5"]), # D/F#
        ("E2", ["G3", "B3", "D4", "E4", "G4"]),   # Em7
        ("C2", ["G3", "C4", "D4", "E4", "G4"]),   # Cadd9
        ("G2", ["G3", "B3", "D4", "G4", "B4"]),   # G
        ("B2", ["F#3", "A3", "D4", "F#4", "A4"]), # Bm7
        ("C2", ["G3", "C4", "E4", "G4", "A4"]),   # C6/9
        ("D2", ["A3", "D4", "G4", "A4", "F#4"]),  # Dsus4 -> D
    ]

    finger_pattern = [0, 2, 1, 3, 4, 2, 1, 3]
    for bar, (bass_note, gtr_notes) in enumerate(chords):
        bar_t = bar * 4.0 * beat
        # Plucked bass on beats 1 and 3
        b1 = synth_plucked_bass(note_hz(bass_note), dur=1.4)
        add_stereo(buf, int(round(bar_t * SR)), b1, pan=-0.05, gain=0.34)
        fifth_hz = note_hz(gtr_notes[0]) * 0.5
        b2 = synth_plucked_bass(fifth_hz, dur=1.2)
        add_stereo(buf, int(round((bar_t + 2.0 * beat) * SR)), b2, pan=-0.05, gain=0.26)

        # Pastoral fingerstyle guitar
        for step, ni in enumerate(finger_pattern):
            t_on = bar_t + step * 0.5 * beat
            vel = 0.34 if step in (0, 4) else 0.25
            pan = -0.28 if step % 2 == 0 else 0.24
            voice = synth_acoustic_guitar(note_hz(gtr_notes[ni]), dur=1.25, brightness=0.62)
            add_stereo(buf, int(round(t_on * SR)), voice, pan=pan, gain=vel)

    # Wooden flute pentatonic melody (beat_start, duration_beats, note_name, gain)
    flute_notes = [
        (0.5, 1.4, "D5", 0.30), (2.0, 1.0, "E5", 0.28), (3.0, 1.0, "G5", 0.31),
        (4.0, 1.8, "A5", 0.32), (6.0, 1.6, "F#5", 0.28),
        (8.5, 1.4, "G5", 0.30), (10.0, 1.0, "E5", 0.28), (11.0, 1.0, "D5", 0.28),
        (12.0, 2.2, "E5", 0.30), (14.5, 1.2, "D5", 0.25),
        (16.5, 1.4, "B4", 0.29), (18.0, 1.0, "D5", 0.29), (19.0, 1.0, "E5", 0.30),
        (20.0, 1.8, "D5", 0.30), (22.0, 1.6, "B4", 0.27),
        (24.5, 1.4, "C5", 0.29), (26.0, 1.0, "E5", 0.30), (27.0, 1.0, "G5", 0.31),
        (28.0, 2.4, "A5", 0.31), (30.5, 1.2, "F#5", 0.26),
    ]
    for b_on, b_dur, n_name, gain in flute_notes:
        t_on = b_on * beat
        n_dur = min(b_dur * beat, (32.0 * beat + 1.35) - t_on)
        voice = synth_wood_flute(note_hz(n_name), dur=n_dur, rng=rng)
        add_stereo(buf, int(round(t_on * SR)), voice, pan=0.10, gain=gain)

    buf = apply_warm_reverb_stereo(buf, mix=0.20)
    return wrap_tail_and_normalize(buf, loop_n, tail_n, target_db=-7.0)


def build_bgm_cottage() -> np.ndarray:
    """24.0s, 80 BPM (8 bars of 4/4 = 24.0s), F major: harp/e-piano + string pad + music-box counter-melody."""
    dur = 24.0
    beat = 60.0 / 80.0  # 0.75s
    loop_n = int(round(dur * SR))
    tail_n = int(round(TAIL_SEC * SR))
    buf = np.zeros((loop_n + tail_n, 2), dtype=np.float64)

    chords = [
        (["F2", "C3", "A3", "C4", "E4", "A4"], ["F3", "A3", "C4", "E4"]),   # Fmaj7
        (["E2", "C3", "G3", "C4", "E4", "G4"], ["E3", "G3", "C4", "E4"]),   # C/E
        (["D2", "A2", "F3", "A3", "C4", "F4"], ["D3", "F3", "A3", "C4"]),   # Dm7
        (["A2", "E3", "G3", "C4", "E4", "G4"], ["A3", "C4", "E4", "G4"]),   # Am7
        (["Bb2", "F3", "A3", "D4", "F4", "A4"], ["Bb3", "D4", "F4", "A4"]), # Bbmaj7
        (["A2", "F3", "C4", "F4", "A4", "C5"], ["A3", "C4", "F4", "A4"]),   # F/A
        (["G2", "D3", "F3", "Bb3", "D4", "F4"], ["G3", "Bb3", "D4", "F4"]), # Gm7
        (["C2", "G2", "Bb3", "C4", "E4", "G4"], ["C3", "G3", "Bb3", "E4"]), # C9sus4/C7
    ]

    harp_pattern = [0, 1, 2, 3, 4, 5, 4, 2]
    for bar, (harp_notes, pad_notes) in enumerate(chords):
        bar_t = bar * 4.0 * beat
        pad = synth_warm_pad_chord([note_hz(n) for n in pad_notes], 4.0 * beat + 0.55)
        s_idx = int(round(bar_t * SR))
        e_idx = min(buf.shape[0], s_idx + pad.shape[0])
        buf[s_idx:e_idx] += pad[:e_idx - s_idx] * 0.19

        for step, ni in enumerate(harp_pattern):
            t_on = bar_t + step * 0.5 * beat
            vel = 0.33 if step in (0, 4) else 0.23
            pan = -0.3 + 0.12 * ni
            voice = synth_harp_epiano(note_hz(harp_notes[ni]), dur=1.35)
            add_stereo(buf, int(round(t_on * SR)), voice, pan=pan, gain=vel)

    # Music-box counter-melody
    counter = [
        (1.0, "C5", 0.30), (2.5, "A4", 0.27), (3.5, "G4", 0.26),
        (5.0, "G5", 0.29), (6.5, "E5", 0.27), (7.5, "C5", 0.26),
        (9.0, "F5", 0.31), (10.5, "D5", 0.28), (11.5, "A4", 0.26),
        (13.0, "E5", 0.29), (14.5, "C5", 0.27),
        (17.0, "D5", 0.31), (18.5, "F5", 0.30), (19.5, "E5", 0.28),
        (21.0, "C5", 0.30), (22.5, "A4", 0.27),
        (25.0, "Bb4", 0.29), (26.5, "D5", 0.30), (27.5, "C5", 0.28),
        (29.0, "G4", 0.28), (30.5, "C5", 0.27), (31.25, "E5", 0.25),
    ]
    for b_pos, n_name, gain in counter:
        t_on = b_pos * beat
        voice = synth_music_box(note_hz(n_name), dur=1.3)
        add_stereo(buf, int(round(t_on * SR)), voice, pan=0.14, gain=gain)

    buf = apply_warm_reverb_stereo(buf, mix=0.24)
    return wrap_tail_and_normalize(buf, loop_n, tail_n, target_db=-7.0)


# ---------------------------------------------------------------------------
# 2. Ambient Loops (Stereo, -16 dBFS, 1.5s loop tail wrap)
# ---------------------------------------------------------------------------

def synth_bird_chirp(f0: float, f1: float, dur: float, mod_hz: float = 0.0) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n, dtype=np.float64) / SR
    u = t / max(dur, 1e-6)
    freq = f0 + (f1 - f0) * (u ** 0.75)
    if mod_hz > 0.0:
        freq += 140.0 * np.sin(2.0 * math.pi * mod_hz * t)
    phase = 2.0 * math.pi * np.cumsum(freq) / SR
    env = np.sin(math.pi * u) ** 1.4
    return (np.sin(phase) + 0.18 * np.sin(2.0 * phase)) * env


def build_amb_birds_breeze() -> np.ndarray:
    """12.0s stereo loop: lowpass gentle breeze + natural bird chirps."""
    dur = 12.0
    loop_n = int(round(dur * SR))
    tail_n = int(round(TAIL_SEC * SR))
    total_n = loop_n + tail_n
    rng = np.random.default_rng(20260402)

    t = np.arange(total_n, dtype=np.float64) / SR
    raw_l = rng.standard_normal(total_n)
    raw_r = rng.standard_normal(total_n)

    sos_low = signal.butter(3, 520.0, btype="lowpass", fs=SR, output="sos")
    sos_leaves = signal.butter(2, [650.0, 1950.0], btype="bandpass", fs=SR, output="sos")

    # Slow periodic gust modulation matching 12s period so breeze texture feels organic
    swell_l = 0.68 + 0.32 * np.sin(2.0 * math.pi * t / 6.0 + 0.2)
    swell_r = 0.68 + 0.32 * np.sin(2.0 * math.pi * t / 6.0 + 1.5)
    rustle_l = 0.45 + 0.55 * (0.5 + 0.5 * np.sin(2.0 * math.pi * t / 4.0 + 0.9))
    rustle_r = 0.45 + 0.55 * (0.5 + 0.5 * np.sin(2.0 * math.pi * t / 4.0 + 2.3))

    bed_l = signal.sosfilt(sos_low, raw_l) * 0.48 * swell_l + signal.sosfilt(sos_leaves, raw_l) * 0.14 * rustle_l
    bed_r = signal.sosfilt(sos_low, raw_r) * 0.48 * swell_r + signal.sosfilt(sos_leaves, raw_r) * 0.14 * rustle_r
    buf = apply_continuous_loop_window(np.column_stack([bed_l, bed_r]), loop_n, tail_n)

    # Birdsong phrases scheduled inside [0, 11.4s]
    bird_events = [
        # Phrase 1 (left-ish warbler)
        (1.15, 2650.0, 3450.0, 0.085, 0.0, -0.45, 0.55),
        (1.29, 3200.0, 2780.0, 0.095, 0.0, -0.45, 0.50),
        (1.44, 2900.0, 3850.0, 0.125, 28.0, -0.45, 0.58),
        # Phrase 2 (distant right finch)
        (4.10, 3500.0, 4200.0, 0.070, 0.0, 0.52, 0.38),
        (4.21, 3550.0, 4300.0, 0.075, 0.0, 0.52, 0.42),
        (4.34, 4100.0, 3250.0, 0.140, 0.0, 0.52, 0.40),
        # Phrase 3 (center-left robin call)
        (7.25, 2250.0, 2950.0, 0.110, 18.0, -0.20, 0.48),
        (7.42, 2850.0, 2400.0, 0.130, 0.0, -0.20, 0.45),
        # Phrase 4 (gentle right-center double chirp near end, wraps cleanly)
        (10.35, 3050.0, 3720.0, 0.090, 0.0, 0.32, 0.46),
        (10.50, 3150.0, 3980.0, 0.115, 24.0, 0.32, 0.50),
    ]
    for t_on, f0, f1, c_dur, mod, pan, gain in bird_events:
        chirp = synth_bird_chirp(f0, f1, c_dur, mod_hz=mod)
        add_stereo(buf, int(round(t_on * SR)), chirp, pan=pan, gain=gain)

    buf = apply_warm_reverb_stereo(buf, mix=0.16)
    return wrap_tail_and_normalize(buf, loop_n, tail_n, target_db=-16.0)


def build_amb_stream_water() -> np.ndarray:
    """10.0s stereo loop: multi-band bandpass-modulated babbling stream water."""
    dur = 10.0
    loop_n = int(round(dur * SR))
    tail_n = int(round(TAIL_SEC * SR))
    total_n = loop_n + tail_n
    rng = np.random.default_rng(20260403)

    bands = [
        (220.0, 520.0, 0.45, 3.2),
        (520.0, 1100.0, 0.55, 5.5),
        (1100.0, 2200.0, 0.42, 8.5),
        (2200.0, 4100.0, 0.22, 12.0),
    ]
    bed = np.zeros((total_n, 2), dtype=np.float64)
    for lo, hi, weight, mod_cutoff in bands:
        sos_bp = signal.butter(2, [lo, hi], btype="bandpass", fs=SR, output="sos")
        sos_mod = signal.butter(2, mod_cutoff, btype="lowpass", fs=SR, output="sos")
        for ch in range(2):
            noise = signal.sosfilt(sos_bp, rng.standard_normal(total_n))
            mod = signal.sosfilt(sos_mod, rng.standard_normal(total_n))
            mod = mod / (np.std(mod) + 1e-9)
            env = np.clip(0.55 + 0.35 * mod, 0.12, 1.45)
            bed[:, ch] += noise * env * weight

    buf = apply_continuous_loop_window(bed, loop_n, tail_n)

    # Subtle water bubble/ripple droplets across the stereo stream
    for _ in range(38):
        t_on = float(rng.uniform(0.05, dur - 0.12))
        f0 = float(rng.uniform(680.0, 1650.0))
        f1 = f0 * float(rng.uniform(1.28, 1.62))
        d_dur = float(rng.uniform(0.032, 0.065))
        pan = float(rng.uniform(-0.65, 0.65))
        gain = float(rng.uniform(0.06, 0.15))
        n = int(d_dur * SR)
        tt = np.arange(n, dtype=np.float64) / SR
        freq = f0 + (f1 - f0) * (tt / d_dur)
        phase = 2.0 * math.pi * np.cumsum(freq) / SR
        drop = np.sin(phase) * np.sin(math.pi * tt / d_dur) * np.exp(-tt * 22.0)
        add_stereo(buf, int(round(t_on * SR)), drop, pan=pan, gain=gain)

    return wrap_tail_and_normalize(buf, loop_n, tail_n, target_db=-16.0)


# ---------------------------------------------------------------------------
# 3. One-shot SFX (Mono, 3ms linear fade-in, exponential decay to zero, -5 dBFS)
# ---------------------------------------------------------------------------

def finalize_sfx_mono(raw: np.ndarray, target_db: float = -5.0) -> np.ndarray:
    """Applies 3ms linear fade-in, smooth end-zeroing decay, DC removal, and -5 dBFS peak normalization."""
    out = raw.astype(np.float64).copy()
    n = out.size
    fade_in_n = max(1, int(round(0.003 * SR)))
    if fade_in_n < n:
        out[:fade_in_n] *= np.linspace(0.0, 1.0, fade_in_n, endpoint=True)
    # Exponential + cosine tail taper over final 18% of buffer so final sample is strictly 0.0
    tail_n = max(16, int(round(0.18 * n)))
    u = np.linspace(0.0, 1.0, tail_n, endpoint=True)
    tail_env = np.exp(-3.5 * u) * np.cos(0.5 * math.pi * u)
    out[-tail_n:] *= tail_env
    out[-1] = 0.0
    peak = float(np.max(np.abs(out)))
    if peak > 1e-9:
        out *= db_to_linear(target_db) / peak
    out[-1] = 0.0
    return out


def build_sfx_step_grass() -> np.ndarray:
    """0.11s soft bandpass grass leaf rustle footstep."""
    n = int(round(0.11 * SR))
    t = np.arange(n, dtype=np.float64) / SR
    rng = np.random.default_rng(3001)
    rustle = signal.sosfilt(
        signal.butter(2, [1100.0, 4800.0], btype="bandpass", fs=SR, output="sos"),
        rng.standard_normal(n),
    )
    soft_thud = np.sin(2.0 * math.pi * (135.0 * np.exp(-t * 20.0)) * t) * np.exp(-t * 38.0)
    env = np.exp(-t * 26.0) * (0.65 + 0.35 * np.sin(2.0 * math.pi * 22.0 * t))
    return finalize_sfx_mono(rustle * env * 0.85 + soft_thud * 0.35)


def build_sfx_step_dirt() -> np.ndarray:
    """0.10s low-mid dirt & fine gravel light step."""
    n = int(round(0.10 * SR))
    t = np.arange(n, dtype=np.float64) / SR
    rng = np.random.default_rng(3002)
    grit = signal.sosfilt(
        signal.butter(2, [380.0, 2300.0], btype="bandpass", fs=SR, output="sos"),
        rng.standard_normal(n),
    )
    thump_phase = 2.0 * math.pi * np.cumsum(165.0 * np.exp(-t * 28.0) + 55.0) / SR
    thump = np.sin(thump_phase) * np.exp(-t * 42.0)
    return finalize_sfx_mono(thump * 0.72 + grit * np.exp(-t * 34.0) * 0.58)


def build_sfx_step_wood_stone() -> np.ndarray:
    """0.09s crisp wood plank / stone tile tap."""
    n = int(round(0.09 * SR))
    t = np.arange(n, dtype=np.float64) / SR
    rng = np.random.default_rng(3003)
    wood_modes = (
        0.75 * np.sin(2.0 * math.pi * 290.0 * t) * np.exp(-t * 55.0)
        + 0.48 * np.sin(2.0 * math.pi * 610.0 * t) * np.exp(-t * 72.0)
        + 0.25 * np.sin(2.0 * math.pi * 1180.0 * t) * np.exp(-t * 95.0)
    )
    click = signal.sosfilt(
        signal.butter(2, [900.0, 3600.0], btype="bandpass", fs=SR, output="sos"),
        rng.standard_normal(n),
    ) * np.exp(-t * 85.0)
    return finalize_sfx_mono(wood_modes + click * 0.32)


def build_sfx_ui_click() -> np.ndarray:
    """0.08s warm marimba button click."""
    n = int(round(0.08 * SR))
    t = np.arange(n, dtype=np.float64) / SR
    f = note_hz("E5")
    sig = (
        1.0 * np.sin(2.0 * math.pi * f * t) * np.exp(-t * 42.0)
        + 0.35 * np.sin(2.0 * math.pi * f * 4.0 * t) * np.exp(-t * 95.0)
    )
    return finalize_sfx_mono(sig)


def build_sfx_ui_cancel() -> np.ndarray:
    """0.10s descending soft wood close cue."""
    n = int(round(0.10 * SR))
    t = np.arange(n, dtype=np.float64) / SR
    split = int(0.045 * SR)
    sig = np.zeros(n, dtype=np.float64)
    f1, f2 = note_hz("D5"), note_hz("A4")
    sig += np.sin(2.0 * math.pi * f1 * t) * np.exp(-t * 44.0)
    t2 = np.arange(n - split, dtype=np.float64) / SR
    sig[split:] += 0.9 * np.sin(2.0 * math.pi * f2 * t2) * np.exp(-t2 * 40.0)
    return finalize_sfx_mono(sig)


def build_sfx_dialogue_open() -> np.ndarray:
    """0.18s light two-note wind-chime dialogue open cue."""
    n = int(round(0.18 * SR))
    sig = np.zeros(n, dtype=np.float64)
    for delay_s, note_name, amp in [(0.0, "G5", 0.85), (0.055, "D6", 1.0)]:
        idx = int(round(delay_s * SR))
        m = n - idx
        t = np.arange(m, dtype=np.float64) / SR
        f = note_hz(note_name)
        tone = (
            np.sin(2.0 * math.pi * f * t) * np.exp(-t * 18.0)
            + 0.25 * np.sin(2.0 * math.pi * f * 2.76 * t) * np.exp(-t * 36.0)
        )
        sig[idx:] += amp * tone
    return finalize_sfx_mono(sig)


def build_sfx_dialogue_blip() -> np.ndarray:
    """0.045s short soft wooden flute syllable grain for typewriter pitch-shifting."""
    n = int(round(0.045 * SR))
    t = np.arange(n, dtype=np.float64) / SR
    f = note_hz("G4") * (1.0 + 0.02 * np.exp(-t * 90.0))
    phase = 2.0 * math.pi * np.cumsum(f) / SR
    sig = (
        1.0 * np.sin(phase)
        + 0.24 * np.sin(2.0 * phase)
        + 0.06 * np.sin(3.0 * phase)
    ) * np.exp(-t * 48.0)
    return finalize_sfx_mono(sig)


def build_sfx_choice_select() -> np.ndarray:
    """0.24s ascending major third confirmation tone."""
    n = int(round(0.24 * SR))
    sig = np.zeros(n, dtype=np.float64)
    for delay_s, note_name, amp in [(0.0, "C5", 0.9), (0.075, "E5", 1.0)]:
        idx = int(round(delay_s * SR))
        m = n - idx
        t = np.arange(m, dtype=np.float64) / SR
        f = note_hz(note_name)
        tone = (
            np.sin(2.0 * math.pi * f * t) * np.exp(-t * 14.0)
            + 0.30 * np.sin(2.0 * math.pi * f * 2.0 * t) * np.exp(-t * 24.0)
            + 0.12 * np.sin(2.0 * math.pi * f * 4.0 * t) * np.exp(-t * 40.0)
        )
        sig[idx:] += amp * tone
    return finalize_sfx_mono(sig)


def build_sfx_pickup_flower() -> np.ndarray:
    """0.42s bright 3-note harp ascending arpeggio."""
    n = int(round(0.42 * SR))
    sig = np.zeros(n, dtype=np.float64)
    notes = [(0.0, "G5", 0.85), (0.085, "B5", 0.92), (0.17, "D6", 1.0)]
    for delay_s, note_name, amp in notes:
        idx = int(round(delay_s * SR))
        m = n - idx
        voice = synth_harp_epiano(note_hz(note_name), dur=m / SR)
        sig[idx:] += amp * voice[:m]
    return finalize_sfx_mono(sig)


def build_sfx_affection_up() -> np.ndarray:
    """0.65s warm 4-note music-box major 7th chord."""
    n = int(round(0.65 * SR))
    sig = np.zeros(n, dtype=np.float64)
    notes = [
        (0.00, "F5", 0.82),
        (0.09, "A5", 0.88),
        (0.18, "C6", 0.94),
        (0.27, "E6", 1.00),
    ]
    for delay_s, note_name, amp in notes:
        idx = int(round(delay_s * SR))
        m = n - idx
        voice = synth_music_box(note_hz(note_name), dur=m / SR)
        sig[idx:] += amp * voice[:m]
    return finalize_sfx_mono(sig)


def build_sfx_portal_transition() -> np.ndarray:
    """0.38s breeze brushing across wind chimes transition sound."""
    n = int(round(0.38 * SR))
    t = np.arange(n, dtype=np.float64) / SR
    rng = np.random.default_rng(3011)
    whoosh = signal.sosfilt(
        signal.butter(2, [550.0, 2400.0], btype="bandpass", fs=SR, output="sos"),
        rng.standard_normal(n),
    ) * np.sin(math.pi * np.clip(t / 0.34, 0.0, 1.0)) * 0.25

    chimes = np.zeros(n, dtype=np.float64)
    for delay_s, note_name, amp in [
        (0.02, "E5", 0.65),
        (0.07, "A5", 0.75),
        (0.12, "B5", 0.82),
        (0.17, "E6", 0.90),
    ]:
        idx = int(round(delay_s * SR))
        m = n - idx
        tt = np.arange(m, dtype=np.float64) / SR
        f = note_hz(note_name)
        chimes[idx:] += amp * (
            np.sin(2.0 * math.pi * f * tt) * np.exp(-tt * 11.0)
            + 0.20 * np.sin(2.0 * math.pi * f * 2.0 * tt) * np.exp(-tt * 22.0)
        )
    return finalize_sfx_mono(whoosh + chimes)


def build_amb_winter_wind() -> np.ndarray:
    """10.0s stereo loop: soft cozy snowy winter breeze without bird chirps."""
    dur = 10.0
    loop_n = int(round(dur * SR))
    tail_n = int(round(TAIL_SEC * SR))
    total_n = loop_n + tail_n
    rng = np.random.default_rng(20260404)
    t = np.arange(total_n, dtype=np.float64) / SR

    sos_deep = signal.butter(3, 380.0, btype="lowpass", fs=SR, output="sos")
    sos_whistle = signal.butter(2, [420.0, 920.0], btype="bandpass", fs=SR, output="sos")

    gust_l = 0.55 + 0.45 * (0.5 + 0.5 * np.sin(2.0 * math.pi * t / 5.0 + 0.3))
    gust_r = 0.55 + 0.45 * (0.5 + 0.5 * np.sin(2.0 * math.pi * t / 5.0 + 1.9))
    swirl_l = 0.35 + 0.65 * (0.5 + 0.5 * np.sin(2.0 * math.pi * t / 10.0 + 1.1))
    swirl_r = 0.35 + 0.65 * (0.5 + 0.5 * np.sin(2.0 * math.pi * t / 10.0 + 3.4))

    nl, nr = rng.standard_normal(total_n), rng.standard_normal(total_n)
    bed_l = signal.sosfilt(sos_deep, nl) * 0.56 * gust_l + signal.sosfilt(sos_whistle, nl) * 0.16 * swirl_l
    bed_r = signal.sosfilt(sos_deep, nr) * 0.56 * gust_r + signal.sosfilt(sos_whistle, nr) * 0.16 * swirl_r
    buf = apply_continuous_loop_window(np.column_stack([bed_l, bed_r]), loop_n, tail_n)
    buf = apply_warm_reverb_stereo(buf, mix=0.18)
    return wrap_tail_and_normalize(buf, loop_n, tail_n, target_db=-16.0)


def build_sfx_step_snow() -> np.ndarray:
    """0.115s powdery winter snow-crunch footstep."""
    n = int(round(0.115 * SR))
    t = np.arange(n, dtype=np.float64) / SR
    rng = np.random.default_rng(3015)
    crunch_hi = signal.sosfilt(
        signal.butter(2, [1600.0, 5600.0], btype="bandpass", fs=SR, output="sos"),
        rng.standard_normal(n),
    )
    pack_mid = signal.sosfilt(
        signal.butter(2, [340.0, 1250.0], btype="bandpass", fs=SR, output="sos"),
        rng.standard_normal(n),
    )
    grain_env = (0.72 + 0.28 * np.sin(2.0 * math.pi * 46.0 * t)) * np.exp(-t * 23.0)
    soft_heel = np.sin(2.0 * math.pi * (115.0 * np.exp(-t * 18.0)) * t) * np.exp(-t * 36.0)
    return finalize_sfx_mono(crunch_hi * grain_env * 0.68 + pack_mid * grain_env * 0.52 + soft_heel * 0.28)


def build_amb_rain_gentle() -> np.ndarray:
    """10.0s stereo loop: 650..4200 Hz warm gentle rain curtain + sparse eaves water droplets."""
    dur = 10.0
    loop_n = int(round(dur * SR))
    tail_n = int(round(TAIL_SEC * SR))
    total_n = loop_n + tail_n
    rng = np.random.default_rng(20260405)
    t = np.arange(total_n, dtype=np.float64) / SR

    bands = [
        (650.0, 1450.0, 0.56, 2.2),
        (1450.0, 2700.0, 0.42, 4.0),
        (2700.0, 4200.0, 0.24, 6.5),
    ]
    bed = np.zeros((total_n, 2), dtype=np.float64)
    for lo, hi, weight, mod_cutoff in bands:
        sos_bp = signal.butter(2, [lo, hi], btype="bandpass", fs=SR, output="sos")
        sos_mod = signal.butter(2, mod_cutoff, btype="lowpass", fs=SR, output="sos")
        for ch in range(2):
            raw = rng.standard_normal(total_n)
            # Gentle 1/f-like warmth tilt via mild lowpass blend before bandpass
            noise = signal.sosfilt(sos_bp, raw)
            mod = signal.sosfilt(sos_mod, rng.standard_normal(total_n))
            mod = mod / (np.std(mod) + 1e-9)
            sway = 0.88 + 0.12 * np.sin(2.0 * math.pi * t / 10.0 + ch * 1.4)
            env = np.clip(0.72 + 0.20 * mod, 0.30, 1.25) * sway
            bed[:, ch] += noise * env * weight

    buf = apply_continuous_loop_window(bed, loop_n, tail_n)

    # Sparse eaves water droplets
    for _ in range(26):
        t_on = float(rng.uniform(0.08, dur - 0.14))
        f0 = float(rng.uniform(760.0, 1520.0))
        f1 = f0 * float(rng.uniform(1.22, 1.48))
        d_dur = float(rng.uniform(0.028, 0.052))
        pan = float(rng.uniform(-0.72, 0.72))
        gain = float(rng.uniform(0.05, 0.12))
        n = int(d_dur * SR)
        tt = np.arange(n, dtype=np.float64) / SR
        freq = f0 + (f1 - f0) * (tt / d_dur)
        phase = 2.0 * math.pi * np.cumsum(freq) / SR
        drop = np.sin(phase) * np.sin(math.pi * tt / d_dur) * np.exp(-tt * 26.0)
        add_stereo(buf, int(round(t_on * SR)), drop, pan=pan, gain=gain)

    buf = apply_warm_reverb_stereo(buf, mix=0.18)
    return wrap_tail_and_normalize(buf, loop_n, tail_n, target_db=-15.5)


def build_amb_rain_storm() -> np.ndarray:
    """10.0s stereo loop: 480 Hz lowpass wind surges + 600..5200 Hz dense storm rain curtain."""
    dur = 10.0
    loop_n = int(round(dur * SR))
    tail_n = int(round(TAIL_SEC * SR))
    total_n = loop_n + tail_n
    rng = np.random.default_rng(20260406)
    t = np.arange(total_n, dtype=np.float64) / SR

    sos_wind = signal.butter(3, 480.0, btype="lowpass", fs=SR, output="sos")
    gust_l = 0.58 + 0.42 * (0.5 + 0.5 * np.sin(2.0 * math.pi * t / 5.0 + 0.4))
    gust_r = 0.58 + 0.42 * (0.5 + 0.5 * np.sin(2.0 * math.pi * t / 5.0 + 2.1))
    surge = 0.72 + 0.28 * (0.5 + 0.5 * np.sin(2.0 * math.pi * t / 10.0 + 1.2))

    bed = np.zeros((total_n, 2), dtype=np.float64)
    bed[:, 0] += signal.sosfilt(sos_wind, rng.standard_normal(total_n)) * 0.62 * gust_l * surge
    bed[:, 1] += signal.sosfilt(sos_wind, rng.standard_normal(total_n)) * 0.62 * gust_r * surge

    rain_bands = [
        (600.0, 1500.0, 0.58, 3.6),
        (1500.0, 3100.0, 0.46, 6.2),
        (3100.0, 5200.0, 0.28, 9.5),
    ]
    for lo, hi, weight, mod_cutoff in rain_bands:
        sos_bp = signal.butter(2, [lo, hi], btype="bandpass", fs=SR, output="sos")
        sos_mod = signal.butter(2, mod_cutoff, btype="lowpass", fs=SR, output="sos")
        for ch in range(2):
            noise = signal.sosfilt(sos_bp, rng.standard_normal(total_n))
            mod = signal.sosfilt(sos_mod, rng.standard_normal(total_n))
            mod = mod / (np.std(mod) + 1e-9)
            env = np.clip(0.76 + 0.24 * mod, 0.35, 1.38) * surge
            bed[:, ch] += noise * env * weight

    buf = apply_continuous_loop_window(bed, loop_n, tail_n)
    buf = apply_warm_reverb_stereo(buf, mix=0.20)
    return wrap_tail_and_normalize(buf, loop_n, tail_n, target_db=-14.0)


def build_sfx_thunder_rumble() -> np.ndarray:
    """2.2s mono SFX: 42..190 Hz multi-stage rolling distant mountain thunder."""
    dur = 2.2
    n = int(round(dur * SR))
    t = np.arange(n, dtype=np.float64) / SR
    rng = np.random.default_rng(3021)

    # Filtered warm low-frequency noise bands (42..190 Hz) without harsh crackle
    sub_band = signal.sosfilt(
        signal.butter(3, [42.0, 95.0], btype="bandpass", fs=SR, output="sos"),
        rng.standard_normal(n),
    )
    low_band = signal.sosfilt(
        signal.butter(3, [85.0, 190.0], btype="bandpass", fs=SR, output="sos"),
        rng.standard_normal(n),
    )
    # Multi-stage rolling mountain echo envelope (3 swells across 2.2s)
    swell_1 = np.exp(-((t - 0.20) / 0.19) ** 2) * 0.95
    swell_2 = np.exp(-((t - 0.68) / 0.34) ** 2) * 1.00
    swell_3 = np.exp(-((t - 1.28) / 0.48) ** 2) * 0.62
    tail_bed = np.clip(t / 0.08, 0.0, 1.0) * np.exp(-t * 1.65) * 0.45

    # Slow organic amplitude undulation
    flutter = signal.sosfilt(
        signal.butter(2, 7.5, btype="lowpass", fs=SR, output="sos"),
        rng.standard_normal(n),
    )
    flutter = np.clip(0.78 + 0.28 * (flutter / (np.std(flutter) + 1e-9)), 0.32, 1.35)

    # Subtle sub-bass resonant body glide (62 -> 44 Hz)
    body_freq = 44.0 + 18.0 * np.exp(-t * 2.2)
    body_tone = np.sin(2.0 * math.pi * np.cumsum(body_freq) / SR) * (swell_1 * 0.35 + swell_2 * 0.28)

    env = (swell_1 + swell_2 + swell_3 + tail_bed) * flutter
    raw = (sub_band * 0.85 + low_band * 0.62) * env + body_tone
    # Gentle 220 Hz ceiling so no harsh high crackle leaks through
    raw = signal.sosfilt(signal.butter(3, 210.0, btype="lowpass", fs=SR, output="sos"), raw)
    return finalize_sfx_mono(raw, target_db=-6.0)

def main() -> None:
    jobs = [
        ("assets/audio/bgm/bgm_title.wav", build_bgm_title),
        ("assets/audio/bgm/bgm_meadow.wav", build_bgm_meadow),
        ("assets/audio/bgm/bgm_cottage.wav", build_bgm_cottage),
        ("assets/audio/ambient/amb_birds_breeze.wav", build_amb_birds_breeze),
        ("assets/audio/ambient/amb_stream_water.wav", build_amb_stream_water),
        ("assets/audio/ambient/amb_winter_wind.wav", build_amb_winter_wind),
        ("assets/audio/ambient/amb_rain_gentle.wav", build_amb_rain_gentle),
        ("assets/audio/ambient/amb_rain_storm.wav", build_amb_rain_storm),
        ("assets/audio/sfx/sfx_step_grass.wav", build_sfx_step_grass),
        ("assets/audio/sfx/sfx_step_dirt.wav", build_sfx_step_dirt),
        ("assets/audio/sfx/sfx_step_wood_stone.wav", build_sfx_step_wood_stone),
        ("assets/audio/sfx/sfx_step_snow.wav", build_sfx_step_snow),
        ("assets/audio/sfx/sfx_ui_click.wav", build_sfx_ui_click),
        ("assets/audio/sfx/sfx_ui_cancel.wav", build_sfx_ui_cancel),
        ("assets/audio/sfx/sfx_dialogue_open.wav", build_sfx_dialogue_open),
        ("assets/audio/sfx/sfx_dialogue_blip.wav", build_sfx_dialogue_blip),
        ("assets/audio/sfx/sfx_choice_select.wav", build_sfx_choice_select),
        ("assets/audio/sfx/sfx_pickup_flower.wav", build_sfx_pickup_flower),
        ("assets/audio/sfx/sfx_affection_up.wav", build_sfx_affection_up),
        ("assets/audio/sfx/sfx_portal_transition.wav", build_sfx_portal_transition),
        ("assets/audio/sfx/sfx_thunder_rumble.wav", build_sfx_thunder_rumble),
    ]

    print(f"Generating {len(jobs)} audio assets into {ROOT_DIR / 'assets/audio'} ...")
    for rel_path, builder in jobs:
        out_path = ROOT_DIR / rel_path
        audio = builder()
        write_wav(out_path, audio)
        frames = audio.shape[0]
        ch = 1 if audio.ndim == 1 else audio.shape[1]
        peak_db = 20.0 * math.log10(max(float(np.max(np.abs(audio))), 1e-12))
        print(f"  [OK] {rel_path:<42} ch={ch} dur={frames / SR:6.3f}s peak={peak_db:6.2f} dBFS")


if __name__ == "__main__":
    main()
