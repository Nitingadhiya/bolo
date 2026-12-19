"""Generates the app's short sound effects as 16-bit mono WAV files.

Run from the repository root:  python3 tool/make_sounds.py
Everything is synthesised, so there are no third-party audio licences.
"""
import math
import struct
import wave

RATE = 22050


def tone(freq, start, dur, vol=0.35, kind='sine'):
    return (freq, start, dur, vol, kind)


def render(notes, total):
    n = int(RATE * total)
    buf = [0.0] * n
    for freq, start, dur, vol, kind in notes:
        s0 = int(start * RATE)
        length = int(dur * RATE)
        for i in range(length):
            if s0 + i >= n:
                break
            t = i / RATE
            # soft attack, exponential decay
            env = min(1.0, t / 0.01) * math.exp(-4.0 * t / dur)
            phase = 2 * math.pi * freq * t
            if kind == 'sine':
                v = math.sin(phase) + 0.3 * math.sin(2 * phase)
            else:  # marimba-ish: sine plus a quick high partial
                v = math.sin(phase) + 0.4 * math.sin(4 * phase) * math.exp(-30 * t)
            buf[s0 + i] += vol * env * v
    peak = max(1e-9, max(abs(x) for x in buf))
    scale = 0.85 / peak if peak > 0.85 else 1.0
    return [x * scale for x in buf]


def save(name, samples):
    with wave.open(f'assets/sounds/{name}.wav', 'w') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, x)) * 32767)) for x in samples))


save('chime', render([tone(660, 0, .25, kind='m'), tone(880, .11, .3, kind='m'), tone(1320, .22, .45, kind='m')], .75))
save('boop', render([tone(260, 0, .22), tone(200, .13, .3)], .5))
save('fanfare', render([tone(523, 0, .22, kind='m'), tone(659, .15, .22, kind='m'), tone(784, .3, .22, kind='m'), tone(1047, .45, .8, kind='m')], 1.3))
save('pop', render([tone(900, 0, .08), tone(500, .02, .1)], .15))
save('tap', render([tone(740, 0, .12, vol=.25, kind='m')], .15))
for i, f in enumerate([523, 587, 659, 698, 784, 880, 988, 1047, 1175, 1319], start=1):
    save(f'count_{i}', render([tone(f, 0, .18, vol=.3, kind='m')], .2))
print('ok')
