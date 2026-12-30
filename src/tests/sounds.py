# The sounds, worked out without a loudspeaker: how loud and how high each is as a phone plays it, and those of a whole scene together
#   sounds.py            each sound on its own. A phone's loudspeaker hardly plays what lies under 300 Hz, so that is left out of "phone"
#   sounds.py --set      the same, and it writes src/page/loud.json, which turns each one up or down to its place below. Then build again
#   sounds.py --scenes   the sounds of each scene with their times, through the limiter, and how long it is silent
# First: python3 src/build.py dev
import base64, json, sys, numpy as np
from phone import SRC, Site, phone, opened, ready
PLACE = {   # how loud each one should be beside the knock of a hard throw, in dB
    2: "boom crash chomp roar reap splash doors bonk poof snap", 0: "unlatch knock clang toll horn squawk boing trombone burst spit fire slash good bad laugh burp thudFar choir", -3: "touch drum stomp slap crunch shing fall shout cackle clack clatter moan soul gulp plop growl snort flap magic coins spell teeth slurp cluck crack gasp squeeze inflate strain",
    -6: "pick creak whoosh toss engrave armour bones scales arc fizz fallIn glint whirl charge water lift seat tap flaps claw drip blink flyOut shiver", -9: "press turnOn quill sizzle slither bubbles crickets rumble", -13: "howl hum embers"}
place = {n: d for d, names in PLACE.items() for n in names.split()}
HOW = {"clang": [0.6, 3], "touch": [26], "engrave": [13], "roar": [1, 60], "knock": [34, False], "glint": [4]}
RAW = """async ([name, how]) => { const a = new OfflineAudioContext(1, 44100 * 7, 44100); __d20.stage(new OfflineAudioContext(1, 44100, 44100)); await __d20.NOISES[name](a, 0.05, a.destination, ...how); const b = new Uint8Array((await a.startRendering()).getChannelData(0).buffer); let s = ''; for (let i = 0; i < b.length; i += 8192) s += String.fromCharCode(...b.subarray(i, i + 8192)); return btoa(s); }"""
ALL = """async ([calls, secs]) => { const a = new OfflineAudioContext(1, 44100 * secs, 44100), out = __d20.stage(a); for (const [name, how, at] of calls) { const g = a.createGain(); g.gain.value = __d20.TURN[name] ?? 1; g.connect(out); __d20.NOISES[name](a, at, g, ...how); } const b = new Uint8Array((await a.startRendering()).getChannelData(0).buffer); let s = ''; for (let i = 0; i < b.length; i += 8192) s += String.fromCharCode(...b.subarray(i, i + 8192)); return btoa(s); }"""
read = lambda s: np.frombuffer(base64.b64decode(s), np.float32).astype(float)
def small(d):   # through a phone's loudspeaker, and with the weight that an ear gives to each pitch
    f = np.fft.rfftfreq(len(d), 1 / 44100); x = (f / 300) ** 2; hp = x / np.sqrt((1 - x) ** 2 + 2 * x + 1e-12); shelf = np.sqrt((1 + 2.5 * (f / 1500) ** 2) / (1 + (f / 1500) ** 2)); return np.fft.irfft(np.fft.rfft(d) * hp * shelf, len(d))
def loudest(d, secs=0.1): n = int(44100 * secs); return 10 * np.log10(max(np.convolve(d * d, np.ones(n) / n, "valid").max(), 1e-12))
with phone() as c:
    g = opened(c, Site(SRC / "dev")); ready(g); g.evaluate("__d20.reel"); assert g.evaluate("!!__d20.tape"), "no sounds"; names = g.evaluate("Object.keys(__d20.NOISES)"); assert set(names) == set(place), (set(names) ^ set(place)); want = "--set" in sys.argv
    if "--scenes" not in sys.argv:
        got = {}
        for n in names: got[n] = read(g.evaluate(RAW, [n, HOW.get(n, [])]))
        base = loudest(small(got["knock"])); turn = {}; now = g.evaluate("__d20.TURN")
        for n in names:
            d = got[n]; f = np.abs(np.fft.rfft(d)) ** 2; hz = np.fft.rfftfreq(len(d), 1 / 44100); on = np.where(np.abs(d) > 0.004)[0]; part = lambda a, b: f"{f[(hz >= a) & (hz < b)].sum() / f.sum():4.0%}"; L = loudest(small(d)); turn[n] = round(float(10 ** ((base + place[n] - L) / 20)), 2); k = (turn if want else now).get(n, 1)
            print(f"{n:9s} phone {L + 20 * np.log10(k) - base:+6.1f} dB (place {place[n]:+d})  turned {k:5.2f}  peak {np.abs(d).max() * k:.2f}  lasts {(on[-1] - on[0]) / 44100:.1f} s   under 300 Hz {part(0, 300)}  to 1000 {part(300, 1000)}  to 4000 {part(1000, 4000)}  over {part(4000, 1e9)}")
        np.savez("/tmp/heard.npz", **got)
        if want: (SRC / "page/loud.json").write_text(json.dumps(turn, indent=1) + "\n"); print("src/page/loud.json is written: build again")
    else:
        import wave
        def told(name, calls, end):
            d = read(g.evaluate(ALL, [calls, end + 2])); s = small(d); n = 4410; env = np.sqrt(np.convolve(s * s, np.ones(n) / n, "same")); longest = run = 0
            for q in (env < 0.004)[: int(end * 44100)]: run = run + 1 if q else 0; longest = max(longest, run)
            print(f"{name:11s} {len(calls):3d} sounds of {len(set(x[0] for x in calls)):2d} kinds  peak {np.abs(d).max():.2f}  loudest {loudest(s):.1f} dB  longest silence {longest / 44100:.2f} s")
            with wave.open(f"/tmp/scene-{name}.wav", "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(44100); w.writeframes((np.clip(d, -1, 1) * 32767).astype("<i2").tobytes())
            np.save(f"/tmp/scene-{name}.npy", d); json.dump(calls, open(f"/tmp/scene-{name}.json", "w"))
        g.evaluate("window.requestAnimationFrame = () => 1")
        for i, v in enumerate([[900, 1500], [2600, 1900], [300, -600], [900, 1500, 6, 6], [1800, 1500, 20, 4]]):   # throws: middling, hard, soft, and 2 with 2 dice
            calls, end = g.evaluate("v => { __d20.epic.on = false; __d20.setDice(v.length > 2 ? v.slice(2) : [20]); for (let i = 0; i < 60; i++) __d20.simulate(1 / 60); window.__calls = []; window.__clock = 0; __d20.go(v[0], v[1]); let t = 0; for (; t < 12 && __d20.mode !== 'rest' && __d20.mode !== 'epic'; t += 1 / 60) { window.__clock = t; __d20.simulate(1 / 60); } const c = window.__calls; window.__calls = null; return [c, t]; }", v); told(f"throw{i}", calls, end)
        g.evaluate("() => { __d20.epic.on = false; __d20.setDice([20]); for (let i = 0; i < 60; i++) __d20.simulate(1 / 60); }")
        for name in g.evaluate("Object.keys(__d20.SCENES)"):
            calls, end = g.evaluate("n => { window.__calls = []; __d20.epicStart(n); const end = __d20.SCENES[n].time; for (let t = 0; t < end + 0.1; t += 1 / 60) { window.__clock = t; __d20.simulate(1 / 60); } const c = window.__calls; window.__calls = null; return [c, end]; }", name); told(name, calls, end)
