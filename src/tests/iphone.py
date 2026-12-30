# The sound on an iPhone, with its rules copied in phone.py: it starts only from a real tap, and the silent switch mutes a page that does not ask for the channel of music
# First: python3 src/build.py dev
import time
from phone import SRC, Site, phone, opened, ready, Finger, Checks
check = Checks(); site = Site(SRC / "dev"); size = (320, 600)
plate = lambda g: g.evaluate("document.getElementById('plate').textContent"); state = lambda g: g.evaluate("[__d20.mode, iphone.heard, __d20.missed]"); waits = lambda g: g.evaluate("document.getElementById('sound').classList.contains('wait')")
def still(g): g.wait_for_function("['rest', 'epic'].includes(__d20.mode)", timeout=180000); g.evaluate("() => { if (__d20.epic.on) __d20.epic.t = __d20.epic.end; }"); g.wait_for_function("!__d20.epic.on && __d20.mode === 'rest'", timeout=60000)   # a 1 or a 20 brings a scene: on to its end
def start(c, errors, before=""):
    g = opened(c, site, errors=errors); ready(g, False); g.evaluate("__d20.reel"); g.evaluate("() => { window.played = []; for (const k in __d20.NOISES) { const f = __d20.NOISES[k]; __d20.NOISES[k] = (...a) => { played.push(k); return f(...a); }; } }"); before and g.evaluate(before); return g, Finger(c, g)
tap = lambda f, x=160, y=300, long=0.07: (f.down(x, y), time.sleep(long), f.up())
errors = []

with phone(size, iphone=True) as c:
    g, f = start(c, errors); check("the box is shut when the page opens", state(g) == ["shut", False, False] and plate(g) == "Tocca per aprire", [state(g), plate(g)]); n = g.evaluate("__d20.cover.on"); check("  the lid is drawn", n)
    tap(f); g.wait_for_function("iphone.heard", timeout=4000); check("a tap opens it and starts the sound, also while the phone is silent", g.evaluate("navigator.audioSession.type") == "playback"); g.wait_for_function("!__d20.cover.on", timeout=30000); p = g.evaluate("played"); check("  one hears the latch, the boards and the end", {"unlatch", "creak", "rumble", "knock"} <= set(p), p); check("  the die can be thrown", state(g)[0] == "rest" and plate(g).startswith("Lancia"), plate(g))
    g.evaluate("played.length = 0"); f.flick(160, 300, 100, -190); still(g); p = g.evaluate("played"); check("a throw is heard", {"lift", "toss", "knock", "seat", "engrave"} <= set(p), sorted(set(p)))
    g.evaluate("() => { Object.defineProperty(document, 'hidden', { configurable: true, get: () => true }); document.dispatchEvent(new Event('visibilitychange')); }"); time.sleep(0.5); check("away from the app it falls silent", not g.evaluate("iphone.heard"))
    time.sleep(5); g.evaluate("() => { Object.defineProperty(document, 'hidden', { configurable: true, get: () => false }); document.dispatchEvent(new Event('visibilitychange')); }"); time.sleep(1.2); check("back in it, it is heard again without a tap", g.evaluate("iphone.heard") and not waits(g))
    g.evaluate("played.length = 0"); g.locator("#sound").tap(); time.sleep(0.6); check("the button turns it off, and gives the phone's sound back to others", state(g)[1:] == [False, False] and g.evaluate("navigator.audioSession.type") == "auto", state(g)); g.locator("#sound").tap(); time.sleep(0.6); check("  and on again, with a chime", g.evaluate("iphone.heard") and "turnOn" in g.evaluate("played"), g.evaluate("played"))
    check("only 1 audio context was made", g.evaluate("iphone.made") == 1, g.evaluate("iphone.made"))

with phone(size, iphone=True) as c:   # someone swipes over the lid, which is no tap
    g, f = start(c, errors); f.flick(160, 300, 100, -190); g.wait_for_function("!__d20.cover.on && __d20.mode === 'rest'", timeout=30000); time.sleep(1.2); check("a swipe opens the box too", state(g)[0] == "rest"); check("  but no sound can start: the plate asks for a tap, and the loudspeaker blinks", plate(g) == "Tocca per il suono" and waits(g) and not g.evaluate("iphone.heard"), plate(g))
    f.flick(160, 300, 100, -190); still(g); check("  the die is thrown all the same", g.evaluate("document.getElementById('past').textContent") != "" and waits(g)); g.evaluate("played.length = 0"); tap(f); time.sleep(0.6); check("a tap anywhere starts the sound, with a chime", g.evaluate("iphone.heard") and not waits(g) and "turnOn" in g.evaluate("played"), g.evaluate("played"))

with phone(size, iphone=True) as c:   # iOS 26.0 and 26.1 keep a web app mute
    g, f = start(c, errors, "iphone.broken = true"); tap(f); g.wait_for_function("!__d20.cover.on", timeout=30000); check("a phone that cannot start the sound opens the box all the same", state(g)[0] == "rest"); time.sleep(2.2); check("  and says so", plate(g) == "Suono bloccato" and waits(g), plate(g)); f.flick(160, 300, 100, -190); still(g); check("  the die can be thrown", g.evaluate("document.getElementById('past').textContent") != "")
    g.evaluate("iphone.broken = false"); tap(f); time.sleep(0.8); check("  the next tap tries anew", g.evaluate("iphone.heard") and g.evaluate("iphone.made") == 2, g.evaluate("iphone.made"))

with phone(size, iphone=True) as c:   # the sound was turned off last time
    g, f = start(c, errors); g.evaluate("localStorage.setItem('d20-sound', 'false')"); g.reload(); ready(g, False); check("with the sound off the box is open from the start", state(g) == ["rest", False, False] and plate(g).startswith("Lancia"), plate(g)); f.flick(160, 300, 100, -190); still(g); check("  and silent", g.evaluate("iphone.made") == 0)
    g.locator("#sound").tap(); time.sleep(0.6); check("  the button starts the sound", g.evaluate("iphone.heard"))

with phone(size, iphone=True) as c:   # the plate is what one reads, so it opens the box as well
    g, f = start(c, errors); x, y = g.evaluate("() => { const r = document.getElementById('plate').getBoundingClientRect(); return [r.x + r.width / 2, r.y + r.height / 2]; }"); tap(f, x, y); time.sleep(0.8); check("a tap on the plate opens the box too", state(g)[:2] == ["rest", True], state(g))
check("no errors", not errors, errors[:3]); check.end()
