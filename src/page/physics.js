// THE DIE AS A BODY. Lengths are CSS pixels, z is up from the floor of the box. r is the distance from the middle to a corner.
const PHI = (1 + Math.sqrt(5)) / 2, LEN = Math.hypot(1, PHI), H = 0.7946544722917662;   // H: from the middle to a face, when r is 1
const V = [0, 1, 2].flatMap(k => [[0, 1, PHI], [0, 1, -PHI], [0, -1, PHI], [0, -1, -PHI]].map(v => [0, 1, 2].map(i => v[(i + 3 - k) % 3] / LEN)));
// the 3 corners of each number from 1 to 20, the one over the number first. Opposite numbers add up to 21, as on a real d20
const FACES = '137 052 186 2b9 57b 496 17a 048 369 08a 39b 0a5 3b7 294 5a7 468 1a8 25b 163 024'.split(' ').map(f => [...f].map(c => parseInt(c, 12)));
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2], cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const add = (a, b, k = 1) => [a[0] + b[0] * k, a[1] + b[1] * k, a[2] + b[2] * k], unit = a => { const l = Math.hypot(...a) || 1; return a.map(x => x / l); };
const NORMALS = FACES.map(f => unit(f.reduce((s, i) => add(s, V[i]), [0, 0, 0])));
const turned = (q, b) => {   // the matrix of a quaternion, or of one that is turned a little more by b
  const [x, y, z, w] = q; return [1 - 2 * (y * y + z * z), 2 * (x * y + z * w), 2 * (x * z - y * w), 2 * (x * y - z * w), 1 - 2 * (x * x + z * z), 2 * (y * z + x * w), 2 * (x * z + y * w), 2 * (y * z - x * w), 1 - 2 * (x * x + y * y)]; };
const times = (m, v) => [m[0] * v[0] + m[3] * v[1] + m[6] * v[2], m[1] * v[0] + m[4] * v[1] + m[7] * v[2], m[2] * v[0] + m[5] * v[1] + m[8] * v[2]];
const spin = (q, w, h) => { const [x, y, z, s] = q, [a, b, c] = w.map(k => k * h / 2), n = [x + a * s + b * z - c * y, y + b * s + c * x - a * z, z + c * s + a * y - b * x, s - a * x - b * y - c * z], l = Math.hypot(...n); return n.map(k => k / l); };
const anyTurn = (rnd = Math.random) => { const [a, b, c] = [rnd(), rnd() * 2 * Math.PI, rnd() * 2 * Math.PI], s = Math.sqrt(1 - a), t = Math.sqrt(a); return [s * Math.sin(b), s * Math.cos(b), t * Math.sin(c), t * Math.cos(c)]; };
const topOf = d => { const m = turned(d.q); let best = 0, high = -2; NORMALS.forEach((n, i) => { const z = m[2] * n[0] + m[5] * n[1] + m[8] * n[2]; if (z > high) { high = z; best = i; } }); return { n: best + 1, high }; };

const WOOD = { pull: 84, bounce: 0.5, wall: 0.55, grip: 0.42, side: 0.12, drag: 0.55, quiet: 1.15 };   // pull: gravity in r per second squared
// 1 step of h seconds in a box of half width a and half depth b. Each corner that touches gets an impulse. hit(strength, isWall) tells of a knock
function move(d, h, a, b, hit) {
  const r = d.r, I = 0.28944 * r * r, g = WOOD.pull * r;
  d.v[2] -= g * h;
  const m = turned(d.q), touch = [];
  let low = 0, floor = 0, sx = 0, sy = 0;
  for (const corner of V) {
    const p = times(m, corner).map(x => x * r), x = d.p[0] + p[0], y = d.p[1] + p[1], z = d.p[2] + p[2];
    if (z < 0.05) { touch.push({ p, n: [0, 0, 1], e: WOOD.bounce }); low = Math.max(low, -z); floor++; }
    if (x > a) { touch.push({ p, n: [-1, 0, 0], e: WOOD.wall }); sx = Math.min(sx, a - x); } else if (x < -a) { touch.push({ p, n: [1, 0, 0], e: WOOD.wall }); sx = Math.max(sx, -a - x); }
    if (y > b) { touch.push({ p, n: [0, -1, 0], e: WOOD.wall }); sy = Math.min(sy, b - y); } else if (y < -b) { touch.push({ p, n: [0, 1, 0], e: WOOD.wall }); sy = Math.max(sy, -b - y); }
  }
  for (const c of touch) {
    const at = dot(add(d.v, cross(d.w, c.p)), c.n), arm = cross(c.p, c.n);
    c.k = 1 / (1 + dot(arm, arm) / I); c.j = 0; c.f = [0, 0, 0];
    c.goal = at < -g * h * 2.5 - r * 0.9 ? -c.e * at : 0;
    if (at < -r * 0.9 && hit) hit(-at / r, c.n[2] === 0);
  }
  for (let i = 0; i < 10 && touch.length; i++) for (const c of touch) {
    let u = add(d.v, cross(d.w, c.p)), s = dot(u, c.n);
    const j = Math.max(c.j + (c.goal - s) * c.k, 0), dj = j - c.j; c.j = j;
    d.v = add(d.v, c.n, dj); d.w = add(d.w, cross(c.p, c.n), dj / I);
    u = add(d.v, cross(d.w, c.p)); const t = add(u, c.n, -dot(u, c.n)), speed = Math.hypot(...t);
    if (speed < 1e-6) continue;
    const way = t.map(x => x / speed), arm = cross(c.p, way), k = 1 / (1 + dot(arm, arm) / I);
    let f = add(c.f, way, -speed * k); const size = Math.hypot(...f), most = (c.n[2] ? WOOD.grip : WOOD.side) * c.j;
    if (size > most) f = f.map(x => x * most / size);
    const df = add(f, c.f, -1); c.f = f;
    d.v = add(d.v, df); d.w = add(d.w, cross(c.p, df), 1 / I);
  }
  if (floor) { const slow = Math.hypot(...d.w) < 5 ? WOOD.quiet * 2 : WOOD.quiet, k = Math.exp(-slow * h); d.w = d.w.map(x => x * k); const l = Math.exp(-WOOD.drag * h); d.v[0] *= l; d.v[1] *= l; }
  d.p = [d.p[0] + d.v[0] * h + sx * 0.6, d.p[1] + d.v[1] * h + sy * 0.6, d.p[2] + d.v[2] * h + Math.max(0, low - 0.2) * 0.5];
  d.q = spin(d.q, d.w, h);
  d.still = Math.hypot(...d.v) < r * 0.16 && Math.hypot(...d.w) < 0.35 ? (d.still || 0) + h : 0;
  // leaning on a wall, or on an edge: a small push, so that it always ends flat
  if (d.still > 0.1 && topOf(d).high < 0.9995) { const away = [-Math.sign(d.p[0]) * (Math.abs(d.p[0]) > a - r * 1.05), -Math.sign(d.p[1]) * (Math.abs(d.p[1]) > b - r * 1.05)]; d.v = add(d.v, [away[0] * r * 1.6, away[1] * r * 1.6, 0]); d.w = add(d.w, [(Math.random() - 0.5) * 4, (Math.random() - 0.5) * 4, 0]); d.still = 0; }
}
// a throw: the speed of the finger, kept between a soft one and a hard one, and a spin that nobody can aim
function toss(d, vx, vy, rnd = Math.random) {
  const speed = Math.hypot(vx, vy), most = d.r * 46, least = d.r * 20, k = Math.min(Math.max(speed * 1.15, least), most) / (speed || 1);
  d.v = [vx * k, vy * k, d.r * (2 + 5 * rnd())];
  const roll = 0.55 + 0.5 * rnd(), any = () => (rnd() + rnd() - 1) * 30;
  d.w = [-d.v[1] / d.r * roll + any(), d.v[0] / d.r * roll + any(), any()]; d.still = 0;
}
