#version 300 es
precision highp float;
out vec4 O;
uniform vec2 uSize, uMid, uHalf;   // the drawing in device px. The opening of the box: its middle from the top left and half its size, in CSS px
uniform float uPx, uDist, uDeep, uA, uHot, uCold;   // CSS px in 1 device px, the eye over the rim, the depth of the box, the die's radius, the light of a 20 and of a 1
uniform vec3 uC, uLamp;
uniform vec2 uPick;   // the face that has won, and how much the others step back
uniform mat3 uR;
uniform sampler2D uNum, uOak;
// what happens on a 20: figures that rise out of the bottom of the box, marks on the wood, 3 lights, and the lamp that goes down
uniform sampler2D uFigA, uFigB, uMark;
uniform vec3 uFig, uEyes, uHotC, uMarkC;   // uFig: the height of a figure in px, how deep it still stands in the wood, and the light along the line where it comes out
uniform vec4 uMarkAt, uMarkHow, uLit[3];   // the middle, half size and progress of the marks. How they turn, how much they burn, how long they glow. A light: its place and its reach
uniform vec3 uLitC[3];
uniform float uDim;
#define MOON mix(vec3(1.), vec3(.50, .70, 1.16), min(uDim * 1.25, 1.))   // as it goes down, the lamp turns to moonlight
const float H = 0.7946544722917662;
const vec3 N[10] = vec3[10](@N@);   // the faces 1 to 10. Number n and 21 - n are opposite
const vec3 X[20] = vec3[20](@X@);   // right and up on each face, as its number is read
const vec3 Y[20] = vec3[20](@Y@);

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + 1.), f.x), f.y); }
float fbm(vec2 p) { float s = 0., a = .5; for (int i = 0; i < 4; i++) { s += a * noise(p); p = mat2(1.6, 1.2, -1.2, 1.6) * p + 7.3; a *= .5; } return s; }

// ---- the die as 10 slabs, in its own space with radius 1 ----
void slabs(vec3 o, vec3 d, out float n, out float f, out int face) {
  n = -1e9; f = 1e9; face = 0;
  for (int k = 0; k < 10; k++) {
    float a = dot(N[k], o), b = dot(N[k], d); b = abs(b) < 1e-6 ? 1e-6 : b;
    float s = sign(b), t = (-H * s - a) / b;
    if (t > n) { n = t; face = b < 0. ? k : 19 - k; }
    f = min(f, (H * s - a) / b);
  }
}
float outside(vec3 p) { float m = 0.; for (int k = 0; k < 10; k++) m = max(m, abs(dot(N[k], p))); return m - H; }
// what the die leaves of a light of some size: 0 in its shadow, 1 far from it
float past(vec3 p, vec3 l, float wide) {
  vec3 c = uC - p; float g = dot(c, l), far = uA * 1.06 + wide * 1.26 * max(g + uA, 0.); if (g < -uA || dot(c, c) - g * g > far * far) return 1.;
  vec3 o = (p - uC) * uR / uA, d = l * uR; float n, f; int i; slabs(o, d, n, f, i);
  if (f < 0.) return 1.;
  float t = max((n + f) * .5, 0.), w = wide * t + .012;
  return smoothstep(-w, w, outside(o + d * t));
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
float lamp(vec3 p, out vec3 l) {   // its light is strongest near the middle of the box, and fades to the corners
  l = uLamp - p; float d = length(l); l /= d; float k = uLamp.z / d; vec2 w = p.xy / uHalf - vec2(-.10, .08);
  return k * k * (1. - .55 * uCold) * (1. - uDim) * mix(.58, 1.42, exp(-dot(w, w) * 1.7));
}

// what a shiny thing in the box sees: its boards, without their grain, or the room
const vec3 OAK = vec3(.285, .152, .068);
const float KEY = .46, SOFT = .15;   // how much the lamp and the room light the wood
vec3 around(vec3 o, vec3 d, float rough) {
  vec2 side = (uHalf * sign(d.xy) - o.xy) / (abs(d.xy) + 1e-5) * sign(d.xy);
  float t = min(side.x, side.y); vec3 n = side.x < side.y ? vec3(-sign(d.x), 0, 0) : vec3(0, -sign(d.y), 0);
  if (d.z < 0.) { float g = -o.z / d.z; if (g < t) { t = g; n = vec3(0, 0, 1); } }
  vec3 p = o + d * t, l; float e = lamp(p, l);
  float near = n.z > .5 ? smoothstep(.55 * uA, 1.9 * uA, length(p.xy - uC.xy)) : smoothstep(-.2 * uDeep, uDeep, p.z);
  vec3 c = OAK * (max(dot(n, l), 0.) * e * sill(p, l, .2) * KEY * near + (.25 + .75 * near) * SOFT);
  float up = 3. + rough * 60.;
  return mix(c, sky(o, d, rough), smoothstep(-up, up, p.z - uDeep));
}

// ---- oiled oak: its color, with the light on its relief, comes from the other drawing. Its alpha says how smooth it is ----
vec3 tint = vec3(1.); float steel = 0.;   // what the next bit of wood is stained with, and whether it is steel
vec3 fires(vec3 p, vec3 n, float soft) {   // the light that the 3 lights throw on a place
  vec3 c = vec3(0.);
  for (int i = 0; i < 3; i++) { vec3 d = uLit[i].xyz - p; float q = dot(d, d), r2 = uLit[i].w * uLit[i].w; if (r2 > 0.) c += uLitC[i] * mix(max(dot(n, d) / sqrt(q + 1.), 0.), 1., soft) * r2 / (q + r2 * .55) * exp(-q / (r2 * 4.)); }
  return c;
}
vec3 wood(vec3 p, vec3 n, vec3 v, float lit, float open) {
  vec4 w = texture(uOak, gl_FragCoord.xy / uSize); vec3 base = mix(w.rgb * w.rgb * tint, vec3(.20, .21, .235), steel), l, r = reflect(-v, n); lit *= lamp(p, l);
  float nl = max(dot(n, l), 0.), fr = .04 + .14 * pow(1. - clamp(dot(n, v), 0., 1.), 4.);   // oil is no varnish: it shines little, also seen from the side
  vec3 c = base * MOON * (nl * lit * KEY + open * SOFT * (1. - .25 * uDim));
  c += (n.z > .5 ? sky(p, r, .55) * past(p + n * .6, r, .35) : OAK * .30) * fr * (.25 + .75 * w.a) * open * .8;
  vec3 far = uC - p; float q = dot(far, far) / (uA * uA);
  if (steel > 0.) { vec3 h = normalize(l + v); c += steel * (around(p, r, .20) * (.45 + .35 * fr) * open + MOON * lit * (.9 * pow(max(dot(n, h), 0.), 26.))); for (int i = 0; i < 3; i++) if (uLit[i].w > 0.) { vec3 d = normalize(uLit[i].xyz - p); c += steel * open * uLitC[i] * .55 * pow(max(dot(n, normalize(d + v)), 0.), 18.); } }
  c += base * fires(p, n, .07) * open;
  c += base * (uHotC * uHot * .95 * exp(-q / 4.2) + vec3(1., .045, .03) * uCold * .52 * exp(-q / 3.4)) * open;   // the light of a 20 and of a 1
  return c;
}
vec3 inside(vec3 p, vec3 n, vec3 v) {   // the bottom and the walls
  vec3 l; lamp(p, l); vec2 w = uHalf - abs(p.xy); float near = min(w.x, w.y), deep = 1. - p.z / uDeep, flat_ = n.z > .5 ? 1. : 0.;
  float open = flat_ > .5 ? mix(.34, 1., smoothstep(0., uDeep * .95, near)) * mix(.72, 1., smoothstep(0., uDeep * .4, w.x) * smoothstep(0., uDeep * .4, w.y)) : mix(1.25, .62, deep * deep) * mix(.62, 1., smoothstep(0., uDeep * .45, abs(n.x) > .5 ? w.y : w.x));
  vec3 r = uC - p; float q = length(r);
  open *= 1. - .82 * clamp(max(dot(n, r) / q, 0.) * uA * uA / (q * q), 0., 1.);
  if (q < uA * 1.8) open *= mix(.22, 1., smoothstep(-.02, .42, outside((p - uC) * uR / uA)));
  float joint = flat_ > .5 ? near : min(p.z, abs(n.x) > .5 ? w.y : w.x);   // the dark line where 2 boards meet
  float seam = mix(.45, 1., smoothstep(0., 1.6, joint)), over = 0., self = 1., eyes = 0., line = 0.; vec3 burn = vec3(1.), ember = vec3(0.); tint = vec3(1.); steel = 0.;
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
    float dark = smoothstep(.14, .24, b.y) * (1. - smoothstep(.42, .54, b.y)); steel = over * smoothstep(.42, .58, b.y) * (1. - smoothstep(.76, .88, b.y)); eyes = over * smoothstep(.80, .93, b.y); line = a.w * exp(-h * h / 30.) * uFig.z;
    tint = mix(vec3(1.), vec3(1.06, .94, .84) * (1. - .64 * dark), over); open *= mix(1. - .45 * hide, mix(.12, 1., b.x), over); p.z += h0; seam = mix(seam, 1., over); burn = mix(burn, vec3(1.), over); ember *= 1. - over;
  }
  tint *= burn; vec3 c = wood(p, n, v, sill(p, l, .17) * past(p + n * .6, l, .17) * self, open) * seam; tint = vec3(1.); steel = 0.;
  return mix(c, uEyes * (1.1 + .5 * n.z), eyes) + uEyes * line + ember;
}

// ---- the die ----
float bent(vec3 m, int f) { return smoothstep(.9995, .985, abs(dot(m, N[f < 10 ? f : 19 - f]))); }   // 1 on the round edges, which flash. The faces only gleam
vec3 resin(vec3 p, vec3 b, int f, vec3 v) {
  vec3 m = vec3(0.);
  for (int k = 0; k < 10; k++) { float s = dot(N[k], b); m += N[k] * (smoothstep(.044, 0., H - s) - smoothstep(.044, 0., H + s)); }   // round edges and corners
  m = normalize(m);
  vec2 uv = vec2(dot(b, X[f]), dot(b, Y[f])), at = clamp(uv + .5, .006, .994), cell = vec2(f % 5, f / 5), e = vec2(1.5 / 192., 0.);
  #define NUM(q) (texture(uNum, (cell + vec2((q).x, 1. - (q).y)) / vec2(5., 4.)).r - .5) * .25
  float sd = NUM(at), aa = uPx / uA * .75;
  vec2 g = vec2(NUM(at + e.xy) - NUM(at - e.xy), NUM(at + e.yx) - NUM(at - e.yx)); g /= max(length(g), 1e-5);
  float ink = smoothstep(-aa, aa, sd) * smoothstep(.02, .12, abs(dot(uR * N[f < 10 ? f : 19 - f], v))), seam = smoothstep(.0125 + aa * .5, .002, abs(sd + .0035));   // the joint round a number
  vec3 cut = normalize(m + (X[f] * g.x + Y[f] * g.y) * seam * .22), n = uR * cut, l;
  float e0 = lamp(p, l), lit = e0 * sill(p, l, .17), nl = max(dot(n, l), 0.), nv = clamp(dot(n, v), 0., 1.);
  float occ = mix(.30, 1., smoothstep(-.75, .55, n.z)) * mix(.45, 1., smoothstep(0., uA, p.z));
  vec3 r = reflect(-v, n); if (dot(r, uR * N[f < 10 ? f : 19 - f]) * (f < 10 ? 1. : -1.) < 0.) r = reflect(r, n);
  float fr = .055 + .8 * pow(1. - nv, 5.);
  // smoke in the resin, seen through its face: thin veils where 2 currents meet
  vec3 in3 = b + refract(-v, uR * m, .66) * uR * .30; vec2 drift = vec2(fbm(in3.xy * 1.5 + in3.z * 1.1), fbm(in3.yz * 1.5 + 9.));
  float s1 = fbm(in3.xy * 1.7 + in3.zx * 1.2 + drift * 2.6), veil = pow(1. - abs(2. * s1 - .94), 7.), haze = smoothstep(.40, .74, fbm(in3.zy * 1.3 + drift * 1.8 + 4.));
  vec3 c = (vec3(.0062, .0064, .0080) + vec3(.036, .039, .048) * veil * (.35 + .65 * haze) + vec3(.0055, .0060, .0080) * haze) * (nl * lit * 2.1 + .24 * occ);
  vec3 shine = around(p, r, .5), gleam = around(p, r, mix(.24, .10, bent(m, f)));
  // white inlay: pale and even, with a breath of mother-of-pearl
  float tide = fbm(uv * 9. + float(f) * 7.); vec3 pearl = mix(vec3(.80, .79, .755), vec3(.74, .79, .83), tide);
  vec3 white = pearl * MOON * (nl * lit * .74 + .25 * occ + shine * .06) * (.94 + .12 * tide);
  white = mix(white, vec3(.80, .035, .03) * (nl * lit * .8 + .30), uCold * .95) + uHotC * uHot * .85;
  white *= mix(1., abs(uPick.x - float(f)) < .5 ? 1.08 : .66, uPick.y);
  vec3 fire = fires(p, n, .30); white += pearl * fire * .75; c += fire * (.012 + .05 * veil);
  c = mix(c * (1. - .75 * seam), white * (1. - .35 * seam), ink);
  float up = smoothstep(-.1, .45, r.z);   // the boards under it show less than the lamp over it
  c += (gleam * mix(.20, mix(.34, 1.1, up), bent(m, f)) + shine * mix(.26, .45, up)) * fr * mix(.5, 1., occ) * (1. - .45 * ink);
  return c;
}

// ---- the rim ----
float around4(vec2 q, vec2 h, float r) { vec2 d = abs(q) - h + r; return length(max(d, 0.)) + min(max(d.x, d.y), 0.) - r; }
vec3 rim(vec2 q, float edge) {
  vec2 a = abs(q) - uHalf; bool side = a.x > a.y;
  vec2 d = abs(q) - uHalf + 10., to = -sign(q) * (max(d.x, d.y) > 0. && min(d.x, d.y) > 0. ? normalize(d) : side ? vec2(1, 0) : vec2(0, 1));
  float roll = clamp(1. - edge / 7., 0., 1.); vec3 p = vec3(q, uDeep), v = normalize(vec3(-q, uDist)), n = normalize(vec3(to * roll * roll * 2.1, 1.)), l; lamp(p, l);
  vec3 c = wood(p, n, v, past(p, l, .17), 1.);
  c *= 1. - .62 * smoothstep(1.3, .2, abs(a.x - a.y) * .7) * step(0., min(a.x, a.y));   // the boards meet at 45 degrees
  return c * mix(.40, 1., smoothstep(0., 2.2, edge));
}

vec3 film(vec3 c) { c *= 1.18; c = (c * (2.51 * c + .03)) / (c * (2.43 * c + .59) + .14); return pow(clamp(c, 0., 1.), vec3(1. / 2.2)); }

void main() {
  vec2 css = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y) * uPx, q = vec2(css.x - uMid.x, uMid.y - css.y);
  vec3 ro = vec3(0, 0, uDeep + uDist), rd = normalize(vec3(q, -uDist)), v = -rd, c = vec3(0.);
  vec3 o = (ro - uC) * uR / uA, d = rd * uR; float n, f; int face; slabs(o, d, n, f, face);
  float t = (n + f) * .5, cover = clamp(.5 - outside(o + d * t) * uA / uPx, 0., 1.);
  if (cover < 1.) {
    float edge = around4(q, uHalf, 10.);
    if (edge < uPx) {
      vec3 w = vec3(uHalf / max(abs(rd.xy), 1e-5), -ro.z / rd.z); float k = min(w.x, min(w.y, w.z)); vec3 p = ro + rd * k;
      c = inside(p, k == w.z ? vec3(0, 0, 1) : k == w.x ? vec3(-sign(rd.x), 0, 0) : vec3(0, -sign(rd.y), 0), v);
    }
    if (edge > -uPx) c = mix(c, rim(q, max(edge, 0.)), smoothstep(-uPx, uPx, edge));
  }
  if (cover > 0.) { vec3 b = o + d * min(n, t); c = mix(c, resin(uC + uR * b * uA, b, face, v), cover); }
  vec2 z = (css - uMid) / (uHalf + 40.); c *= max(1. - (.24 + .34 * uDim) * dot(z, z), .05);
  O = vec4(film(c) + (hash(gl_FragCoord.xy) - .5) / 255., 1.);
}
