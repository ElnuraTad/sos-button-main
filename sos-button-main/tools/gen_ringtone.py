"""Generate a soft phone-style ringtone WAV (looped by the audio player)."""
import math
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
ASSETS.mkdir(exist_ok=True)

SAMPLE_RATE = 44100
DURATION = 4.0   # 4-second loop: ring 1.5s, silence 0.5s, ring 1.5s, silence 0.5s
F1 = 440         # classic phone tones — North American CO sound
F2 = 480
RING_ON = 1.5
RING_OFF = 0.5
AMP = 16000      # softer than the siren


def gen():
    out = ASSETS / "ringtone.wav"
    samples = []
    cur = 0.0
    while cur < DURATION:
        # ring (mix of two sines, gentle attack/release)
        n = int(SAMPLE_RATE * RING_ON)
        for i in range(n):
            t = i / SAMPLE_RATE
            # exponential attack/release envelope
            attack = min(1.0, t / 0.05)
            release = min(1.0, (RING_ON - t) / 0.05)
            env = min(attack, release) * (0.6 + 0.4 * math.sin(2 * math.pi * t * 18))
            v = int(
                AMP * env *
                (math.sin(2 * math.pi * F1 * t) +
                 math.sin(2 * math.pi * F2 * t)) / 2
            )
            samples.append(max(-32768, min(32767, v)))
        # silence
        for _ in range(int(SAMPLE_RATE * RING_OFF)):
            samples.append(0)
        cur += RING_ON + RING_OFF

    # trim to exact duration
    samples = samples[: int(SAMPLE_RATE * DURATION)]
    with wave.open(str(out), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(SAMPLE_RATE)
        f.writeframes(b"".join(struct.pack("<h", s) for s in samples))
    print(f"wrote {out}")


if __name__ == "__main__":
    gen()
