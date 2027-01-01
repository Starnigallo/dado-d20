// Are the dice fair? Many throws one after the other, as on the phone: each starts from the number that lay on top, lifted and flicked at any speed
// node src/tests/fair.mjs [throws]              each kind on its own
// node src/tests/fair.mjs [throws] 6+6 20+4     2 dice together
import fs from 'node:fs';
const code = fs.readFileSync(new URL('../page/physics.js', import.meta.url), 'utf8'), { move, toss, anyTurn, topOf, newDie, KINDS } = new Function(code + '; return { move, toss, anyTurn, topOf, newDie, KINDS };')();
const N = +(process.argv[2] || 6000), sets = process.argv.length > 3 ? process.argv.slice(3).map(s => s.split('+').map(Number)) : Object.keys(KINDS).map(k => [+k]), a = 186, b = 385, base = 85.6; let bad = 0;
const MOST = { 3: 9.2, 4: 11.3, 6: 15.1, 8: 18.5, 10: 21.7, 12: 24.7, 20: 36.2, 100: 24.7 };   // of a d100 the 12 faces are counted: its number is drawn when it lies still. chi squared: a fair die stays under it in 99 of 100 tries
for (const kinds of sets) {
  const dice = kinds.map(n => { const d = newDie(n, base * KINDS[n].size * (kinds.length > 1 ? 0.8 : 1)); d.q = anyTurn(); return d; }), counts = kinds.map(n => Array(KINDS[n].TOP.length + 1).fill(0)), times = []; let same = 0, prev = 0, long = 0, out = 0, sunk = 0, clicks = 0, both = 0;
  for (let i = 0; i < N; i++) {
    const way = Math.random() * 2 * Math.PI, s = 160 + Math.random() ** 2 * 4200; dice.forEach((d, k) => { if (kinds.length > 1) { d.p[0] = (k ? 1 : -1) * d.r * 1.06; d.p[1] = 0; } d.p[2] = d.r * (0.9 + Math.random() * 1.2); toss(d, Math.cos(way) * s, Math.sin(way) * s); });
    let t = 0, hit = false; while (t < 12 && !dice.every(d => d.still >= 0.12)) { move(dice, 1 / 480, a, b, null, () => { hit = true; }); t += 1 / 480; for (const d of dice) { if (Math.abs(d.p[0]) > a || Math.abs(d.p[1]) > b) out++; if (d.p[2] < d.r * d.kind.H * 0.8) sunk++; if (!Number.isFinite(d.p[0])) throw new Error('lost'); } }
    if (t >= 12) long++; if (hit) clicks++; times.push(t); const got = dice.map(d => topOf(d)); got.forEach((g, k) => { counts[k][g.n]++; if (g.high < 0.99 || dice[k].p[2] > dice[k].r * dice[k].kind.H * 1.1) both++; }); if (got[0].n === prev) same++; prev = got[0].n; for (const d of dice) { d.v = [0, 0, 0]; d.w = [0, 0, 0]; d.p[2] = d.r * d.kind.H; d.still = 0; }
  }
  times.sort((x, y) => x - y); kinds.forEach((n, k) => { const e = N / KINDS[n].TOP.length, chi = counts[k].slice(1).reduce((x, c) => x + (c - e) ** 2 / e, 0), ok = chi < MOST[n] && !out && !both && long < N / 500; bad += !ok; console.log(`${ok ? 'ok   ' : 'FAIL '} d${n}${kinds.length > 1 ? ` of ${kinds.join('+')}` : ''}: ${N} throws, chi squared ${chi.toFixed(1)} (under ${MOST[n]}), ${counts[k].slice(1).join(' ')}`); });
  console.log(`      the same again ${(same / N * 100).toFixed(1)}% (${(100 / KINDS[kinds[0]].TOP.length).toFixed(1)}% by chance), it takes ${times[N >> 1].toFixed(1)} s, at most ${times.at(-1).toFixed(1)}. Never stopped ${long}, out of the box ${out}, not flat ${both}, sunk ${sunk}${kinds.length > 1 ? `, they struck each other in ${(clicks / N * 100).toFixed(0)}%` : ''}`);
}
process.exit(bad ? 1 : 0);
