"""Synthesize lightweight 100% offline 16-bit mono 22050Hz WAV SFX & ambient loops."""
import math
import os
import wave

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "audio")
os.makedirs(OUT, exist_ok=True)
SR = 22050


def save_wav(name: str, samples: np.ndarray):
    peak = float(np.max(np.abs(samples))) if samples.size else 1.0
    if peak > 0.92:
        samples = samples / peak * 0.92
    pcm = np.clip(samples * 32767.0, -32768, 32767).astype(np.int16)
    path = os.path.join(OUT, name)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())


def make_seamless(sig: np.ndarray, fade_samples: int = 4410) -> np.ndarray:
    n = len(sig)
    f = min(fade_samples, n // 4)
    ramp = np.linspace(0.0, 1.0, f)
    out = sig.copy()
    out[:f] = sig[:f] * ramp + sig[-f:] * (1.0 - ramp)
    return out[:-f]


def tone(freq, dur, amp=0.5, wave_type="sine", decay=5.0):
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    if wave_type == "square":
        s = np.sign(np.sin(2 * math.pi * freq * t))
    elif wave_type == "tri":
        s = 2 * np.abs(2 * (t * freq - np.floor(t * freq + 0.5))) - 1
    else:
        s = np.sin(2 * math.pi * freq * t)
    env = np.exp(-decay * t) * np.minimum(1.0, t / 0.008)
    return s * env * amp


def build_all():
    rng = np.random.default_rng(1337)

    # 1. tap_glass.wav
    t = np.linspace(0, 0.22, int(SR * 0.22), endpoint=False)
    sig = (np.sin(2 * math.pi * 1320 * t) * 0.5 + np.sin(2 * math.pi * 2640 * t) * 0.25) * np.exp(-16 * t)
    save_wav("tap_glass.wav", sig)

    # 2. tap_8bit.wav
    save_wav("tap_8bit.wav", tone(880, 0.09, 0.35, "square", 18.0))

    # 3. spell_cast.wav
    t = np.linspace(0, 0.55, int(SR * 0.55), endpoint=False)
    sweep = np.sin(2 * math.pi * (320 + 820 * t) * t) * 0.45
    noise = rng.normal(0, 0.15, len(t)) * np.sin(math.pi * t / 0.55)
    save_wav("spell_cast.wav", (sweep + noise) * np.exp(-3.2 * t))

    # 4. sword_slash.wav
    t = np.linspace(0, 0.28, int(SR * 0.28), endpoint=False)
    slash = rng.normal(0, 0.45, len(t)) * np.exp(-12 * t) + np.sin(2 * math.pi * (900 - 2200 * t) * t) * 0.3 * np.exp(-10 * t)
    save_wav("sword_slash.wav", slash)

    # 5. critical_hit.wav
    t = np.linspace(0, 0.45, int(SR * 0.45), endpoint=False)
    thump = np.sin(2 * math.pi * (140 * np.exp(-7 * t)) * t) * 0.7 * np.exp(-8 * t)
    ring = np.sin(2 * math.pi * 1180 * t) * 0.35 * np.exp(-9 * t)
    burst = rng.normal(0, 0.45, len(t)) * np.exp(-20 * t)
    save_wav("critical_hit.wav", thump + ring + burst)

    # 6. boss_defeat.wav (~1.6s fanfare)
    notes = [523.25, 659.25, 783.99, 1046.5]
    parts = [tone(f, 0.22, 0.45, "tri", 3.5) + tone(f * 2, 0.22, 0.18, "sine", 5.0) for f in notes[:3]]
    parts.append(tone(notes[3], 0.85, 0.55, "tri", 1.8) + tone(notes[3] * 0.5, 0.85, 0.3, "sine", 2.0))
    save_wav("boss_defeat.wav", np.concatenate(parts))

    # 7. chest_open.wav
    sparkle = np.concatenate([tone(f, 0.14, 0.4, "sine", 6.5) for f in [659.25, 880.0, 1174.66, 1567.98]])
    save_wav("chest_open.wav", sparkle)

    # 8. level_up.wav
    arp = np.concatenate([tone(f, 0.13, 0.42, "tri", 4.5) for f in [440, 554.37, 659.25, 880, 1108.73]])
    save_wav("level_up.wav", arp)

    # 9. breath_inhale.wav (1.4s soft rising cue)
    t = np.linspace(0, 1.4, int(SR * 1.4), endpoint=False)
    env = np.sin(math.pi * t / 1.4) ** 1.3
    inh = (np.sin(2 * math.pi * (220 + 90 * t) * t) * 0.28 + rng.normal(0, 0.04, len(t))) * env
    save_wav("breath_inhale.wav", inh)

    # 10. breath_exhale.wav (1.6s soft falling cue)
    t = np.linspace(0, 1.6, int(SR * 1.6), endpoint=False)
    env = np.sin(math.pi * t / 1.6) ** 1.2
    exh = (np.sin(2 * math.pi * (310 - 95 * t) * t) * 0.26 + rng.normal(0, 0.04, len(t))) * env
    save_wav("breath_exhale.wav", exh)

    # 11. chiptune_blip.wav
    chip = np.concatenate([tone(f, 0.09, 0.32, "square", 12.0) for f in [523.25, 659.25, 783.99, 1046.5]])
    save_wav("chiptune_blip.wav", chip)

    # 12. ambient_brown_noise.wav (6s seamless loop)
    raw = rng.normal(0, 1, int(SR * 6.4))
    brown = np.cumsum(raw)
    brown = brown - np.linspace(brown[0], brown[-1], len(brown))
    brown = brown / (np.max(np.abs(brown)) + 1e-6) * 0.38
    save_wav("ambient_brown_noise.wav", make_seamless(brown))

    # 13. ambient_campfire.wav (6s warm bed + gentle crackles)
    bed = brown * 0.65
    crackles = np.zeros_like(bed)
    for _ in range(42):
        idx = int(rng.integers(200, len(bed) - 500))
        clen = int(rng.integers(40, 180))
        ct = np.linspace(0, 1, clen)
        crackles[idx : idx + clen] += rng.normal(0, 0.4, clen) * np.exp(-8 * ct)
    save_wav("ambient_campfire.wav", make_seamless(bed + crackles))

    # 14. ambient_rain.wav (6s soft filtered rain)
    white = rng.normal(0, 0.22, int(SR * 6.4))
    kernel = np.ones(7) / 7.0
    rain = np.convolve(white, kernel, mode="same")
    save_wav("ambient_rain.wav", make_seamless(rain))


if __name__ == "__main__":
    build_all()
    print("Audio WAVs generated successfully.")
