# Cuts, tunes and mixes the recordings, and puts them one after the other in 1 file, sounds.m4a, with their places in clips.json
#   python3 src/sounds/pack.py          the recordings that are not in src/sounds/raw yet are fetched from GitHub first
#   python3 src/sounds/pack.py --wav    also writes each sound on its own in src/sounds/cut, to listen to it
# It needs ffmpeg, and Python with numpy. Every recording is in the public domain (CC0): see sources.json, which also says who made it
import json, pathlib, subprocess, sys, urllib.parse, urllib.request, wave, numpy as np
HERE = pathlib.Path(__file__).resolve().parent; ROOT = HERE.parents[1]; RAW = HERE / "raw"; SR = 44100; rng = np.random.default_rng(20)
FROM = json.loads((HERE / "sources.json").read_text(encoding="utf-8")); PLACES, FILES = FROM["places"], FROM["files"]


def fetch(name):
    place, path = FILES[name]; to = RAW / (name + pathlib.PurePosixPath(path).suffix)
    if not to.exists():
        RAW.mkdir(exist_ok=True); p = PLACES[place]; url = f"https://raw.githubusercontent.com/{p['repo']}/{p['commit']}/{urllib.parse.quote(p['folder'] + path)}"; print("fetch", name); to.write_bytes(urllib.request.urlopen(url, timeout=60).read())
    return to


known = {}
def raw(name):   # mono, from its first sound on
    if name not in known:
        d = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", str(fetch(name)), "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True).stdout, np.float32).astype(float)
        d /= abs(d).max(); known[name] = d[max(np.argmax(abs(d) > 0.02) - 60, 0):]
    return known[name]


def band(d, hp=None, lp=None, order=4):   # what lies under hp or over lp fades away
    n = len(d) + SR // 4; f = np.fft.rfftfreq(n, 1 / SR); g = np.ones(len(f))
    if hp: g *= 1 / np.sqrt(1 + (hp / np.maximum(f, 1e-3)) ** order)
    if lp: g *= 1 / np.sqrt(1 + (f / lp) ** order)
    return np.fft.irfft(np.fft.rfft(d, n) * g, n)[:len(d)]


# a piece of a recording: from `at` on, `dur` seconds long as one hears it. rate: how fast it runs, which also makes it higher. bend: how the rate changes, [time, rate] points
def cut(name, at=0, dur=None, rate=1, hp=None, lp=None, fade=0.03, rise=0.0015, g=1.0, bend=None, back=False):
    d = raw(name)[int(at * SR):]; n = int((dur or len(d) / SR / rate) * SR); speed = np.interp(np.arange(n) / SR, *zip(*bend)) if bend else np.full(n, float(rate))
    if rate > 1.05: d = band(d, lp=20000 / rate, order=12)
    x = np.cumsum(speed) - speed[0]; d = np.interp(x, np.arange(len(d)), d, right=0)
    if back: d = d[::-1]
    if hp or lp: d = band(d, hp, lp)
    d = d / max(abs(d).max(), 1e-9); a, b = max(int(rise * SR), 1), max(int(fade * SR), 1); d[:a] *= np.linspace(0, 1, a) ** 1.5; b = min(b, n); d[n - b:] *= np.linspace(1, 0, b) ** 1.6; return d * g


def mix(*parts, dur=None):   # [time, sound] pairs
    n = int(dur * SR) if dur else max(int(t * SR) + len(d) for t, d in parts); out = np.zeros(n)
    for t, d in parts: i = int(t * SR); d = d[:n - i]; out[i:i + len(d)] += d
    if dur: k = min(int(0.05 * SR), n); out[n - k:] *= np.linspace(1, 0, k)
    return out


def shape(d, *points): t, v = zip(*points); return d * np.interp(np.arange(len(d)) / SR, t, v)


def room(d, wet=0.3, secs=1.4, tail=None):   # a wooden hall round it: its echo gets darker as it fades
    n = int(secs * SR); e = np.zeros(n); t = np.arange(n) / n
    for lo, hi, k in [(150, 700, 2.6), (700, 2200, 3.6), (2200, 6000, 6.0)]: e += band(rng.standard_normal(n), lo, hi) * (1 - t) ** k * (1.0 if lo < 2000 else 0.7)
    e[:int(0.012 * SR)] = 0; e /= np.sqrt((e ** 2).sum()); m = len(d) + n; w = np.fft.irfft(np.fft.rfft(d, m) * np.fft.rfft(e, m), m); out = np.concatenate([d, np.zeros(n)]) + w * wet; out = out[:int((tail or len(out) / SR) * SR)]; k = min(int(0.25 * SR), len(out)); out[-k:] *= np.linspace(1, 0, k) ** 1.4; return out


def loop(d, cross=0.12):   # its end flows into its beginning
    k = int(cross * SR); u = np.linspace(0, 1, k); head, tail = d[:k].copy(), d[-k:].copy(); d = d[:-k].copy(); d[:k] = head * np.sqrt(u) + tail * np.sqrt(1 - u); return d


semi = lambda n: 2 ** (n / 12)
def sounds():
    # ---- the dice: real dice on a table, and blows on boards ----
    for i, (n, at, dur) in enumerate([("dieThrow1", 0, 0.17), ("dieThrow2", 0.012, 0.15), ("dieThrow3", 0, 0.105), ("diceThrow1", 0, 0.115), ("diceThrow2", 0, 0.125), ("diceThrow2", 0.135, 0.12), ("diceThrow3", 0, 0.14), ("diceThrow4", 0, 0.085)]): yield f"die{i}", cut(n, at, dur, hp=140, fade=dur * 0.6, rise=0.0005)
    for i, n in enumerate(["hammer2", "hit8", "hit1"]): yield f"box{i}", cut(n, 0, 0.17, rate=[0.82, 0.8, 0.8][i], hp=70, lp=2600, fade=0.12, rise=0.0005)
    for i in range(4): yield f"touch{i}", mix([0, cut(f"chips{i + 1}", 0, 0.05, rate=0.62, hp=350, lp=9000, fade=0.04, rise=0.0005)], [0, cut("hit5", 0, 0.05, rate=1.5, hp=600, fade=0.04, rise=0.0005, g=0.35)])
    yield "lift0", cut("dieGrab1", 0.02, 0.40, hp=200, lp=7500, fade=0.1); yield "lift1", cut("dieGrab2", 0.22, 0.40, hp=200, lp=7500, fade=0.1)
    yield "toss0", cut("swish2", 0, 0.32, hp=160, fade=0.12, rise=0.01); yield "toss1", cut("swish3", 0, 0.36, hp=160, fade=0.14, rise=0.01)
    yield "seat", mix([0, cut("chipLay", 0, 0.10, rate=0.7, hp=180, lp=6000, fade=0.06, g=0.6)], [0, cut("dieThrow2", 0.012, 0.12, rate=0.85, hp=120, lp=4000, fade=0.08)])
    yield "engrave", mix([0, cut("anvil", 0, 0.42, rate=0.8, hp=300, fade=0.34)], [0, cut("hammer4", 0, 0.08, rate=0.8, hp=150, fade=0.06, g=0.7)])
    yield "quill0", cut("pen3", 0.62, 0.34, hp=300, fade=0.08, rise=0.02); yield "quill1", cut("pen3", 2.60, 0.34, hp=300, fade=0.08, rise=0.02)
    yield "tap", cut("hit5", 0, 0.09, rate=0.8, hp=100, lp=3500, fade=0.07, rise=0.0005); yield "press", cut("switch2", 0, 0.09, hp=200, fade=0.04, rise=0.0005)
    yield "pick", mix([0, cut("chips2", 0, 0.05, rate=0.55, hp=300, lp=7000, fade=0.04, rise=0.0005)], [0.045, cut("dieThrow2", 0.012, 0.12, hp=150, lp=6000, fade=0.08, g=0.8)])
    yield "charge", shape(cut("cymbal", 0, 0.9, hp=200, fade=0.05, back=True), (0, 0.05), (0.7, 0.7), (0.9, 1))
    yield "turnOn", cut("triangle", 0, 0.8, hp=500, fade=0.7)
    harp = [("harpD4", 1), ("harpF4", semi(1)), ("harpA4", 1), ("harpD6", 1), ("harpF6", semi(1))]; yield "good", room(mix(*[[i * 0.075, cut(n, 0, 1.0, rate=r, fade=0.8, g=0.9 - 0.08 * i)] for i, (n, r) in enumerate(harp)], [0, cut("timpaniD", 0, 0.9, rate=semi(1) * 0.89, fade=0.7, g=0.5)]), 0.3, 1.2, 1.7)
    yield "bad", room(mix([0, cut("tubaD", 0.05, 0.22, fade=0.08, g=0.7)], [0, cut("tromboneD1", 0.05, 0.22, rate=semi(0), fade=0.08, g=0.7)], [0, cut("timpaniA", 0, 0.3, fade=0.2, g=0.8)], [0.26, cut("tubaD", 0.05, 1.0, rate=semi(-3), fade=0.7, g=0.8)], [0.26, cut("tromboneD1", 0.05, 1.0, rate=semi(-3) * 1.03, fade=0.7, g=0.7)], [0.26, cut("timpaniE", 0, 1.0, fade=0.7, g=1)]), 0.35, 1.2, 1.9)
    # ---- wood, air, metal and water ----
    yield "creak0", cut("hinge", 0.35, 1.35, rate=0.80, hp=110, lp=6000, fade=0.3, rise=0.05); yield "creak1", mix([0, cut("hinge2", 1.92, 1.25, rate=0.78, hp=110, lp=6000, fade=0.25, rise=0.05)], [0, cut("cabinet", 0.6, 1.25, rate=0.7, hp=150, lp=5000, fade=0.4, rise=0.1, g=0.45)])
    yield "creak2", mix([0, cut("cabinet", 1.4, 1.2, rate=0.75, hp=110, lp=6000, fade=0.4, rise=0.08)], [0.25, cut("door", 0, 0.85, rate=0.72, hp=90, lp=5000, fade=0.2, rise=0.03, g=0.8)])
    yield "unlatch", mix([0, cut("latch", 0, 0.13, rate=0.8, hp=200, fade=0.05)], [0.09, cut("lock", 0.38, 0.18, rate=0.85, hp=150, fade=0.08, g=0.9)], [0.10, cut("hit8", 0, 0.16, rate=0.8, hp=90, lp=2500, fade=0.1, g=0.5)])
    yield "rumble", loop(cut("drawer", 0.05, 1.3, rate=0.62, hp=60, lp=2600, fade=0.02))
    yield "whoosh0", cut("swish3", 0, 0.46, rate=0.42, hp=90, fade=0.26, rise=0.05); yield "whoosh1", cut("swish2", 0, 0.44, rate=0.42, hp=90, fade=0.24, rise=0.05)
    yield "howl", loop(cut("wind", 2.2, 4.4, hp=170, lp=6500, fade=0.01, rise=0.01), 0.7)
    yield "hum", loop(mix([0, cut("celloD", 1.2, 3.0, hp=90, lp=2400, fade=0.01, rise=0.01, g=0.8)], [0, cut("celloA", 1.0, 3.0, hp=90, lp=2400, fade=0.01, rise=0.01, g=0.5)], [0, cut("violinD", 1.0, 3.0, hp=200, lp=3500, fade=0.01, rise=0.01, g=0.22)]), 0.6)
    yield "shing", mix([0, cut("unsheathe1", 0, 0.32, rate=0.9, hp=500, fade=0.08)], [0.16, cut("knife4", 0.10, 0.95, rate=0.8, hp=700, fade=0.8, rise=0.03, g=0.55)])
    yield "armour0", cut("mail1", 0, 0.34, rate=0.9, hp=200, fade=0.08); yield "armour1", cut("mail2", 0, 0.38, rate=0.95, hp=200, fade=0.08); yield "armour2", cut("armour", 0, 0.30, rate=0.9, hp=200, fade=0.08)
    yield "clatter", mix([0, cut("falling1", 0, 1.1, rate=0.92, hp=150, fade=0.4)], [0, cut("hammer2", 0, 0.14, hp=80, fade=0.1, g=0.5)])
    yield "toll", room(cut("chimeC3", 0, 2.8, rate=semi(-5), hp=60, fade=2.0), 0.4, 1.6, 3.0)
    yield "water", mix([0, cut("water3", 0, 1.4, rate=0.75, hp=120, fade=0.5, rise=0.2)], [0.1, cut("bubbles1", 0.4, 1.2, rate=0.8, hp=100, fade=0.4, rise=0.2, g=0.7)])
    yield "bubbles", loop(cut("bubbles1", 2.0, 2.0, hp=100, fade=0.01, rise=0.01), 0.2)
    yield "splash0", mix([0, cut("splash5", 0, 0.68, rate=0.85, hp=80, fade=0.3)], [0, cut("splash4", 0.2, 0.5, rate=0.7, hp=50, fade=0.3, g=0.7)], [0.2, cut("splash7", 0, 0.9, hp=300, fade=0.4, g=0.4)]); yield "splash1", mix([0, cut("splash1", 0.05, 0.75, rate=0.8, hp=80, fade=0.4)], [0, cut("splash4", 0.2, 0.5, rate=0.6, hp=50, fade=0.3, g=0.7)], [0.25, cut("splash11", 0, 0.9, hp=300, fade=0.5, g=0.4)])
    for i, (a, b) in enumerate([("mud3", "splash10"), ("mud5", "splash9"), ("mud4", "splash10")]): yield f"slap{i}", mix([0, cut("splash9", 0, 0.16, rate=0.6, hp=90, lp=3000, fade=0.1, g=0.5)], [0, cut(b, 0, 0.18, rate=0.75, hp=80, fade=0.1)], [0.01, cut(a, 0.08, 0.26, hp=150, fade=0.15, g=0.6)])
    yield "slither0", cut("slime3", 0, 0.62, rate=0.62, hp=90, lp=5000, fade=0.2, rise=0.04); yield "slither1", cut("slime9", 0, 0.62, rate=0.68, hp=90, lp=5000, fade=0.2, rise=0.04)
    # ---- what happens on a 20 ----
    yield "boom0", cut("thunder1", 0.95, 2.6, hp=45, fade=1.4, rise=0.004); yield "boom1", cut("thunder2", 0.30, 2.6, hp=45, fade=1.4, rise=0.004)
    yield "arc", loop(mix([0, cut("crackle", 0.3, 2.4, rate=1.5, hp=1400, fade=0.01, rise=0.01)], [0, cut("mains", 2.5, 2.4, rate=1.0, hp=250, lp=7000, fade=0.01, rise=0.01, g=0.55)]), 0.15)
    yield "fallIn", cut("swish1", 0, 0.29, rate=0.8, hp=500, fade=0.03, rise=0.09); yield "flyOut", cut("unsheathe3", 0, 0.30, rate=1.0, hp=700, fade=0.1)
    yield "glint", cut("glock", 0, 0.9, hp=400, fade=0.8, rise=0.0005)
    yield "clang", mix([0, cut("steel", 0, 0.3, rate=0.8, hp=200, fade=0.2, rise=0.0005)], [0, cut("knifetap", 0, 0.5, rate=0.7, hp=500, fade=0.4, rise=0.0005, g=0.6)], [0, cut("hammer2", 0, 0.14, rate=0.9, hp=80, fade=0.1, rise=0.0005, g=0.7)])
    chord = [("hornD", 1, 0.8), ("hornA", 1, 0.75), ("hornF", semi(1), 0.6), ("hornD", 2, 0.5), ("celloD", 0.5, 0.6), ("violinD", 1, 0.45), ("violinA", 1, 0.45), ("violinD5", 1, 0.35)]
    yield "choir", room(shape(mix(*[[0, cut(n, 0.10 if "horn" in n else 0.6, 2.3, rate=r, fade=0.9, rise=0.16, g=g)] for n, r, g in chord], [0, cut("timpaniD", 0, 1.8, rate=semi(1) * 0.89, fade=1.2, g=0.8)], [0, cut("cymbalhit", 0, 2.0, hp=400, fade=1.6, rise=0.02, g=0.35)]), (0, 0.8), (0.35, 1), (1.4, 0.9), (2.4, 0.6)), 0.4, 1.4, 3.1)
    yield "roar0", mix([0, cut("beast5", 0, 1.25, rate=0.58, hp=55, fade=0.4, rise=0.03)], [0, cut("roar3", 0, 1.2, rate=0.6, hp=45, fade=0.4, rise=0.03, g=0.8)], [0.03, cut("beast4", 0, 1.1, rate=0.45, hp=55, fade=0.4, rise=0.05, g=0.5)]); yield "roar1", mix([0, cut("beast6", 0, 0.8, rate=0.5, hp=55, fade=0.2, rise=0.03)], [0.1, cut("roar2", 0, 1.15, rate=0.6, hp=45, fade=0.4, rise=0.03, g=0.8)], [0.25, cut("beast9", 0, 0.95, rate=0.58, hp=55, fade=0.4, rise=0.05, g=0.7)])
    yield "growl", mix([0, cut("roar1", 0, 1.0, rate=0.52, hp=110, fade=0.3, rise=0.1)], [0, cut("snore", 0, 1.0, rate=0.7, hp=60, fade=0.3, rise=0.1, g=0.6)], [0.05, cut("beast5", 0, 0.95, rate=0.48, hp=110, fade=0.3, rise=0.1, g=0.9)])
    yield "snort", mix([0, cut("breathe", 0.02, 0.42, rate=0.85, hp=90, fade=0.2, rise=0.01)], [0, cut("ogre4", 0, 0.45, rate=0.9, hp=80, fade=0.2, g=0.5)])
    yield "gasp", cut("breathe", 0.02, 0.45, rate=0.95, hp=150, fade=0.03, rise=0.02, back=True)
    yield "crash", mix([0, cut("chop", 0, 0.19, rate=0.7, hp=70, fade=0.1, rise=0.0005)], [0, cut("cannon1", 0, 0.7, rate=0.8, hp=45, fade=0.4, g=0.9)], [0.01, cut("breaking1", 0, 0.42, rate=0.8, hp=150, fade=0.2, g=0.8)], [0.12, cut("falling_w1", 0, 0.55, rate=0.85, hp=200, fade=0.25, g=0.6)], [0.38, cut("falling_w2", 0, 0.32, hp=250, fade=0.15, g=0.35)], [0.62, cut("falling_w4", 0, 0.24, hp=250, fade=0.12, g=0.22)])
    yield "stomp", mix([0, cut("thump", 0.44, 0.33, hp=50, fade=0.2, rise=0.001)], [0, cut("giantdrum", 0, 0.35, hp=45, fade=0.25, g=0.6)])
    yield "horn", room(mix([0, cut("hornD", 0.06, 0.40, fade=0.08, rise=0.02)], [0, cut("tromboneD", 0.06, 0.40, rate=1, fade=0.08, rise=0.02, g=0.6)], [0.40, cut("hornA", 0.06, 1.25, fade=0.6, rise=0.02)], [0.40, cut("tromboneA", 0.06, 1.25, rate=semi(-1), fade=0.6, rise=0.02, g=0.6)], [0.40, cut("tubaD", 0.06, 1.25, rate=semi(0), fade=0.6, rise=0.03, g=0.5)]), 0.45, 1.4, 2.3)
    yield "slash", mix([0, cut("swish1", 0, 0.30, rate=0.55, hp=150, fade=0.12, rise=0.02)], [0.05, cut("unsheathe2", 0, 0.28, rate=0.85, hp=700, fade=0.1, g=0.6)], [0.12, cut("knife5", 0.45, 0.7, rate=0.8, hp=800, fade=0.6, rise=0.02, g=0.35)])
    yield "magic", room(mix([0, cut("markasc", 0.05, 2.9, rate=0.85, hp=400, fade=1.0, rise=0.05, g=0.8)], [0, cut("violinD", 0.5, 2.9, hp=200, fade=0.8, rise=1.6, g=0.6)], [0, cut("violinA", 0.5, 2.9, hp=200, fade=0.8, rise=1.9, g=0.5)], [0, cut("celloD", 0.5, 2.9, hp=80, fade=0.8, rise=1.2, g=0.7)]), 0.35, 1.3, 3.4)
    yield "sizzle", loop(cut("crackle", 1.6, 1.9, rate=1.35, hp=1800, fade=0.01, rise=0.01), 0.15)
    yield "cackle0", cut("cackling", 3.72, 1.02, rate=1.22, hp=250, fade=0.12, rise=0.01); yield "cackle1", cut("giggle", 0.30, 0.86, rate=1.3, hp=250, fade=0.12, rise=0.01)
    yield "shout", mix([0, cut("giant2", 0, 0.42, rate=1.25, hp=120, fade=0.15)], [0.012, cut("ogre1", 0, 0.30, rate=1.0, hp=120, fade=0.1, g=0.9)], [0.02, cut("giant5", 0, 0.40, rate=1.5, hp=120, fade=0.15, g=0.7)], [0.008, cut("giant1", 0, 0.40, rate=1.12, hp=120, fade=0.15, g=0.8)])
    yield "drum0", cut("drum20", 0, 0.65, rate=0.9, hp=45, fade=0.4, rise=0.0005); yield "drum1", cut("drum24", 0, 0.65, hp=45, fade=0.45, rise=0.0005)
    yield "coins", mix([0, cut("coinshake2", 0.05, 2.0, hp=500, fade=0.7, g=0.8)], [0, cut("coins1", 0, 0.68, hp=300, fade=0.2)], [0.5, cut("coin1", 0, 0.5, hp=500, fade=0.2, g=0.6)], [0.95, cut("coin2", 0, 0.8, hp=500, fade=0.3, g=0.45)])
    burn = cut("fireloop", 0.1, 2.7, rate=0.9, hp=70, lp=9000, fade=0.9, rise=0.12); blast = cut("gale", 0.2, 2.7, rate=1.45, hp=110, lp=6000, fade=0.9, rise=0.10); yield "fire", shape(mix([0, burn], [0, blast * 0.8], [0, cut("fw3", 0, 0.9, rate=0.6, hp=50, fade=0.6, rise=0.03, g=0.6)], [0.2, cut("crackle", 0, 2.4, hp=700, fade=0.8, rise=0.1, g=0.35)]), (0, 0.4), (0.15, 1), (1.75, 0.95), (2.7, 0))
    yield "embers", loop(cut("crackle", 0.2, 2.6, hp=250, fade=0.01, rise=0.01), 0.15)
    yield "flap", mix([0, cut("cloth1", 0, 0.45, rate=0.75, hp=45, fade=0.2, rise=0.02)], [0.04, cut("clothheavy", 0, 0.4, rate=0.6, hp=60, fade=0.2, rise=0.02, g=0.8)])
    yield "scales", loop(mix([0, cut("nails4", 0.4, 1.7, rate=0.55, hp=150, lp=4500, fade=0.01, rise=0.01)], [0, cut("rockfall", 0, 1.0, rate=0.6, hp=80, lp=3000, fade=0.3, rise=0.05, g=0.5)]), 0.2)
    # ---- what happens on a 1 ----
    yield "teeth", cut("vibraslap", 0, 0.75, rate=0.8, hp=250, fade=0.3); yield "slurp", cut("straw", 2.08, 0.58, rate=1.05, hp=120, fade=0.06, rise=0.03)
    yield "chomp", mix([0, cut("slam4", 0.03, 0.24, rate=0.8, hp=60, fade=0.12, rise=0.001)], [0, cut("cannon1", 0, 0.45, rate=0.9, hp=50, fade=0.3, g=0.7)], [0.02, cut("bonesdown", 0, 0.28, rate=0.8, hp=200, fade=0.15, g=0.6)], [0, cut("teethdrop", 0, 0.3, hp=300, fade=0.2, g=0.35)])
    yield "crunch0", mix([0, cut("stones2", 0, 0.42, rate=0.85, hp=120, fade=0.15)], [0, cut("breaking3", 0, 0.25, rate=0.8, hp=150, fade=0.1, g=0.7)]); yield "crunch1", mix([0, cut("rockbreak3", 0, 0.38, rate=0.8, hp=120, fade=0.15)], [0, cut("breaking4", 0, 0.2, rate=0.7, hp=150, fade=0.1, g=0.7)]); yield "crunch2", mix([0, cut("stones3", 0, 0.45, rate=0.95, hp=120, fade=0.18)], [0, cut("breaking1", 0, 0.3, rate=1.1, hp=150, fade=0.1, g=0.6)])
    yield "blink", mix([0, cut("slime7", 0, 0.10, rate=1.3, hp=250, fade=0.05)], [0.09, cut("plop1", 0, 0.05, rate=1.2, hp=250, fade=0.03, g=0.7)])
    yield "gulp", mix([0, cut("gulps", 1.30, 0.42, rate=0.95, hp=60, fade=0.12, rise=0.01)], [0.30, cut("swallow", 1.30, 0.30, hp=60, fade=0.12, rise=0.01, g=0.5)]); yield "burp", cut("burp", 0, 0.86, rate=0.95, hp=60, fade=0.12, rise=0.01)
    yield "spit", mix([0, cut("spit2", 0.10, 0.36, hp=100, fade=0.1)], [0, cut("plopair", 0, 0.34, rate=1.0, hp=100, fade=0.2, g=0.7)])
    has = [(0.075, 0.27), (0.375, 0.27), (0.675, 0.27), (0.97, 0.27), (1.27, 0.25)]; yield "laugh", room(mix(*[[i * 0.3125, cut("male", a, 0.30, rate=0.74 - 0.02 * i, hp=60, fade=0.09, rise=0.012, g=1 - 0.05 * i)] for i, (a, _) in enumerate(has)], [5 * 0.3125, cut("male", 1.27, 0.34, rate=0.60, hp=60, fade=0.15, rise=0.012, g=0.8)]), 0.20, 1.2, 2.5)
    yield "bones", mix([0, cut("bonesup", 0, 0.28, rate=0.9, hp=200, fade=0.1)], [0.11, cut("antlers", 0, 0.3, hp=250, fade=0.15, g=0.7)], [0.21, cut("bonesdown", 0, 0.28, hp=200, fade=0.1, g=0.8)], [0.34, cut("teethdrop", 0, 0.3, rate=0.9, hp=300, fade=0.2, g=0.5)])
    yield "reap", mix([0, cut("swish2", 0, 0.34, rate=0.7, hp=100, fade=0.15)], [0, cut("unsheathe4", 0, 0.26, rate=0.7, hp=400, fade=0.1, g=0.8)], [0.03, cut("knife4", 0.30, 1.1, rate=0.55, hp=300, fade=0.9, rise=0.01, g=0.7)], [0, cut("giantdrum", 0, 0.6, rate=0.8, hp=45, fade=0.45, g=0.8)])
    wobble = [(t / 60, (0.80 + 0.28 * t / 90) * (1 + 0.018 * np.sin(t / 60 * 2 * np.pi * 5.6))) for t in range(91)]
    yield "soul", room(mix([0, cut("glassD", 0.8, 1.5, hp=250, fade=0.6, rise=0.35, bend=wobble)], [0.1, cut("glassA", 0.8, 1.4, hp=250, fade=0.6, rise=0.5, g=0.45, bend=wobble)], [0, cut("shade8", 0, 1.3, rate=1.0, hp=350, fade=0.5, rise=0.3, g=0.35)]), 0.6, 1.4, 2.0)
    yield "moan", room(mix([0, cut("shade12", 0, 1.5, rate=0.58, hp=55, fade=0.5, rise=0.15)], [0.1, cut("shade9", 0, 1.5, rate=0.62, hp=55, fade=0.6, rise=0.2, g=0.5)]), 0.4, 1.2, 2.0)
    yield "squeeze", mix([0, cut("hinge2", 2.3, 0.6, rate=1.0, hp=120, lp=6000, fade=0.15, rise=0.05, g=0.6)], [0, cut("slime3", 0, 0.62, rate=0.7, hp=90, fade=0.2, rise=0.04)])
    yield "clack", mix([0, cut("squeakw2", 0.10, 0.12, hp=150, fade=0.04, g=0.8)], [0.07, cut("woodclose1", 0, 0.22, hp=70, fade=0.12)])
    yield "doors", mix([0, cut("squeakw1", 0, 0.24, rate=0.9, hp=120, fade=0.05, g=0.5)], [0.10, cut("slam2", 0, 0.32, rate=0.8, hp=55, fade=0.15)], [0.16, cut("doorclose4", 0.05, 0.4, rate=0.85, hp=55, fade=0.2, g=0.9)])
    yield "fall", cut("whistle", 0.55, 1.05, rate=1.0, hp=200, fade=0.1, rise=0.03); yield "thudFar", room(mix([0, cut("thump", 0.44, 0.5, hp=45, lp=1800, fade=0.3)], [0, cut("dieThrow3", 0, 0.44, rate=0.7, hp=120, lp=2500, fade=0.15, g=0.8)]), 0.9, 1.0, 1.2)
    yield "drip", room(cut("drop", 0, 0.35, hp=150, fade=0.2, rise=0.001), 0.8, 1.2, 1.1)
    yield "shiver", loop(cut("shuffle3", 0.15, 1.2, rate=1.1, hp=250, lp=9000, fade=0.01), 0.08)
    yield "boing", mix([0, cut("spring2", 0, 0.95, rate=0.8, hp=80, fade=0.35, rise=0.001)], [0, cut("spring1", 0, 0.7, rate=0.8, hp=80, fade=0.3, g=0.6)])
    yield "spell", cut("markdesc", 0.03, 1.4, rate=1.25, hp=500, fade=0.08, rise=0.1, back=True); yield "fizz", cut("wheeze3", 0.05, 0.46, hp=400, fade=0.12, rise=0.01)
    yield "poof", mix([0, cut("plopair", 0, 0.55, rate=0.7, hp=60, fade=0.3)], [0, cut("cloth3", 0, 0.4, rate=0.8, hp=50, fade=0.2, g=0.7)], [0.03, cut("markdesc", 0.03, 0.8, rate=1.2, hp=800, fade=0.6, rise=0.02, g=0.25)])
    yield "cluck0", cut("hen", 0.0, 0.30, hp=250, fade=0.05, rise=0.005); yield "cluck1", cut("hen", 0.42, 0.30, hp=250, fade=0.05, rise=0.005); yield "squawk", cut("hen", 0.74, 1.20, rate=1.12, hp=250, fade=0.15, rise=0.005)
    yield "flaps", cut("twirl", 0.45, 0.75, rate=1.2, hp=100, fade=0.15, rise=0.02); yield "claw0", cut("stone2", 0, 0.08, rate=0.8, hp=200, fade=0.04); yield "claw1", cut("bug1", 0, 0.09, rate=0.9, hp=200, fade=0.04)
    yield "strain", cut("henlong", 0.05, 0.46, hp=250, fade=0.08, rise=0.05, bend=[(0, 0.75), (0.46, 1.1)]); yield "plop", mix([0, cut("plop2", 0.03, 0.10, rate=0.9, hp=100, fade=0.05)], [0, cut("bubble2", 0.10, 0.12, hp=100, fade=0.05, g=0.8)])
    yield "inflate", cut("tape2", 0.4, 0.46, hp=250, fade=0.05, rise=0.04, bend=[(0, 0.8), (0.46, 1.7)]); yield "crack0", cut("cracking1", 0, 0.12, hp=400, fade=0.05, rise=0.0005); yield "crack1", cut("cracking3", 0, 0.13, hp=400, fade=0.05, rise=0.0005)
    yield "burst", mix([0, cut("snapbig", 0, 0.24, rate=0.8, hp=200, fade=0.1, rise=0.0005)], [0, cut("cracker", 0, 0.38, rate=0.9, hp=60, fade=0.2, g=0.8)], [0.05, cut("dishes", 0, 0.5, rate=1.1, hp=600, fade=0.3, g=0.35)])
    yield "snap", mix([0, cut("snapbig", 0, 0.26, hp=300, fade=0.1, rise=0.0005)], [0, cut("steel", 0, 0.3, rate=0.95, hp=200, fade=0.2, rise=0.0005, g=0.8)], [0.004, cut("knifetap3", 0, 0.8, rate=0.62, hp=300, fade=0.7, rise=0.001, g=0.7)])
    yield "whirl", loop(cut("twirl4", 0.3, 0.8, rate=1.1, hp=120, fade=0.01, rise=0.01), 0.1); yield "bonk", mix([0, cut("pot1", 0, 1.1, rate=0.85, hp=120, fade=0.8, rise=0.0005)], [0, cut("hammer1", 0, 0.18, hp=80, fade=0.1, g=0.5)])
    notes = [(0.0, "tromboneAs", 0, 0.36), (0.40, "tromboneAs", -1, 0.36), (0.80, "tromboneAs", -2, 0.36)]; yield "trombone", room(mix(*[[t, cut(n, 0.05, d, rate=semi(s), fade=0.08, rise=0.02, hp=80)] for t, n, s, d in notes], [1.20, cut("tromboneAsVib", 0.10, 1.3, hp=80, fade=0.35, rise=0.03, bend=[(0, semi(-3)), (0.7, semi(-3)), (1.3, semi(-5.5))])]), 0.25, 0.9, 2.8)
    yield "crickets", loop(cut("crickets", 0.3, 2.2, hp=1500, fade=0.01, rise=0.01), 0.2)


if __name__ == "__main__":
    # a click at the very start tells the page where the sound begins: what makes the file smaller also puts a little silence in front of it
    gap = np.zeros(int(0.05 * SR)); click = np.zeros(int(0.5 * SR)); click[int(0.05 * SR) + np.arange(-12, 13)] = 0.95 * np.hanning(25); all_, at, places = [click], len(click), {}
    for name, d in sounds():
        assert name not in places and np.isfinite(d).all() and abs(d).max() > 0.01, name; d = d / abs(d).max() * 0.80; places[name] = [round(at / SR - 0.05, 4), round(len(d) / SR, 4)]; all_ += [d, gap]; at += len(d) + len(gap)
        if "--wav" in sys.argv:
            (HERE / "cut").mkdir(exist_ok=True)
            with wave.open(str(HERE / "cut" / f"{name}.wav"), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(d, -1, 1) * 32767).astype("<i2").tobytes())
    d = np.concatenate(all_); to = ROOT / "sounds.m4a"; subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-", "-c:a", "aac", "-b:a", "96k", "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact", "-movflags", "+faststart", str(to)], input=d.astype("<f4").tobytes(), check=True)
    (HERE / "clips.json").write_text(json.dumps(places, separators=(",", ":")) + "\n"); unused = set(FILES) - set(known); print(len(places), "sounds,", round(len(d) / SR), "s,", to.stat().st_size // 1024, "KB", "unused:" if unused else "", *sorted(unused))
