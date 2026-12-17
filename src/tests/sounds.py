# How loud and how high each sound is, worked out without a loudspeaker. A peak near 1 would crackle
# First: python3 src/build.py dev
import base64, numpy as np
from phone import SRC, Site, phone, opened, ready
HOW = {"boom": [1], "clang": [0.6, 3], "roar": [1, 52], "crash": [1], "cackle": [1, 0.95], "drum": [1], "fire": [1.75]}
PLAY = """async ([name, how]) => { const a = new OfflineAudioContext(1, 44100 * 4, 44100); __d20.NOISES[name](a, 0.05, __d20.stage(a), ...how); const b = new Uint8Array((await a.startRendering()).getChannelData(0).buffer); let s = ''; for (let i = 0; i < b.length; i += 8192) s += String.fromCharCode(...b.subarray(i, i + 8192)); return btoa(s); }"""
with phone() as c:
    g = opened(c, Site(SRC / "dev")); ready(g)
    for name in g.evaluate("Object.keys(__d20.NOISES)"):
        d = np.frombuffer(base64.b64decode(g.evaluate(PLAY, [name, HOW.get(name, [])])), np.float32); f = np.abs(np.fft.rfft(d)) ** 2; hz = np.fft.rfftfreq(len(d), 1 / 44100); on = np.where(np.abs(d) > 0.01)[0]; part = lambda a, b: f"{f[(hz >= a) & (hz < b)].sum() / f.sum():4.0%}"
        print(f"{name:7s} peak {np.abs(d).max():.2f}  lasts {(on[-1] - on[0]) / 44100:.1f} s   under 200 Hz {part(0, 200)}  to 1000 {part(200, 1000)}  to 4000 {part(1000, 4000)}  over {part(4000, 1e9)}")
