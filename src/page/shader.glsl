#version 300 es
precision highp float;
out vec4 O;
@LIGHT@
uniform float uA;   // the measure of the box: the radius of a d20 that lies in it alone
// the dice: 1 or 2, of any kind
uniform int uDice;
uniform vec3 uC[2], uWin[2];   // the middle of each, and what points up in it when its number is the one thrown
uniform float uB[2];   // its radius
uniform mat3 uR[2];
uniform vec4 uK[2], uState[2];   // uK: how many pairs of faces, how many faces, how far they are from the middle, and whether the faces have no opposite, as on a d4. uState: the light of a 20, the red of the numbers on a 1, how much the other numbers step back, the light of a 1
uniform float uCell[2];   // how much of a face its picture holds
uniform vec3 uN[24], uX[40], uY[40];   // the faces of each. Number n and the last but n are opposite, but not where uK says so. A face that is farther from the middle than the others has a shorter arrow. Right and up on each face, as its number is read
uniform sampler2D uNum, uNum2;
vec3 leak(int i);   // the light that a d100 lets out
// what happens in a scene: figures that rise out of the bottom of the box, marks on the wood, and a hole in it
uniform sampler2D uFigA, uFigB, uMark;
uniform vec3 uFig, uHotC, uMarkC, uHoleC;   // uFig: the height of a figure in px, how deep it still stands in the wood, and the light along the line where it comes out
uniform vec4 uMarkAt, uMarkHow, uHole, uHoleHow;   // the middle, half size and progress of the marks. How they turn, how much they burn, how long they glow. A hole: its middle and half size. Whether it is water (1) or a pit (2), how far it is open, its time, and its waves or its depth

float fbm(vec2 p) { float s = 0., a = .5; for (int i = 0; i < 4; i++) { s += a * noise(p); p = mat2(1.6, 1.2, -1.2, 1.6) * p + 7.3; a *= .5; } return s; }

// ---- a die as slabs, in its own space with radius 1 ----
vec3 face(int i, int f) { int c = int(uK[i].x); return f < c ? uN[i * 12 + f] : -uN[i * 12 + int(uK[i].y) - 1 - f]; }
void slabs(int i, vec3 o, vec3 d, out float n, out float f, out int side) {
  n = -1e9; f = 1e9; side = 0; int c = int(uK[i].x), all = int(uK[i].y); float H = uK[i].z; bool open = uK[i].w > .5;
  for (int k = 0; k < 12; k++) {
    if (k >= c) break;
    vec3 N = uN[i * 12 + k]; float a = dot(N, o), b = dot(N, d); b = abs(b) < 1e-6 ? 1e-6 : b;
    if (open) { float t = (H - a) / b; if (b > 0.) f = min(f, t); else if (t > n) { n = t; side = k; } continue; }
    float s = sign(b), t = (-H * s - a) / b;
    if (t > n) { n = t; side = b < 0. ? k : all - 1 - k; }
    f = min(f, (H * s - a) / b);
  }
}
float outside(int i, vec3 p) { float m = -1.; int c = int(uK[i].x); bool open = uK[i].w > .5; for (int k = 0; k < 12; k++) { if (k >= c) break; float a = dot(uN[i * 12 + k], p); m = max(m, open ? a : abs(a)); } return m - uK[i].z; }
// what the dice leave of a light of some size: 0 in their shadow, 1 far from it. A die throws none on itself: own is its number
float past(vec3 p, vec3 l, float wide, int own) {
  float lit = 1.;
  for (int i = 0; i < 2; i++) {
    if (i >= uDice) break; if (i == own) continue;
    float A = uB[i]; vec3 c = uC[i] - p; float g = dot(c, l), far = A * 1.06 + wide * 1.26 * max(g + A, 0.); if (g < -A || dot(c, c) - g * g > far * far) continue;
    vec3 o = (p - uC[i]) * uR[i] / A, d = l * uR[i]; float n, f; int side; slabs(i, o, d, n, f, side);
    if (f < 0.) continue;
    float t = max((n + f) * .5, 0.), w = wide * t + .012;
    lit *= smoothstep(-w, w, outside(i, o + d * t));
  }
  return lit;
}
// what the rim of the box leaves of it
float sill(vec3 p, vec3 l, float wide) { float t = max(uDeep - p.z, 0.) / l.z, w = wide * t + 1.5; vec2 q = uHalf - abs(p.xy + l.xy * t); return smoothstep(-w, w, min(q.x, q.y)); }

// ---- the room over the box ----
float pane(vec2 q, vec2 h, float w) { vec2 d = abs(q) - h; return smoothstep(w, -w, max(d.x, d.y)); }
vec3 sky(vec3 o, vec3 d, float rough) {
  vec3 c = vec3(.030, .027, .036) * (.5 + d.z);
  if (d.z > .03) {
    vec2 q = o.xy + d.xy * (uLamp.z - o.z) / d.z;
    c += vec3(1., .96, .90) * MOON * 4.0 * (1. - .6 * uCold) * (1. - .88 * uDim) * pane(q - uLamp.xy, vec2(250., 180.), 26. + rough * 420.);
    c += vec3(.60, .74, 1.) * 1.5 * pane(q - vec2(uHalf.x * 2.4 + 120., -uHalf.y * .8), vec2(60., 380.), 40. + rough * 420.);
  }
  return c;
}
// what a shiny thing in the box sees: its boards, without their grain, or the room
const vec3 OAK = vec3(.285, .152, .068);
vec3 around(vec3 o, vec3 d, float rough) {
  vec2 side = (uHalf * sign(d.xy) - o.xy) / (abs(d.xy) + 1e-5) * sign(d.xy);
  float t = min(side.x, side.y); vec3 n = side.x < side.y ? vec3(-sign(d.x), 0, 0) : vec3(0, -sign(d.y), 0);
  if (d.z < 0.) { float g = -o.z / d.z; if (g < t) { t = g; n = vec3(0, 0, 1); } }
  vec3 p = o + d * t, l; float e = lamp(p, l);
  float near = smoothstep(-.2 * uDeep, uDeep, p.z); if (n.z > .5) { near = 1.; for (int i = 0; i < 2; i++) { if (i >= uDice) break; near = min(near, smoothstep(.55 * uB[i], 1.9 * uB[i], length(p.xy - uC[i].xy))); } }
  vec3 c = OAK * (max(dot(n, l), 0.) * e * sill(p, l, .2) * KEY * near + (.25 + .75 * near) * SOFT);
  float up = 3. + rough * 60.;
  return mix(c, sky(o, d, rough), smoothstep(-up, up, p.z - uDeep));
}

// ---- oiled oak: its color, with the light on its relief, comes from the other drawing. Its alpha says how smooth it is ----
vec3 tint = vec3(1.); float steel = 0., bone = 0., flesh = 0.; vec2 grain;   // what the next bit of wood is stained with, whether it is no wood at all, and where its grain is read
vec2 seenAt(vec3 p) { vec2 q = p.xy * uDist / (uDist + uDeep - p.z), c = uMid + vec2(q.x, -q.y); return vec2(c.x, uSize.y * uPx - c.y) / (uSize * uPx); }
vec3 wood(vec3 p, vec3 n, vec3 v, float lit, float open) {
  vec4 w = texture(uOak, grain); vec3 base = mix(w.rgb * w.rgb * tint, STEEL, steel), l, r = reflect(-v, n); lit *= lamp(p, l);
  base = mix(base, uBone * (.72 + .55 * w.g), bone); base = mix(base, uFlesh * (.85 + .30 * w.g), flesh);
  float nl = max(dot(n, l), 0.), fr = .04 + .14 * pow(1. - clamp(dot(n, v), 0., 1.), 4.);   // oil is no varnish: it shines little, also seen from the side
  vec3 c = base * MOON * (nl * lit * KEY + open * SOFT * (1. - .25 * uDim));
  c += (n.z > .5 ? sky(p, r, .55) * past(p + n * .6, r, .35, -1) : OAK * .30) * fr * (.25 + .75 * w.a) * open * .8;
  if (steel > 0.) { vec3 h = normalize(l + v); c += steel * (around(p, r, .20) * (.45 + .35 * fr) * open + MOON * lit * (.9 * pow(max(dot(n, h), 0.), 26.))); for (int i = 0; i < 3; i++) if (uLit[i].w > 0.) { vec3 d = normalize(uLit[i].xyz - p); c += steel * open * uLitC[i] * .55 * pow(max(dot(n, normalize(d + v)), 0.), 18.); } }
  if (flesh > 0.) { vec3 h = normalize(l + v); c += flesh * open * (MOON * lit * .55 * pow(max(dot(n, h), 0.), 34.) + around(p, r, .30) * .22); for (int i = 0; i < 3; i++) if (uLit[i].w > 0.) { vec3 d = normalize(uLit[i].xyz - p); c += flesh * open * uLitC[i] * .30 * pow(max(dot(n, normalize(d + v)), 0.), 26.); } }   // flesh is wet
  c += base * fires(p, n, .07) * open;
  for (int i = 0; i < 2; i++) { if (i >= uDice) break; vec4 s = uState[i]; if (s.x + s.w > 0.) { vec3 far = uC[i] - p; float q = dot(far, far) / (uB[i] * uB[i]); c += base * (uHotC * s.x * .95 * exp(-q / 4.2) + vec3(1., .045, .03) * s.w * .52 * exp(-q / 3.4)) * open; } }   // the light of a 20 and of a 1
  for (int i = 0; i < 2; i++) { if (i >= uDice) break; vec3 k = leak(i); if (k.r + k.g > 0.) { vec3 far = uC[i] - p; c += base * k * exp(-dot(far, far) / (uB[i] * uB[i]) / 3.) * open; } }
  return c;
}
// ---- a hole in the bottom ----
float shore(vec2 p) { vec2 d = (p - uHole.xy) / uHole.zw; float a = atan(d.y, d.x), t = uHoleHow.z; return (length(d) - uHoleHow.y * (1. + .045 * sin(a * 3. + t * 1.1) + .030 * sin(a * 5. - t * .8) + .015 * sin(a * 11. + t * 1.9))) * min(uHole.z, uHole.w); }   // how far a place is from the water
vec2 waves(vec2 p) {   // how the water slopes: rings that spread from the middle, and 4 small waves that cross
  float t = uHoleHow.z; vec2 d = p - uHole.xy; float r = length(d) + .01, q = r / uHole.z; vec2 g = d / r * cos(q * 25. - t * 9.) * exp(-q * 1.5) * .50 * uHoleHow.w;
  #define W(x, y, k, w, a) g += vec2(x, y) * cos(dot(p, vec2(x, y)) * k + t * w) * a;
  W(.80, .60, .050, 1.7, .34) W(-.50, .87, .078, -2.1, .28) W(.20, -.98, .121, 2.7, .20) W(-.95, -.31, .187, -3.4, .13) return g * .30;
}
vec3 water(vec3 p, vec3 v) {
  vec3 n = normalize(vec3(-waves(p.xy), 1.)), l, r = reflect(-v, n); float lit = lamp(p, l), s = shore(p.xy), deep = clamp(-s / (uHole.z * .75), 0., 1.), t = uHoleHow.z, foam = smoothstep(6., 0., abs(s + 2.)) * (.25 + .75 * noise(p.xy * .16 + t * .7));
  vec3 c = mix(vec3(.016, .030, .031), vec3(.0012, .0028, .0045), smoothstep(0., .5, deep)) + uHoleC * (.06 + .94 * deep * deep) * (.6 + .5 * n.x + .5 * n.y + .4 * noise(p.xy * .022 + t * .25)) + around(p, r, .06) * .15 + vec3(.22, .27, .27) * foam * (lit * .6 + .12);
  c += MOON * lit * .8 * pow(max(dot(n, normalize(l + v)), 0.), 260.); for (int i = 0; i < 3; i++) if (uLit[i].w > 0.) c += uLitC[i] * .55 * pow(max(dot(n, normalize(normalize(uLit[i].xyz - p) + v)), 0.), 180.);
  return c;
}
float stakes(vec2 q, float g) { vec2 c = (fract(q / g + .5) - .5) * g; return max(1. - length(c) / (g * .40), 0.); }   // how high a spike stands at a place, from 0 to 1
vec3 pit(vec3 ro, vec3 rd, vec3 v) {   // a shaft of stone with spikes at its foot. Its lid was the bottom of the box: 2 leaves that hang from its left and right side
  rd.xy += vec2(lessThan(abs(rd.xy), vec2(1e-5))) * 2e-5;   // a ray straight down the middle meets a wall too
  vec2 m = uHole.xy, h = uHole.zw; float C = cos(uHoleHow.y), S = sin(uHoleHow.y), D = uHoleHow.w, best = 1e9, g = h.x * .5; vec3 o = vec3(ro.xy - m, ro.z), l, n, c;
  for (int i = 0; i < 2; i++) {
    float to = i == 0 ? 1. : -1.; vec3 hinge = vec3(-to * h.x, 0., 0.), N = vec3(to * S, 0., C); float t = dot(hinge - o, N) / dot(rd, N); vec3 q = o + rd * t; float s = (q.x - hinge.x) * to * C - q.z * S;
    if (t > 0. && s > 0. && s < h.x && abs(q.y) < h.y && t < best) { best = t; grain = seenAt(vec3(m.x - to * h.x + to * s, q.y + m.y, 0.)); c = wood(vec3(q.xy + m, q.z), N, v, .35 + .65 * C, mix(.30, 1., C) * exp(q.z / uDeep * .9)) * mix(.35, 1., smoothstep(0., 2.5, min(min(s, h.x - s), h.y - abs(q.y)))); }
  }
  grain = gl_FragCoord.xy / uSize; if (best < 1e8) return c;
  vec3 w = vec3((h * sign(rd.xy) - o.xy) / (abs(rd.xy) + 1e-6) * sign(rd.xy), (-D - o.z) / rd.z); float k = min(w.x, min(w.y, w.z)), high = D * .13; vec3 p; vec3 stone;
  float spike = 0.; { float a = (-D + high - o.z) / rd.z, b = w.z; for (int i = 0; i < 14; i++) { float t = mix(a, b, (float(i) + .5) / 14.); vec3 q = o + rd * t; if (abs(q.x) < h.x && abs(q.y) < h.y && t < k + .5 && q.z < -D + stakes(q.xy, g) * high) { spike = 1.; k = t; break; } } }
  p = o + rd * k; float lit = lamp(vec3(p.xy + m, 0.), l); vec2 hole = abs(p.xy - l.xy / l.z * p.z) - h; lit *= smoothstep(4., -4., max(hole.x, hole.y)) * exp(p.z / uDeep * .55);
  if (spike > .5) { vec2 q = (fract(p.xy / g + .5) - .5) * g; n = normalize(vec3(q / max(length(q), .01) * 1.9, .62)); stone = vec3(.30, .30, .32) * (.7 + .5 * noise(p.xy * .5)); }
  else if (k == w.z) { n = vec3(0, 0, 1); stone = vec3(.10, .092, .085) * (.5 + .8 * noise(p.xy * .12)); }
  else { bool side = k == w.x; n = side ? vec3(-sign(rd.x), 0, 0) : vec3(0, -sign(rd.y), 0); vec2 b = vec2(side ? p.y : p.x, p.z) / vec2(g * 1.1, g * 1.5); b.x += floor(b.y) * .5; vec2 f = abs(fract(b) - .5); float joint = smoothstep(.47, .40, f.x) * smoothstep(.46, .36, f.y), id = hash(floor(b) + 3.); stone = vec3(.185, .170, .155) * (.55 + .7 * id) * (.7 + .6 * noise(b * 9.)) * mix(.28, 1., joint); }
  float low = exp(-(p.z + D) / (D * .42)); c = stone * (MOON * lit * (.25 + .75 * max(dot(n, l), 0.)) * 1.1 + vec3(.145, .150, .175) * exp(p.z / (uDeep * 2.2)) * (n.x < -.5 || n.y > .5 ? 1.25 : .8) + uHoleC * low * (n.z > .2 ? .95 : 1.5)) + uHoleC * spike * pow(stakes(p.xy, g), 3.) * .25;
  return c * mix(.35, 1., smoothstep(0., 3., min(h.x - abs(p.x), h.y - abs(p.y)) + spike * 9.));
}
vec3 inside(vec3 p, vec3 n, vec3 v) {   // the bottom and the walls
  vec3 l; lamp(p, l); vec2 w = uHalf - abs(p.xy); float near = min(w.x, w.y), deep = 1. - p.z / uDeep, flat_ = n.z > .5 ? 1. : 0.;
  float open = flat_ > .5 ? mix(.34, 1., smoothstep(0., uDeep * .95, near)) * mix(.72, 1., smoothstep(0., uDeep * .4, w.x) * smoothstep(0., uDeep * .4, w.y)) : mix(1.25, .62, deep * deep) * mix(.62, 1., smoothstep(0., uDeep * .45, abs(n.x) > .5 ? w.y : w.x));
  for (int i = 0; i < 2; i++) {
    if (i >= uDice) break; float A = uB[i]; vec3 r = uC[i] - p; float q = length(r);
    open *= 1. - .82 * clamp(max(dot(n, r) / q, 0.) * A * A / (q * q), 0., 1.);
    if (q < A * 1.8) open *= mix(.22, 1., smoothstep(-.02, .42, outside(i, (p - uC[i]) * uR[i] / A)));
  }
  float joint = flat_ > .5 ? near : min(p.z, abs(n.x) > .5 ? w.y : w.x);   // the dark line where 2 boards meet
  float seam = mix(.45, 1., smoothstep(0., 1.6, joint)), over = 0., self = 1., eyes = 0., line = 0.; vec3 burn = vec3(1.), ember = vec3(0.); tint = vec3(1.); steel = bone = flesh = 0.;
  if (flat_ > .5 && uMarkAt.z > 0.) {   // marks on the wood: each place has the time when they reach it
    vec2 m = (p.xy - uMarkAt.xy) / uMarkAt.z; float d = length(m), a = d < .60 ? uMarkHow.x : uMarkHow.y; m = mat2(cos(a), -sin(a), sin(a), cos(a)) * m;
    if (max(abs(m.x), abs(m.y)) < 1.) { vec4 k = texture(uMark, m * vec2(.5, -.5) + .5); float t = uMarkAt.w - k.r / max(k.a, .01), on = k.a * smoothstep(0., .015, t); burn = vec3(1. - .86 * on * uMarkHow.z); ember = uMarkC * on * (exp(-max(t, 0.) * uMarkHow.w) + .9 * exp(-max(t, 0.) * 30.)); }
  }
  if (flat_ > .5 && uFig.x > 0.) {
    vec2 at = gl_FragCoord.xy / uSize, go = l.xy / l.z * 1.8 * uDist / (uDist + uDeep) / (uSize * uPx);
    vec4 a = texture(uFigA, at), b = texture(uFigB, at); float h = a.z * uFig.x - uFig.y; over = a.w * smoothstep(-1., 3., h);
    float h0 = max(h, 0.) * over, dz = uFig.x * .115, hide = 0., j = hash(gl_FragCoord.xy + .5);
    for (int i = 0; i < 6; i++) { float z = (float(i) + j) * dz + 2.; vec4 f = texture(uFigA, at + go * z); hide = max(hide, f.w * smoothstep(0., 11., f.z * uFig.x - uFig.y - h0 - z)); }
    self = 1. - .92 * hide; vec2 xy = a.xy * 2. - 1.; n = normalize(mix(n, vec3(xy * 1.55, sqrt(max(1. - dot(xy, xy), .02))), over));
    float dark = smoothstep(.14, .24, b.y) * (1. - smoothstep(.42, .54, b.y)); steel = over * smoothstep(.42, .58, b.y) * (1. - smoothstep(.76, .88, b.y)); eyes = over * smoothstep(.80, .93, b.y); float skin = b.z / max(b.w, .02); bone = over * smoothstep(.12, .38, skin) * (1. - eyes); flesh = over * smoothstep(.62, .88, skin) * (1. - eyes); line = a.w * exp(-h * h / 30.) * uFig.z;
    tint = mix(vec3(1.), vec3(1.06, .94, .84) * (1. - .64 * dark), over); open *= mix(1. - .45 * hide, mix(.12, 1., b.x), over); p.z += h0; seam = mix(seam, 1., over); burn = mix(burn, vec3(1.), over); ember *= 1. - over;
  }
  if (flat_ > .5 && uHoleHow.x > .5) {
    if (uHoleHow.x < 1.5) { float s = shore(p.xy); tint *= mix(vec3(.30, .34, .38), vec3(1.), smoothstep(0., uA * .42, s)); }
    else { vec2 m = p.xy - uHole.xy; float e = abs(around4(m, uHole.zw, 3.)), mid = abs(m.y) < uHole.w ? abs(m.x) : 99.; seam *= 1. - .85 * uHoleHow.z * smoothstep(1.7, .5, min(e, mid)); }
  }
  tint *= burn; vec3 c = wood(p, n, v, sill(p, l, .17) * past(p + n * .6, l, .17, -1) * self, open) * seam; tint = vec3(1.); steel = bone = flesh = 0.;
  return mix(c, uEyes * (1.1 + .5 * n.z), eyes) + uEyes * line + ember;
}

// ---- the die ----
@SKINS@
@HYPER@
#if HYPER > 0
vec3 leak(int i) { return uHy[i].x * mix(BEAM, BEAM2, .35) * (.10 + .30 * uDim + .75 * uHy[i].z); }
#else
vec3 leak(int i) { return vec3(0.); }
#endif
vec3 resin(int i, vec3 p, vec3 b, int f, vec3 v) {
  vec3 m = vec3(0.), F = normalize(face(i, f)), X = uX[i * 20 + f], Y = uY[i * 20 + f]; float H = uK[i].z; int count = int(uK[i].x); bool open = uK[i].w > .5; mat3 R = uR[i];
  for (int k = 0; k < 12; k++) { if (k >= count) break; vec3 N = uN[i * 12 + k]; float u = length(N), s = dot(N, b); m += N / u * (smoothstep(.044, 0., (H - s) / u) - (open ? 0. : smoothstep(.044, 0., (H + s) / u))); }   // round edges and corners
  m = normalize(m); float bent = smoothstep(.9995, .985, dot(m, F));   // 1 on the round edges, which flash. The faces only gleam
  float cs = uCell[i]; vec2 uv = vec2(dot(b, X), dot(b, Y)), at = clamp(uv * cs + .5, .006, .994), cell = vec2(f % 5, f / 5), e = vec2(1.5 / 192., 0.);
  #define SEEN(q) ((cell + vec2((q).x, 1. - (q).y)) / vec2(5., 4.))
  #define NUM(q) (((i == 0 ? textureLod(uNum, SEEN(q), 0.).r : textureLod(uNum2, SEEN(q), 0.).r) - .5) * .25 / cs)
  float sd = max(abs(uv.x), abs(uv.y)) * cs > .494 ? -.1 : NUM(at), aa = uPx / uB[i] * .75;
  vec2 g = vec2(NUM(at + e.xy) - NUM(at - e.xy), NUM(at + e.yx) - NUM(at - e.yx)); g /= max(length(g), 1e-5);
#if HYPER > 0
  if (uHy[i].x > .5) sd = -.1;   // a d100 has no numbers on its faces
#endif
  float ink = smoothstep(-aa, aa, sd) * smoothstep(.02, .12, abs(dot(R * F, v))), seam = smoothstep(.0125 + aa * .5, .002, abs(sd + .0035));   // the joint round a number
  vec3 cut = normalize(m + (X * g.x + Y * g.y) * seam * .22), n = R * cut, l;
  float e0 = lamp(p, l), lit = e0 * sill(p, l, .17) * (uDice > 1 ? past(p, l, .17, i) : 1.), nl = max(dot(n, l), 0.), nv = clamp(dot(n, v), 0., 1.);
  float occ = mix(.30, 1., smoothstep(-.75, .55, n.z)) * mix(.45, 1., smoothstep(0., uB[i], p.z));
  vec3 r = reflect(-v, n); if (dot(r, R * F) < 0.) r = reflect(r, n);
  float fr = .055 + .8 * pow(1. - nv, 5.);
#if STYLE > 0
  Spot o; o.b = b; o.deep = b + float(i) * 3.7 + refract(-v, R * m, .66) * R * .30; o.uv = uv; o.f = float(f) + float(i) * 23.; o.sd = sd; o.px = uPx / uB[i] * .75; o.ed = 9.; vec3 E = X;
  for (int k = 0; k < 12; k++) { if (k >= count) break; vec3 N = uN[i * 12 + k]; float u = length(N), s = dot(N, b) / u; N /= u; if (!open && s < 0.) { N = -N; s = -s; } float g = dot(N, F); if (abs(g) > .999) continue; float e = (H / u - s) / sqrt(1. - g * g); if (e < o.ed) { o.ed = e; E = N; } }
  o.along = dot(b, normalize(cross(F, E))); Skin k = skin(o); float back = mix(1., mix(.60, 1.08, open ? smoothstep(.12, .24, dot(b, uWin[i])) : step(.999, dot(F, uWin[i]))), uState[i].z);   // the numbers that were not thrown step back
  n = normalize(R * normalize(cut + (X * k.slope.x + Y * k.slope.y) * (1. - ink))); nl = max(dot(n, l), 0.); r = reflect(-v, n); if (dot(r, R * F) < 0.) r = reflect(r, n);
  vec3 body = mix(k.base, k.ink, ink); float metal = mix(k.metal, k.inkMetal, ink), rough = mix(mix(k.rough, .22, bent), .30, ink); vec3 hv = normalize(l + v), see = around(p, r, rough);
  float glint = pow(max(dot(n, hv), 0.), mix(90., 14., rough));
  body = mix(body, vec3(.80, .035, .03), ink * uState[i].y * (STYLE == 2 ? 0. : .95));   // red numbers would not be seen on red glass
  vec3 q = body * MOON * (nl * lit * .95 + .27 * occ) * (1. - .62 * metal) + body * metal * (see * 1.55 * occ + MOON * lit * glint * .75 + .05 * occ);
  q += body * fires(p, n, .30) * .8; q = q * (1. - .55 * seam * (1. - k.halo));
  float up2 = smoothstep(-.1, .45, r.z); q += (see * mix(.24, 1.1, up2 * bent) + around(p, r, .5) * mix(.26, .45, up2)) * fr * mix(.5, 1., occ) * k.gloss * (1. - .45 * ink) * (1. - metal) + MOON * lit * glint * .016 * k.gloss * (1. - ink);
  vec3 glow = mix(k.light, vec3(1., .05, .03) * max(k.light.r, max(k.light.g, k.light.b)), uState[i].y); q *= mix(1., back, ink);
  q += k.glow * (1. - ink) * (1. - .35 * uDim) + glow * ink * back * mix(.75, 1., smoothstep(.0, .02, sd)) + glow * k.halo * back * (1. - ink) * exp(min(sd, 0.) / .030) * smoothstep(-.115, -.06, sd) + uHotC * uState[i].x * .85 * ink;
#if HYPER > 0
  if (uHy[i].x > .5) return hyper(i, p, R * m, v, q, o.ed, fr);
#endif
  return q;
#else
  // smoke in the resin, seen through its face: thin veils where 2 currents meet
  vec3 in3 = b + float(i) * 3.7 + refract(-v, R * m, .66) * R * .30; vec2 drift = vec2(fbm(in3.xy * 1.5 + in3.z * 1.1), fbm(in3.yz * 1.5 + 9.));
  float s1 = fbm(in3.xy * 1.7 + in3.zx * 1.2 + drift * 2.6), veil = pow(1. - abs(2. * s1 - .94), 7.), haze = smoothstep(.40, .74, fbm(in3.zy * 1.3 + drift * 1.8 + 4.));
  vec3 c = (vec3(.0062, .0064, .0080) + vec3(.036, .039, .048) * veil * (.35 + .65 * haze) + vec3(.0055, .0060, .0080) * haze) * (nl * lit * 2.1 + .24 * occ);
  vec3 shine = around(p, r, .5), gleam = around(p, r, mix(.24, .10, bent));
  // white inlay: pale and even, with a breath of mother-of-pearl
  float tide = fbm(uv * 9. + float(f) * 7.); vec3 pearl = mix(vec3(.80, .79, .755), vec3(.74, .79, .83), tide);
  vec3 white = pearl * MOON * (nl * lit * .74 + .25 * occ + shine * .06) * (.94 + .12 * tide);
  white = mix(white, vec3(.80, .035, .03) * (nl * lit * .8 + .30 + .22 * uDim), uState[i].y * .95) + uHotC * uState[i].x * .85;
  white *= mix(1., mix(.66, 1.08, open ? smoothstep(.12, .24, dot(b, uWin[i])) : step(.999, dot(F, uWin[i]))), uState[i].z);   // on a d4 the number at the top corner of each face counts
  vec3 fire = fires(p, n, .30); white += pearl * fire * .75; c += fire * (.012 + .05 * veil);
  c = mix(c * (1. - .75 * seam), white * (1. - .35 * seam), ink);
  float up = smoothstep(-.1, .45, r.z);   // the boards under it show less than the lamp over it
  c += (gleam * mix(.20, mix(.34, 1.1, up), bent) + shine * mix(.26, .45, up)) * fr * mix(.5, 1., occ) * (1. - .45 * ink);
#if HYPER > 0
  if (uHy[i].x > .5) return hyper(i, p, R * m, v, c * 1.5, brim(i, b, F), fr);
#endif
  return c;
#endif
}

// ---- the rim ----
vec3 rim(vec2 q, float edge) {
  vec2 a = abs(q) - uHalf; bool side = a.x > a.y;
  vec2 d = abs(q) - uHalf + 10., to = -sign(q) * (max(d.x, d.y) > 0. && min(d.x, d.y) > 0. ? normalize(d) : side ? vec2(1, 0) : vec2(0, 1));
  float roll = clamp(1. - edge / 7., 0., 1.); vec3 p = vec3(q, uDeep), v = normalize(vec3(-q, uDist)), n = normalize(vec3(to * roll * roll * 2.1, 1.)), l; lamp(p, l);
  vec3 c = wood(p, n, v, past(p, l, .17, -1), 1.);
  c *= 1. - .62 * smoothstep(1.3, .2, abs(a.x - a.y) * .7) * step(0., min(a.x, a.y));   // the boards meet at 45 degrees
  return c * mix(.40, 1., smoothstep(0., 2.2, edge));
}

void main() {
  vec2 css = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y) * uPx, q = vec2(css.x - uMid.x, uMid.y - css.y);
  vec3 ro = vec3(0, 0, uDeep + uDist), rd = normalize(vec3(q, -uDist)), v = -rd, c = vec3(0.);
  float cover[2], deep[2]; int side[2]; vec3 on[2]; grain = gl_FragCoord.xy / uSize; vec2 over = (ro + rd * (-ro.z / rd.z)).xy;   // over: where the eye meets the bottom
  for (int i = 0; i < 2; i++) {
    cover[i] = 0.; deep[i] = 1e9; side[i] = 0; on[i] = vec3(0.); if (i >= uDice) continue; float A = uB[i]; vec3 w = uC[i] - ro; float along = dot(w, rd); if (dot(w, w) - along * along > A * A * 1.03) continue;
    vec3 o = (ro - uC[i]) * uR[i] / A, d = rd * uR[i]; float n, f; slabs(i, o, d, n, f, side[i]);
    float t = (n + f) * .5; cover[i] = clamp(.5 - outside(i, o + d * t) * A / uPx, 0., 1.); deep[i] = min(n, t) * A; on[i] = o + d * min(n, t);
    if (uHoleHow.x > .5 && cover[i] > 0.) { float z = (ro + rd * deep[i]).z; if (z < 0.) cover[i] *= uHoleHow.x < 1.5 ? exp(z / (A * .30)) : smoothstep(uPx, -uPx, around4(over - uHole.xy, uHole.zw, 3.)); }   // what is under water, or behind the edge of a pit
  }
  if (max(cover[0], cover[1]) < 1.) {
    float edge = around4(q, uHalf, 10.);
    if (edge < uPx) {
      vec3 w = vec3(uHalf / max(abs(rd.xy), 1e-5), -ro.z / rd.z); float k = min(w.x, min(w.y, w.z)); vec3 p = ro + rd * k;
      float gap = k != w.z || uHoleHow.x < .5 ? 1. : uHoleHow.x < 1.5 ? smoothstep(-uPx, uPx, shore(p.xy)) : uHoleHow.y > .002 ? smoothstep(-uPx, uPx, around4(p.xy - uHole.xy, uHole.zw, 3.)) : 1.;
      if (gap < 1. && uHoleHow.x < 1.5 && uFig.x > 0.) { vec4 a = texture(uFigA, grain); gap = max(gap, a.w * smoothstep(-1., 3., a.z * uFig.x - uFig.y)); }   // a figure also stands in the water
      if (gap < 1.) c = uHoleHow.x < 1.5 ? water(p, v) : pit(ro, rd, v);
      if (gap > 0.) c = mix(c, inside(p, k == w.z ? vec3(0, 0, 1) : k == w.x ? vec3(-sign(rd.x), 0, 0) : vec3(0, -sign(rd.y), 0), v), gap);
    }
    if (edge > -uPx) c = mix(c, rim(q, max(edge, 0.)), smoothstep(-uPx, uPx, edge));
  }
  int near = deep[0] < deep[1] ? 0 : 1; for (int k = 0; k < 2; k++) { int i = k == 0 ? 1 - near : near; if (cover[i] > 0. && !(k == 0 && cover[near] >= 1.)) c = mix(c, resin(i, uC[i] + uR[i] * on[i] * uB[i], on[i], side[i], v), cover[i]); }   // the farther die first
#if HYPER > 0
  for (int i = 0; i < uDice; i++) c = figure(i, ro, rd, c);
#endif
  vec2 z = (css - uMid) / (uHalf + 40.); c *= max(1. - (.24 + .34 * uDim) * dot(z, z), .05);
  O = vec4(film(c) + (hash(gl_FragCoord.xy) - .5) / 255., 1.);
}
