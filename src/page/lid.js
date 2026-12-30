// THE LID. An iPhone lets a page be heard only after a real tap, and a throw is none: the finger goes farther than 45 points. So the box is shut when the page opens, and a tap opens it. With the sound off it is open from the start
const cover = { on: false, t: -1, down: null, go: null };   // t: for how many seconds it has been opening
function shut() { if (!loud || !ready) return say(HINT()); cover.on = true; mode = 'shut'; say('Tocca per aprire'); }
function openBox() {
  if (mode !== 'shut') return; mode = 'rest'; say(HINT());
  cover.go = () => {   // it waits a moment for the phone to wake its loudspeaker, so that the lid is heard from the start
    if (cover.t >= 0) return; cover.t = 0; cover.go = null; if (calm.matches) cover.on = false; sfx('unlatch'); sfx('creak', 1, 0.85); sfx('rumble', 0.8, 0.9); wake(); };
  if (alive() || !loud) cover.go(); else setTimeout(() => cover.go?.(), 450);
  setTimeout(() => { heed(); if (loud && !alive() && !asked && mode === 'rest') hintFor('Tocca per il suono', 3200); }, 1100);   // it was opened with a swipe
}
function slide(dt) { if (cover.t < 0) return; const was = cover.t; cover.t += dt; if (was < 0.86 && cover.t >= 0.86) sfx('knock', 26, true); if (cover.t > 1.15) { cover.on = false; cover.t = -1; } }
function leaves() {   // its 2 halves: boards with an iron band, and a d20 of iron over the gap. They slide under the rim
  const [hx, hy] = half, U = Math.min(hx, hy) * 0.42, S = 0.55 * U, t = cover.t, y = t < 0 ? 0 : 2.5 * ease(0, 0.05, t) + (hy + S) * (0.10 * ease(0.16, 0.34, t) + 0.90 * ease(0.26, 0.90, t) ** 1.25), X = mid[0], Y = mid[1];
  for (const side of [1, -1]) { const s = Math.min(S, 2 * y), a = side * (y - s), b = side * hy, len = hy - y; if (len > -s) epic.quads.push([X - hx, Y - a, X + hx, Y - a, X - hx, Y - b, X + hx, Y - b, -hx, -s, hx, -s, -hx, len, hx, len, 1, 1, 1, 1, 14.25, side, U, 0]); } }   // s: the shadow that each throws into the gap
for (const [where, kind] of [[canvas, 'pointerup'], [plate, 'pointerup'], [canvas, 'keydown']]) where.addEventListener(kind, e => { if (mode !== 'shut' || kind === 'keydown' && e.key !== ' ' && e.key !== 'Enter') return; unlock(); openBox(); });
