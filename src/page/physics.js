// THE DICE AS BODIES. Lengths are CSS pixels, z is up from the floor of the box. r is the distance from the middle of a die to its farthest corner
const PHI = (1 + Math.sqrt(5)) / 2;
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2], cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const add = (a, b, k = 1) => [a[0] + b[0] * k, a[1] + b[1] * k, a[2] + b[2] * k], unit = a => { const l = Math.hypot(...a) || 1; return a.map(x => x / l); };
const turns = v => [0, 1, 2].map(k => [0, 1, 2].map(i => v[(i + 3 - k) % 3])), signs = v => v.reduce((all, x, i) => all.flatMap(w => x ? [w, w.map((y, j) => j === i ? -y : y)] : [w]), [v]);
// A kind of die: its corners V, and for each of its numbers the face on which it stands (N), what points up when it is thrown (TOP), and which way it is read (RIGHT, UP). FAR: from the middle to each face when r is 1, H: to the one on which it lies, I: how hard it is to turn
function shape(n, points, normals, { up, size, mark }) {
  const far = Math.max(...points.map(p => Math.hypot(...p))), V = points.map(p => p.map(x => x / far)), N = normals.map(unit), FAR = N.map(m => Math.max(...V.map(v => dot(v, m)))), H = FAR[0], on = N.map((m, k) => V.map((v, i) => i).filter(i => dot(V[i], m) > FAR[k] - 1e-6));
  const FACES = on.map((list, i) => { const x = unit(add(V[list[0]], N[i], -dot(V[list[0]], N[i]))), y = cross(N[i], x); return list.map(k => [Math.atan2(dot(V[k], y), dot(V[k], x)), k]).sort((a, b) => a[0] - b[0]).map(p => p[1]); });
  let vol = 0, sum = 0; for (const f of FACES) for (let i = 1; i + 1 < f.length; i++) { const [a, b, c] = [V[f[0]], V[f[i]], V[f[i + 1]]], v = Math.abs(dot(a, cross(b, c))) / 6; vol += v; sum += v / 10 * (dot(a, a) + dot(b, b) + dot(c, c) + dot(a, b) + dot(b, c) + dot(c, a)); }
  const EDGES = []; for (const f of FACES) f.forEach((a, i) => { const b = f[(i + 1) % f.length], d = unit(add(V[b], V[a], -1)); if (!EDGES.some(e => Math.abs(dot(e, d)) > 1 - 1e-6)) EDGES.push(d); });
  const UP = N.map((m, i) => { const p = up(i, V, FACES[i], m); return unit(add(p, m, -dot(p, m))); });
  return { n, V, N, FAR, H, I: sum / vol * 2 / 3, FACES, EDGES, UP, RIGHT: UP.map((u, i) => cross(u, N[i])), TOP: N, open: false, size, mark, low: FACES.map((f, i) => f.reduce((s, k) => s + dot(V[k], UP[i]), 0) / f.length) }; }
const sevens = list => { const out = []; for (const m of list) if (!out.some(o => dot(unit(o), unit(m)) < -1 + 1e-6)) out.push(m); return [...out, ...out.map(m => m.map(x => -x)).reverse()]; };   // opposite numbers add up to the same: number n and the last but n
const D20 = (() => {   // its numbers stand as on a real one. The 3 corners of each from 1 to 20, the one over the number first
  const V = [0, 1, 2].flatMap(k => [[0, 1, PHI], [0, 1, -PHI], [0, -1, PHI], [0, -1, -PHI]].map(v => [0, 1, 2].map(i => v[(i + 3 - k) % 3])));
  const F = '137 052 186 2b9 57b 496 17a 048 369 08a 39b 0a5 3b7 294 5a7 468 1a8 25b 163 024'.split(' ').map(f => [...f].map(c => parseInt(c, 12))); return shape(20, V, F.map(f => f.reduce((s, i) => add(s, V[i]), [0, 0, 0])), { up: (i, V) => V[F[i][0]], size: 1, mark: 0.302 }); })();
const pole = [0, 0, 1], zig = (1 - Math.cos(Math.PI / 5)) / (1 + Math.cos(Math.PI / 5)), ring = k => [Math.cos(k * Math.PI / 5), Math.sin(k * Math.PI / 5), zig * (k % 2 ? -1 : 1)], kite = k => { const a = ring(k), b = ring(k + 1), c = ring(k + 2); const n = unit(cross(add(c, a, -1), add(b, pole, -1))); return dot(n, a) < 0 ? n.map(x => -x) : n; };
const KINDS = {
  3: (() => {   // a crystal with 3 sides and 2 points. On its points it cannot stand, so it comes to lie on a side. Then a blunt edge is on top, and its number counts. Faces: 3 sides, the 3 edges opposite them, and 3 at each point
    const a = 0.40, b = 0.49, L = 0.50, w = (2 * a - b) / Math.sqrt(3), tip = 1 - b / 2 / a * (1 - L), way = k => [Math.cos(k * 2 * Math.PI / 3), Math.sin(k * 2 * Math.PI / 3), 0], three = [0, 1, 2], points = [[0, 0, 1], [0, 0, -1]];
    for (const k of three) { const u = way(k), t = [-u[1], u[0], 0]; for (const z of [1, -1]) { points.push([u[0] * b, u[1] * b, z * tip]); for (const s of [w, -w]) points.push([u[0] * b + t[0] * s, u[1] * b + t[1] * s, z * L]); } }
    const s = shape(3, points, [...three.map(k => way(k).map(x => -x)), ...three.map(way), ...[1, -1].flatMap(z => three.map(k => [...way(k).slice(0, 2).map(x => -x * (1 - L)), z * a]))], { up: (i, V, f, m) => Math.abs(m[2]) < 0.1 ? [0, 0, 1] : [0, 0, m[2]], size: 1.08, mark: 0.40 }); return { ...s, open: true, first: 3, TOP: s.N.slice(3, 6) }; })(),   // first: the face with its 1
  4: (() => {   // each face has 3 numbers. The one that counts is read at the corner on top
    const s = shape(4, [[1, 1, 1], [-1, -1, 1], [-1, 1, -1], [1, -1, -1]], [[-1, -1, -1], [1, 1, -1], [1, -1, 1], [-1, 1, 1]], { up: (i, V) => V[(i + 1) % 4], size: 1.10, mark: 0.40 }); return { ...s, open: true, TOP: s.V }; })(),
  6: shape(6, signs([1, 1, 1]), [[0, 0, 1], [0, 1, 0], [1, 0, 0], [-1, 0, 0], [0, -1, 0], [0, 0, -1]], { up: (i, V, f, m) => m[1] ? [0, 0, 1] : [0, 1, 0], size: 0.95, mark: 0.60 }),
  8: shape(8, turns([1, 0, 0]).flatMap(signs), sevens([[1, 1, 1], [-1, -1, 1], [1, -1, -1], [-1, 1, -1]]), { up: (i, V, f) => V[f[0]], size: 1, mark: 0.42 }),
  10: shape(10, [pole, [0, 0, -1], ...Array.from({ length: 10 }, (_, k) => ring(k))], (() => { const top = [0, 2, 4, 6, 8].map(kite), half = top.map((m, i) => i % 2 ? m.map(x => -x) : m); return [...half, ...half.map(m => m.map(x => -x)).reverse()]; })(), { up: (i, V, f, m) => m[2] > 0 ? pole : [0, 0, -1], size: 1.02, mark: 0.35 }),
  12: shape(12, [...signs([1, 1, 1]), ...turns([0, 1 / PHI, PHI]).flatMap(signs)], (() => { const all = turns([0, PHI, 1]).flatMap(signs); return sevens([0, 5, 8, 2, 9, 7, 4, 1, 3, 6, 10, 11].map(i => all[i])); })(), { up: (i, V, f) => V[f[0]], size: 0.98, mark: 0.42 }),
  20: D20,
  100: { ...shape(100, [...signs([1, 1, 1]), ...turns([2, 0, 0]).flatMap(signs)], sevens(turns([1, 1, 0]).flatMap(signs)), { up: (i, V, f) => V[f.reduce((a, b) => Math.hypot(...V[b]) > Math.hypot(...V[a]) ? b : a)], size: 1.06, mark: 0.62 }), hyper: true } };   // the shadow of a cube of 4 dimensions. Its number does not stand on a face: see hyper.glsl
const H = D20.H, NORMALS = D20.N, UP = D20.UP, RIGHT = D20.RIGHT;   // the scenes of a 20 and of a 1 are played by a d20
const turned = q => {   // the matrix of a quaternion
  const [x, y, z, w] = q; return [1 - 2 * (y * y + z * z), 2 * (x * y + z * w), 2 * (x * z - y * w), 2 * (x * y - z * w), 1 - 2 * (x * x + z * z), 2 * (y * z + x * w), 2 * (x * z + y * w), 2 * (y * z - x * w), 1 - 2 * (x * x + y * y)]; };
const times = (m, v) => [m[0] * v[0] + m[3] * v[1] + m[6] * v[2], m[1] * v[0] + m[4] * v[1] + m[7] * v[2], m[2] * v[0] + m[5] * v[1] + m[8] * v[2]], into = (m, v) => [m[0] * v[0] + m[1] * v[1] + m[2] * v[2], m[3] * v[0] + m[4] * v[1] + m[5] * v[2], m[6] * v[0] + m[7] * v[1] + m[8] * v[2]];
const spin = (q, w, h) => { const [x, y, z, s] = q, [a, b, c] = w.map(k => k * h / 2), n = [x + a * s + b * z - c * y, y + b * s + c * x - a * z, z + c * s + a * y - b * x, s - a * x - b * y - c * z], l = Math.hypot(...n); return n.map(k => k / l); };
const anyTurn = (rnd = Math.random) => { const [a, b, c] = [rnd(), rnd() * 2 * Math.PI, rnd() * 2 * Math.PI], s = Math.sqrt(1 - a), t = Math.sqrt(a); return [s * Math.sin(b), s * Math.cos(b), t * Math.sin(c), t * Math.cos(c)]; };
const topOf = d => { const m = turned(d.q); let best = 0, high = -2; d.kind.TOP.forEach((n, i) => { const z = m[2] * n[0] + m[5] * n[1] + m[8] * n[2]; if (z > high) { high = z; best = i; } }); return { n: best + 1, high }; };   // the number that is thrown, and how flat the die lies: 1 is flat
const newDie = (n, r) => ({ kind: KINDS[n], r, p: [0, 0, r * KINDS[n].H], v: [0, 0, 0], w: [0, 0, 0], q: [0, 0, 0, 1], still: 0 });

const WOOD = { pull: 84, bounce: 0.5, wall: 0.55, grip: 0.42, side: 0.12, drag: 0.55, quiet: 1.15, dice: 0.45, rub: 0.12 };   // pull: gravity in r per second squared. dice, rub: how 2 dice bounce off and rub each other
// where 2 dice touch: the way from a to b along which they overlap least, how much, and the places. Nothing if there is a gap between them
function meet(a, b, ma, mb) {
  const c = add(b.p, a.p, -1), reach = a.r + b.r; if (dot(c, c) >= reach * reach) return null;
  const A = a.kind.V.map(v => times(ma, v).map(x => x * a.r)), B = b.kind.V.map(v => times(mb, v).map(x => x * b.r)), ea = a.kind.EDGES.map(e => times(ma, e)), eb = b.kind.EDGES.map(e => times(mb, e)); let least = 1e9, way = null;
  const over = (x, bias = 1) => { const l = Math.hypot(...x); if (l < 1e-4) return true; let n = x.map(v => v / l); if (dot(n, c) < 0) n = n.map(v => -v); let hi = -1e9, lo = 1e9; for (const v of A) hi = Math.max(hi, dot(v, n)); for (const v of B) lo = Math.min(lo, dot(v, n)); const deep = hi - lo - dot(c, n); if (deep <= 0) return false; if (deep * bias < least) { least = deep * bias; way = n; } return true; };
  for (const n of a.kind.N) if (!over(times(ma, n))) return null; for (const n of b.kind.N) if (!over(times(mb, n))) return null; for (const x of ea) for (const y of eb) if (!over(cross(x, y), 1.05)) return null;
  const inside = (d, m, p, eps) => { const q = into(m, add(p, d.p, -1)); return d.kind.N.every((n, i) => dot(n, q) < d.r * d.kind.FAR[i] + eps); }, eps = Math.max(least * 0.6, 0.25), at = [];
  for (const v of B) { const p = add(v, b.p); if (inside(a, ma, p, eps)) at.push(p); } for (const v of A) { const p = add(v, a.p); if (inside(b, mb, p, eps)) at.push(p); }
  if (!at.length) {   // an edge over an edge: where they come closest
    const ends = (all, s) => all.map(v => [dot(v, way) * s, v]).sort((x, y) => y[0] - x[0]).slice(0, 2).map(x => x[1]), [a1, a2] = ends(A, 1).map(v => add(v, a.p)), [b1, b2] = ends(B, -1).map(v => add(v, b.p)), u = add(a2, a1, -1), v = add(b2, b1, -1), w = add(a1, b1, -1), uu = dot(u, u), vv = dot(v, v), uv = dot(u, v), k = uu * vv - uv * uv, s = k > 1e-6 ? Math.min(Math.max((uv * dot(v, w) - vv * dot(u, w)) / k, 0), 1) : 0.5, t = Math.min(Math.max((uv * s + dot(v, w)) / (vv || 1), 0), 1); at.push(add(add(a1, u, s), add(b1, v, t)).map(x => x / 2)); }
  return { n: way, deep: least, at };
}
// 1 step of h seconds in a box of half width a and half depth b. Each corner that touches gets an impulse. hit(strength, isWall, die) tells of a knock, click(strength) of a die that strikes the other. held: the dice hang in the hand, and only strike each other
function move(dice, h, a, b, hit, click, held = false) {
  const touch = [], now = dice.map(d => turned(d.q));
  if (!held) dice.forEach((d, k) => {
    const r = d.r, g = WOOD.pull * r, m = now[k]; d.v[2] -= g * h; d.low = 0; d.floor = 0; d.sx = d.sy = 0;
    for (const corner of d.kind.V) {
      const p = times(m, corner).map(x => x * r), x = d.p[0] + p[0], y = d.p[1] + p[1], z = d.p[2] + p[2];
      if (z < 0.05) { touch.push({ d, p, n: [0, 0, 1], e: WOOD.bounce, rub: WOOD.grip }); d.low = Math.max(d.low, -z); d.floor++; }
      if (x > a) { touch.push({ d, p, n: [-1, 0, 0], e: WOOD.wall, rub: WOOD.side }); d.sx = Math.min(d.sx, a - x); } else if (x < -a) { touch.push({ d, p, n: [1, 0, 0], e: WOOD.wall, rub: WOOD.side }); d.sx = Math.max(d.sx, -a - x); }
      if (y > b) { touch.push({ d, p, n: [0, -1, 0], e: WOOD.wall, rub: WOOD.side }); d.sy = Math.min(d.sy, b - y); } else if (y < -b) { touch.push({ d, p, n: [0, 1, 0], e: WOOD.wall, rub: WOOD.side }); d.sy = Math.max(d.sy, -b - y); }
    } });
  const both = dice.length > 1 ? meet(dice[0], dice[1], now[0], now[1]) : null; if (both) for (const p of both.at) touch.push({ d: dice[1], o: dice[0], p: add(p, dice[1].p, -1), q: add(p, dice[0].p, -1), n: both.n, e: WOOD.dice, rub: WOOD.rub });
  const heavy = d => (d.r / dice[0].r) ** 3, speed = c => { const v = add(c.d.v, cross(c.d.w, c.p)); return c.o ? add(v, add(c.o.v, cross(c.o.w, c.q)), -1) : v; };   // how fast the 2 things that touch move apart
  const push = (c, j) => { const m = heavy(c.d), I = c.d.kind.I * c.d.r * c.d.r; c.d.v = add(c.d.v, j, 1 / m); c.d.w = add(c.d.w, cross(c.p, j), 1 / I / m); if (c.o) { const M = heavy(c.o), J = c.o.kind.I * c.o.r * c.o.r; c.o.v = add(c.o.v, j, -1 / M); c.o.w = add(c.o.w, cross(c.q, j), -1 / J / M); } };
  const yields = (c, n) => { const part = (d, p) => { const arm = cross(p, n); return (1 + dot(arm, arm) / (d.kind.I * d.r * d.r)) / heavy(d); }; return 1 / (part(c.d, c.p) + (c.o ? part(c.o, c.q) : 0)); };
  let struck = 0;
  for (const c of touch) {
    const r = c.d.r, at = dot(speed(c), c.n); c.k = yields(c, c.n); c.j = 0; c.f = [0, 0, 0]; c.goal = at < -WOOD.pull * r * h * 2.5 - r * 0.9 ? -c.e * at : 0;
    if (at < -r * 0.9) { if (c.o) struck = Math.max(struck, -at / r); else if (hit) hit(-at / r, c.n[2] === 0, c.d); }
  }
  if (struck && click) click(struck);
  for (let i = 0; i < 10 && touch.length; i++) for (const c of touch) {
    const s = dot(speed(c), c.n), j = Math.max(c.j + (c.goal - s) * c.k, 0), dj = j - c.j; c.j = j; push(c, c.n.map(x => x * dj));
    const u = speed(c), t = add(u, c.n, -dot(u, c.n)), slip = Math.hypot(...t); if (slip < 1e-6) continue;
    const way = t.map(x => x / slip); let f = add(c.f, way, -slip * yields(c, way)); const size = Math.hypot(...f), most = c.rub * c.j; if (size > most) f = f.map(x => x * most / size);
    const df = add(f, c.f, -1); c.f = f; push(c, df);
  }
  if (both && both.deep > 0.2) { const k = Math.min(both.deep - 0.2, 6) * 0.35, m = heavy(dice[0]) / (heavy(dice[0]) + heavy(dice[1])); dice[1].p = add(dice[1].p, both.n, k * m); dice[0].p = add(dice[0].p, both.n, -k * (1 - m)); }
  if (held) return;
  dice.forEach((d, k) => {
    const r = d.r, m = now[k]; if (d.floor) { const slow = Math.hypot(...d.w) < 5 ? WOOD.quiet * 2 : WOOD.quiet, k = Math.exp(-slow * h); d.w = d.w.map(x => x * k); const l = Math.exp(-WOOD.drag * h); d.v[0] *= l; d.v[1] *= l; }
    d.p = [d.p[0] + d.v[0] * h + d.sx * 0.6, d.p[1] + d.v[1] * h + d.sy * 0.6, d.p[2] + d.v[2] * h + Math.max(0, d.low - 0.2) * 0.5]; d.q = spin(d.q, d.w, h);
    d.still = Math.hypot(...d.v) < r * 0.16 && Math.hypot(...d.w) < 0.35 ? (d.still || 0) + h : 0;
    // leaning on a wall, on an edge or on the other die: a small push, so that it always ends flat on the wood
    const high = topOf(d).high, up = d.p[2] > r * d.kind.H * 1.06, crawls = Math.hypot(...d.v) < r && Math.hypot(...d.w) < 1.5; d.stuck = crawls && (high < 0.9995 || up) ? (d.stuck || 0) + h : 0;
    if ((d.still > 0.1 && (high < 0.9995 || up)) || d.stuck > 0.6) { const o = dice[1 - k], away = [-Math.sign(d.p[0]) * (Math.abs(d.p[0]) > a - r * 1.05), -Math.sign(d.p[1]) * (Math.abs(d.p[1]) > b - r * 1.05)]; if (o) { const gap = [d.p[0] - o.p[0], d.p[1] - o.p[1]], l = Math.hypot(...gap); if (l < (r + o.r) * 1.05) { const x = l > 1 ? gap : [Math.random() - 0.5, Math.random() - 0.5], n = Math.hypot(...x); away[0] += x[0] / n * 1.6; away[1] += x[1] / n * 1.6; } }
      const more = d.tries = (d.tries || 0) + 1, hard = 0.5 + more * 0.5;   // each push is harder than the one before
      d.v = add(d.v, [away[0] * r * 1.6 * hard, away[1] * r * 1.6 * hard, more > 2 ? r * 1.8 * Math.min(more, 6) : 0]); d.w = add(d.w, [(Math.random() - 0.5) * 4 * hard, (Math.random() - 0.5) * 4 * hard, 0]); d.still = 0; d.stuck = 0; } });
}
// a throw: the speed of the finger, kept between a soft one and a hard one, and a spin that nobody can aim
function toss(d, vx, vy, rnd = Math.random) {
  const speed = Math.hypot(vx, vy), most = d.r * 46, least = d.r * 20, k = Math.min(Math.max(speed * 1.15, least), most) / (speed || 1);
  d.v = [vx * k, vy * k, d.r * ((d.kind.n < 10 ? 7 : 2) + 5 * rnd())];   // those with few faces hardly roll: they are thrown higher
  const roll = 0.55 + 0.5 * rnd(), any = () => (rnd() + rnd() - 1) * 30;
  d.w = [-d.v[1] / d.r * roll + any(), d.v[0] / d.r * roll + any(), any()]; d.still = 0; d.stuck = 0; d.tries = 0;
}
