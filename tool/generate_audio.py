"""Synthesize 3 seamless 100% offline 16-bit mono 22050Hz calm ambient WAV loops."""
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
    if peak > 0.90:
        samples = samples / peak * 0.90
    pcm = np.clip(samples * 32767.0, -32768, 32767).astype(np.int16)
    with wave.open(os.path.join(OUT, name), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())


def make_seamless(sig: np.ndarray, fade: int = 6615) -> np.ndarray:
    f = min(fade, len(sig) // 4)
    ramp = np.linspace(0.0, 1.0, f)
    out = sig.copy()
    out[:f] = sig[:f] * ramp + sig[-f:] * (1.0 - ramp)
    return out[:-f]


def build_all():
    rng = np.random.default_rng(7007)
    n = int(SR * 7.3)
    t = np.linspace(0.0, 7.3, n, endpoint=False)

    # 1. Soft Rain (smoothed pink-like noise + gentle droplet shimmer)
    white = rng.normal(0.0, 0.24, n)
    kernel = np.hanning(11)
    kernel /= kernel.sum()
    rain = np.convolve(white, kernel, mode="same")
    rain *= 0.88 + 0.12 * np.sin(2 * math.pi * 0.27 * t)
    save_wav("soft_rain.wav", make_seamless(rain))

    # 2. Deep Brown Noise (low-frequency grounding bed)
    raw = rng.normal(0.0, 1.0, n)
    brown = np.cumsum(raw)
    brown -= np.linspace(brown[0], brown[-1], n)
    brown = brown / (np.max(np.abs(brown)) + 1e-6) * 0.44
    save_wav("deep_brown_noise.wav", make_seamless(brown))

    # 3. Warm Night Hum (soft harmonic drone + subtle warm breath modulation)
    drone = (
        np.sin(2 * math.pi * 110.0 * t) * 0.26
        + np.sin(2 * math.pi * 164.81 * t) * 0.14
        + np.sin(2 * math.pi * 220.0 * t) * 0.08
    )
    mod = 0.82 + 0.18 * np.sin(2 * math.pi * (1.0 / 7.0) * t)
    hum = drone * mod + brown * 0.22
    save_wav("warm_night_hum.wav", make_seamless(hum))


if __name__ == "__main__":
    build_all()
    print("Calm offline audio WAVs generated successfully.")
