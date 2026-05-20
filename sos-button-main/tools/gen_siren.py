"""Generate a 4-second siren tone WAV (looped by the audio player)."""
import math
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
ASSETS.mkdir(exist_ok=True)

SAMPLE_RATE = 44100
DURATION = 4.0
HI = 950
LO = 700
BEEP = 0.4
GAP = 0.05
AMP = 24000  # leave headroom so envelope doesn't clip int16


def gen():
    n = int(SAMPLE_RATE * DURATION)
    samples = []
    pattern = []
    cur = 0
    while cur < DURATION:
        # high beep
        for i in range(int(SAMPLE_RATE * BEEP)):
            t = i / SAMPLE_RATE
            envelope = 1 - 0.3 * math.cos(2 * math.pi * t / BEEP)
            v = int(AMP * envelope * math.sin(2 * math.pi * HI * t))
            pattern.append(v)
        # tiny gap
        for _ in range(int(SAMPLE_RATE * GAP)):
            pattern.append(0)
        # low beep
        for i in range(int(SAMPLE_RATE * BEEP)):
            t = i / SAMPLE_RATE
            envelope = 1 - 0.3 * math.cos(2 * math.pi * t / BEEP)
            v = int(AMP * envelope * math.sin(2 * math.pi * LO * t))
            pattern.append(v)
        for _ in range(int(SAMPLE_RATE * GAP)):
            pattern.append(0)
        cur += 2 * (BEEP + GAP)
    samples = pattern[:n]

    out = ASSETS / "siren.wav"
    with wave.open(str(out), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(SAMPLE_RATE)
        # write 16-bit little-endian samples
        import struct
        clipped = [max(-32768, min(32767, s)) for s in samples]
        f.writeframes(b"".join(struct.pack("<h", s) for s in clipped))
    print(f"wrote {out}")


if __name__ == "__main__":
    gen()
