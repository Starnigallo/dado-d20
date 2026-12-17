# The game, played with a finger: throws, scenes, a scene that is broken off, the long press, the order of the scenes and the sounds
# First: python3 src/build.py dev
import math, time
from phone import SRC, Site, Finger, Checks, phone, opened, ready
check, errors, site = Checks(), [], Site(SRC / "dev")
with phone((320, 600)) as c:
    g = opened(c, site, errors=errors); ready(g); finger = Finger(c, g); mode = lambda: g.evaluate("__d20.mode"); text = lambda: g.evaluate("document.getElementById('plate').textContent"); past = lambda: g.evaluate("document.getElementById('past').textContent")
    def wait(*modes): g.wait_for_function("m => m.includes(__d20.mode)", arg=list(modes), timeout=180000)
    written = lambda: g.evaluate("[...document.getElementById('past').children].map(s => +s.textContent)"); seen = []
    def stop():   # the plate and the list are read at the same moment, in the first picture after the die lies still
        return g.wait_for_function("m => m.includes(__d20.mode) && [parseInt(document.getElementById('plate').textContent), [...document.getElementById('past').children].map(s => +s.textContent)]", arg=["rest", "epic"], timeout=180000).json_value()
    def settle(): n, now = stop(); seen.insert(0, n); check("a number shows", n in range(1, 21), n); check("  and is written in the list at once", now == seen[:4], now); wait("rest")
    for k in range(5): finger.flick(160, 300, 90 - 40 * k, -190); time.sleep(0.2); check("a flick throws the die", mode() == "fly", mode()); check("  the list stays as it was while it rolls", written() == seen[:4], written()); settle()
    for k in range(6):   # a die that is only put down counts when it shows another number
        finger.down(160, 300); [(finger.to(160 + (k % 3 - 1) * i * 9, 300 - i * (4 + 5 * k)), time.sleep(0.04)) for i in range(1, 8)]; time.sleep(0.4); finger.up(); n, now = stop(); other = n != seen[0]; seen[:0] = [n] if other else []; check("put down, it shows " + ("another number, which is written at once" if other else "the same number, which is not written twice"), now == seen[:4], [n, now]); wait("rest")
    for name in g.evaluate("Object.keys(__d20.SCENES)"):
        g.evaluate("n => { __d20.tell(20, true); __d20.epicStart(n); }", name); seen.insert(0, 20); check("the list has the 20 as its scene starts", written() == seen[:4], written()); check("a 20 starts " + name, mode() == "epic", text()); finger.down(160, 300); finger.up(); time.sleep(0.2); check("  a tap does not stop it", mode() == "epic"); wait("rest")
        end = g.evaluate("() => { const e = __d20.epic; return [e.on, e.quads.length, e.dust.length, document.getElementById('box').style.transform]; }"); check("  it ends with no trace", end == [False, 0, 0, ""], end)
    g.evaluate("__d20.epicStart('guerriero')"); g.wait_for_function("__d20.epic.t > 2.2", timeout=90000); finger.down(160, 420)
    for i in range(1, 8): finger.to(160 - i * 6, 420 - i * 14); time.sleep(0.03)
    check("the die can be taken out of a scene", mode() == "hand", mode()); g.wait_for_function("!__d20.epic.on", timeout=20000); time.sleep(0.4); p = g.evaluate("__d20.die.p"); check("it hangs under the finger", math.hypot(p[0] + 42) < 40, [round(v) for v in p])
    finger.flick(118, 322, 120, -144, down=False); time.sleep(0.2); check("and can be thrown again", mode() == "fly", mode()); settle()
    before = past(); x, y = g.evaluate("() => { const r = document.getElementById('plate').getBoundingClientRect(); return [r.x + r.width / 2, r.y + r.height / 2]; }"); finger.down(x, y); time.sleep(1); finger.up(); check("a long press on the plate shows a scene", mode() == "epic", text()); check("  which does not count as a throw", past() == before)
    seq = g.evaluate("() => { localStorage.removeItem('d20-bag'); localStorage.removeItem('d20-last'); return Array.from({ length: 700 }, () => __d20.nextScene()); }"); n = len(set(seq)); check("all scenes come before one comes again", all(len(set(seq[i:i + n])) == n for i in range(0, 700 // n * n, n)), n); check("none comes twice in a row", all(a != b for a, b in zip(seq, seq[1:])))
    bad = g.evaluate("async () => { const bad = []; for (const n in __d20.NOISES) try { const a = new OfflineAudioContext(1, 44100, 44100); __d20.NOISES[n](a, 0, __d20.stage(a)); await a.startRendering(); } catch (x) { bad.push(n + ': ' + x); } return bad; }"); check("all sounds play", not bad, bad); check("no errors", not errors, errors[:3])
check.end()
