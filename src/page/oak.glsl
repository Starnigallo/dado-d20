#version 300 es
precision highp float;
// The oak of the box, drawn once for each size of the screen: its color (as a square root), with the light on its pores, and how smooth it is
out vec4 O;
uniform vec2 uSize, uMid, uHalf;   // as in the other drawing
uniform float uPx, uDist, uDeep, uA;

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + 1.), f.x), f.y); }
float fbm(vec2 p) { float s = 0., a = .5; for (int i = 0; i < 4; i++) { s += a * noise(p); p = mat2(1.6, 1.2, -1.2, 1.6) * p + 7.3; a *= .5; } return s; }

// the vessels of the wood: short dark dashes along the board. cell: the room of 1 dash, thick: half its width
float vessels(vec2 g, vec2 cell, float thick, float seed, float fill, float aa) {
  float row = floor(g.y / cell.y), x = g.x / cell.x + hash(vec2(row, seed)) * 17.3, i = floor(x); vec2 h = vec2(hash(vec2(i + seed * 3.1, row)), hash(vec2(i - 31.7, row + seed)));
  float off = abs(g.y - (row + mix(.32, .68, h.y)) * cell.y), end = abs(fract(x) - .5) - mix(.16, .47, h.y * h.y);
  return step(h.x, fill) * smoothstep(thick + aa, thick - aa, off) * smoothstep(.05, -.05, end);
}
// a board, sawn from a log whose heart lies under it. g: along it and across it
vec4 oak(vec2 g, float id, float aa) {
  vec3 k = vec3(hash(vec2(id, 1.7)), hash(vec2(id, 5.3)), hash(vec2(id, 9.1))); float way = k.z > .5 ? 1. : -1.;
  float y = g.y + (noise(vec2(g.x * .0042 + k.x * 40., id)) - .5) * 26. + (noise(vec2(g.x * .019, id + g.y * .015)) - .5) * 3.5;   // its fibers wander a little
  float bow = (fbm(vec2(g.x * .0042, y * .017) + id * 3.1) - .47) * 17. + (noise(vec2(g.x * .034, y * .11) + id) - .5) * 1.7;
  float high = 44. + 62. * k.y + way * g.x * mix(.050, .092, k.x) + (noise(vec2(g.x * .0046 + k.y * 40., id + 9.)) - .5) * 30.;
  float R = (length(vec2(y - (k.x - .5) * 84., high)) + bow) / 9.4;
  R += .30 * sin(R * .83 + id) + .16 * sin(R * 2.1 + id * 2.);   // no ring is as wide as the next
  float ring = floor(R), t = fract(R), h = hash(vec2(ring, id)), soft = clamp(fwidth(R) * 1.2, .03, .5);
  float early = smoothstep(0., .06 + soft, t) * (1. - smoothstep(.14, .30 + .28 * h, t)) * mix(.50, 1., h), late = smoothstep(.40, 1., t) * (1. - smoothstep(1. - soft, 1., t));
  float fib = noise(vec2(g.x * .014, y * 1.5)), hair = noise(vec2(g.x * .035, y * 3.3)), cloud = fbm(vec2(g.x * .004, y * .015) + id * 7.);
  vec3 c = mix(vec3(.385, .216, .100), vec3(.300, .153, .064), late * .70);
  c = mix(c, vec3(.250, .122, .050), early * (.38 + .42 * fib));
  c *= (.80 + .42 * cloud) * (.86 + .18 * fib + .12 * hair) * mix(.84, 1.12, k.z);
  vec2 q = vec2(g.x, y);
  float deep = max(vessels(q, vec2(36., 1.55), .36, 1.3, early * 1.1, aa), vessels(q + 7.7, vec2(21., 1.25), .30, 4.1, early * .8, aa) * .8);
  float small = max(vessels(q + 3.1, vec2(14., 1.15), .24, 7.9, .09 + .20 * early, aa) * .55, vessels(q - 5.3, vec2(23., 2.5), .32, 11.3, .08, aa) * .5);   // rays and late vessels
  c *= 1. - .60 * deep; c *= 1. - .55 * small; c = mix(c, c * vec3(.94, .87, .80), max(deep, small));
  return vec4(c, .75 - .5 * deep - .28 * small + .10 * (fib - .5) + .08 * (hair - .5));
}

float around4(vec2 q, vec2 h, float r) { vec2 d = abs(q) - h + r; return length(max(d, 0.)) + min(max(d.x, d.y), 0.) - r; }
void main() {
  vec2 css = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y) * uPx, q = vec2(css.x - uMid.x, uMid.y - css.y); float s = 80. / uA, aa = uPx * s * .6; vec4 c;
  if (around4(q, uHalf, 10.) > 0.) {   // the rim: 4 boards that meet at 45 degrees
    vec2 a = abs(q) - uHalf; bool side = a.x > a.y; float id = side ? (q.x > 0. ? 1. : 2.) : (q.y > 0. ? 3. : 4.);
    c = oak((side ? q.yx - vec2(0., sign(q.x) * uHalf.x) : q - vec2(0., sign(q.y) * uHalf.y)) * s, id + 20., aa);
  } else {
    vec3 ro = vec3(0, 0, uDeep + uDist), rd = normalize(vec3(q, -uDist)), w = vec3(uHalf / max(abs(rd.xy), 1e-5), -ro.z / rd.z); float k = min(w.x, min(w.y, w.z)); vec3 p = ro + rd * k;
    if (k == w.z) {   // the bottom: boards glued side by side, along its long side
      bool tall = uHalf.y > uHalf.x; vec2 g = tall ? p.yx : p.xy; float wide = min(uHalf.x, uHalf.y) * 2., n = max(round(wide * s / 118.), 2.), b = g.y / wide * n + n * .5, i = floor(b), gap = min(fract(b), 1. - fract(b)) * wide / n * s;
      if (i < 0. || i >= n) gap = 9.;
      c = oak(vec2(g.x, (fract(b) - .5) * wide / n) * s, i + 40., aa); c.rgb *= mix(.42, 1., smoothstep(.15, .75 + aa, gap)); c.a -= .35 * smoothstep(.9, .2, gap);
    } else { bool x = k == w.x; float id = x ? (rd.x > 0. ? 1. : 2.) : (rd.y > 0. ? 3. : 4.); c = oak(vec2(x ? p.y : p.x, p.z - uDeep * .5) * s, id + 60., aa); }
  }
  vec2 tilt = vec2(dFdx(c.a), dFdy(c.a)) / uPx * .34;   // the far side of a pore catches the lamp, which hangs over the box to the left
  c.rgb *= clamp(1. + dot(tilt, vec2(.62, -.78)), .72, 1.42);
  O = vec4(sqrt(clamp(c.rgb, 0., 1.)), clamp(c.a, 0., 1.));
}
