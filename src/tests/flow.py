# The game, played with a finger: throws, scenes, a scene that is broken off, the long press, the order of the scenes and the sounds
# First: python3 src/build.py dev
import math, time
from phone import SRC, Site, Finger, Checks, phone, opened, ready
check, errors, site = Checks(), [], Site(SRC / "dev")
with phone((320, 600)) as c:
    g = opened(c, site, errors=errors); ready(g); finger = Finger(c, g); mode = lambda: g.evaluate("__d20.mode"); text = lambda: g.evaluate("document.getElementById('plate').textContent"); past = lambda: g.evaluate("document.getElementById('past').textContent")
    def wait(*modes): g.wait_for_function("m => m.includes(__d20.mode)", arg=list(modes), timeout=180000)
    def settle(): wait("rest", "epic"); check("a number shows", text()[:1].isdigit(), text()); wait("rest")
    finger.flick(160, 300, 90, -190); time.sleep(0.2); check("a flick throws the die", mode() == "fly", mode()); settle()
    for name in g.evaluate("Object.keys(__d20.SCENES)"):
        g.evaluate("n => { __d20.tell(20, true); __d20.epicStart(n); }", name); check("a 20 starts " + name, mode() == "epic", text()); finger.down(160, 300); finger.up(); time.sleep(0.2); check("  a tap does not stop it", mode() == "epic"); wait("rest")
        end = g.evaluate("() => { const e = __d20.epic; return [e.on, e.quads.length, e.dust.length, document.getElementById('box').style.transform]; }"); check("  it ends with no trace", end == [False, 0, 0, ""], end)
    g.evaluate("__d20.epicStart('guerriero')"); g.wait_for_function("__d20.epic.t > 2.2", timeout=90000); finger.down(160, 420)
    for i in range(1, 8): finger.to(160 - i * 6, 420 - i * 14); time.sleep(0.03)
    check("the die can be taken out of a scene", mode() == "hand", mode()); g.wait_for_function("!__d20.epic.on", timeout=20000); time.sleep(0.4); p = g.evaluate("__d20.die.p"); check("it hangs under the finger", math.hypot(p[0] + 42) < 40, [round(v) for v in p])
    for i in range(1, 7): finger.to(118 + i * 20, 322 - i * 24); time.sleep(0.012)
    finger.up(); time.sleep(0.2); check("and can be thrown again", mode() == "fly", mode()); settle()
    before = past(); x, y = g.evaluate("() => { const r = document.getElementById('plate').getBoundingClientRect(); return [r.x + r.width / 2, r.y + r.height / 2]; }"); finger.down(x, y); time.sleep(1); finger.up(); check("a long press on the plate shows a scene", mode() == "epic", text()); check("  which does not count as a throw", past() == before)
    seq = g.evaluate("() => { localStorage.removeItem('d20-bag'); localStorage.removeItem('d20-last'); return Array.from({ length: 700 }, () => __d20.nextScene()); }"); n = len(set(seq)); check("all scenes come before one comes again", all(len(set(seq[i:i + n])) == n for i in range(0, 700 // n * n, n)), n); check("none comes twice in a row", all(a != b for a, b in zip(seq, seq[1:])))
    bad = g.evaluate("async () => { const bad = []; for (const n in __d20.NOISES) try { const a = new OfflineAudioContext(1, 44100, 44100); __d20.NOISES[n](a, 0, __d20.stage(a)); await a.startRendering(); } catch (x) { bad.push(n + ': ' + x); } return bad; }"); check("all sounds play", not bad, bad); check("no errors", not errors, errors[:3])
check.end()
