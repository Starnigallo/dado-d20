// Is the die fair? Many throws one after the other, as on the phone: each starts from the number that lay on top, lifted and flicked at any speed
// node src/tests/fair.mjs [throws]
import fs from 'node:fs';
const code = fs.readFileSync(new URL('../page/physics.js', import.meta.url), 'utf8'), { move, toss, anyTurn, topOf, H } = new Function(code + '; return { move, toss, anyTurn, topOf, H };')();
const N = +(process.argv[2] || 14000), a = 186, b = 385, r = 85.6, counts = Array(21).fill(0); let same = 0, prev = 0, long = 0, out = 0;
const d = { r, p: [0, 0, r * H], v: [0, 0, 0], w: [0, 0, 0], q: anyTurn(), still: 0 };
for (let i = 0; i < N; i++) {
  d.p[2] = r * (0.9 + Math.random() * 1.2); const way = Math.random() * 2 * Math.PI, s = 160 + Math.random() ** 2 * 4200; toss(d, Math.cos(way) * s, Math.sin(way) * s);
  let t = 0; while (t < 10 && d.still < 0.12) { move(d, 1 / 480, a, b); t += 1 / 480; if (Math.abs(d.p[0]) > a || Math.abs(d.p[1]) > b) out++; } if (t >= 10) long++;
  const { n } = topOf(d); counts[n]++; if (n === prev) same++; prev = n; d.v = [0, 0, 0]; d.w = [0, 0, 0]; d.p[2] = r * H; d.still = 0;
}
const e = N / 20, chi = counts.slice(1).reduce((x, c) => x + (c - e) ** 2 / e, 0);
console.log(`${N} throws: ${counts.slice(1).map((c, i) => `${i + 1}:${c}`).join(' ')}`);
console.log(`chi squared ${chi.toFixed(1)} (a fair die stays under 30.1 in 95 of 100 tries), the same number again ${(same / N * 100).toFixed(1)}% (5% by chance), never stopped ${long}, out of the box ${out}`);
