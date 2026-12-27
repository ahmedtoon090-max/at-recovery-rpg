"""Generate 3 lightweight, 100% offline calming WAV ambient loops for ATP Pomodoro v10."""
import math
import os
import random
import struct
import wave

OUT_DIR = os.path.join("assets", "audio")
SAMPLE_RATE = 16000
DURATION_SEC = 4  # Clean seamless loopable buffers (~128 KB each)


def write_wav(filename: str, samples: list[float]) -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    path = os.path.join(OUT_DIR, filename)
    # Apply short 0.15s crossfade fade-in/out for click-free looping
    fade = int(SAMPLE_RATE * 0.15)
    n = len(samples)
    for i in range(fade):
        w = i / fade
        samples[i] *= w
        samples[n - 1 - i] *= w
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        frames = bytearray()
        for s in samples:
            clamped = max(-1.0, min(1.0, s))
            frames.extend(struct.pack("<h", int(clamped * 32767)))
        wf.writeframes(bytes(frames))
    print(f"AUDIO={filename} BYTES={os.path.getsize(path)}")


def gen_soft_rain() -> None:
    rng = random.Random(101)
    n = SAMPLE_RATE * DURATION_SEC
    out = []
    lp = 0.0
    for i in range(n):
        white = rng.uniform(-1.0, 1.0)
        lp = 0.82 * lp + 0.18 * white
        patter = 0.08 * math.sin(2 * math.pi * 1.5 * i / SAMPLE_RATE)
        out.append((lp * 0.42) + patter * 0.05)
    write_wav("soft_rain.wav", out)


def gen_brown_noise() -> None:
    rng = random.Random(202)
    n = SAMPLE_RATE * DURATION_SEC
    out = []
    acc = 0.0
    for _ in range(n):
        acc = (acc + rng.uniform(-0.08, 0.08)) * 0.985
        out.append(acc * 0.85)
    write_wav("brown_noise.wav", out)


def gen_warm_night() -> None:
    rng = random.Random(303)
    n = SAMPLE_RATE * DURATION_SEC
    out = []
    lp = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        drone = (
            0.22 * math.sin(2 * math.pi * 110.0 * t)
            + 0.14 * math.sin(2 * math.pi * 164.81 * t)
            + 0.08 * math.sin(2 * math.pi * 220.0 * t)
        )
        lp = 0.92 * lp + 0.08 * rng.uniform(-0.3, 0.3)
        out.append(drone * 0.45 + lp * 0.25)
    write_wav("warm_night.wav", out)


if __name__ == "__main__":
    gen_soft_rain()
    gen_brown_noise()
    gen_warm_night()
