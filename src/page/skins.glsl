// The looks of the dice. Each has its own number, and only the one that is chosen goes to the graphics card
#define STYLE 0
#if STYLE > 0
struct Skin { vec3 base, glow, ink, light; float metal, rough, gloss, inkMetal, halo; vec2 slope; };   // the color of the body and what shines out of it, the color of the numbers and what shines out of them. How much they are metal, how blunt and how polished the body is, how far the light of a number spreads, and how the body slopes
struct Spot { vec3 b, deep; vec2 uv; float f, ed, along, sd, px; };   // a place on a die: where it is, what one sees behind it, where it lies on its face, which face, how far it is from the nearest edge, where along that edge, how far inside a number, and the size of a pixel
float line(float d, float w, float px) { return smoothstep(w + px, max(w - px, 0.), abs(d)); }
vec3 cells(vec2 p) {   // stones side by side: how far the middle of the nearest is, how far the joint is, and which it is
  vec2 i = floor(p), f = fract(p); float a = 9., b = 9., id = 0.;
  for (int y = -1; y < 2; y++) for (int x = -1; x < 2; x++) { vec2 g = vec2(x, y), c = i + g; float h = hash(c + 71.3), d = length(g + .5 + .42 * vec2(sin(h * 6.283), cos(h * 17.7)) - f); if (d < a) { b = a; a = d; id = h; } else if (d < b) b = d; }
  return vec3(a, b - a, id);
}
float smoke(vec3 q, float turn) { vec2 d = vec2(fbm(q.xy * 1.5 + q.z * 1.1), fbm(q.yz * 1.5 + 9.)); return fbm(q.xy * 1.7 + q.zx * 1.2 + d * turn); }
Skin skin(Spot s) {
  Skin k = Skin(vec3(.02), vec3(0.), vec3(.8), vec3(0.), 0., .5, 1., 0., 0., vec2(0.)); float px = s.px, clear = smoothstep(-.012, -.055, s.sd), fl = s.f * 7.31; vec2 uv = s.uv;   // clear: 0 near a number, so that nothing disturbs it
#if STYLE == 1   // cyberpunk: black glass with circuits, and neon along the edges
  vec2 g = uv * 10. + fl, i = floor(g), q = fract(g) - .5; float h = hash(i); if (h > .5) q.x = -q.x;
  float d = abs(abs(q.x + q.y) - .5) * .0707, way = line(d, .005, px), node = h > .86 ? line(length(q) * .1 - .020, .005, px) : 0., on = smoothstep(.46, .60, noise(g * .42 + 3.)), far = smoothstep(.055, .085, s.ed);
  vec3 cyan = vec3(.05, .85, 1.), pink = vec3(1., .04, .55), hue = mix(pink, cyan, smoothstep(-.35, .35, s.b.x + s.b.y * .6 + .3 * s.b.z));
  k.base = vec3(.010, .011, .020) + vec3(.030, .034, .050) * max(way, node) * far; k.glow = mix(cyan, pink, step(.5, noise(g * .23 + 40.))) * max(way, node) * on * clear * far * .42;
  float tube = (s.ed - .040) / .011; k.glow += hue * (exp(-tube * tube) * 1.5 + exp(-abs(s.ed - .040) / .040) * .13) + vec3(.7) * exp(-tube * tube * 5.); k.gloss = 1.0; k.ink = vec3(.10, .14, .16); k.light = vec3(.42, 1., 1.05) * 1.1; k.halo = .30;
#elif STYLE == 2   // vampires: blood red glass with black veins, in a crown of silver thorns
  float a = smoke(s.deep, 2.6), veil = pow(1. - abs(2. * a - .94), 6.), pool = smoothstep(.30, .72, fbm(s.deep.zy * 1.6 + 3.));
  k.base = mix(vec3(.030, .0010, .003), vec3(.185, .0035, .010), pool) * (1. - .85 * veil); k.gloss = 1.0;
  float t = abs(fract(s.along * 8. + .5) - .5) / 8., thorn = .045 + .040 * max(1. - t / .019, 0.) * smoothstep(.0, .08, s.ed + .06), rail = max(line(s.ed - .040, .0075, px), smoothstep(-px, px, thorn - s.ed) * smoothstep(-px, px, s.ed - .040)) * max(clear, .0);
  k.base = mix(k.base, vec3(.60, .60, .66), rail); k.metal = rail; k.rough = mix(.5, .28, rail); k.ink = vec3(.86, .85, .88); k.inkMetal = .45;
#elif STYLE == 3   // dragons and dungeons: green scales, bound in gold
  vec2 g = vec2(uv.x * 9., -uv.y * 13.) + vec2(fl, 0.); float best = -9., id = 0.; vec2 at = vec2(0.);
  for (int j = 0; j < 3; j++) { float row = floor(g.y) - float(j); vec2 c = vec2(floor(g.x - .5 * mod(row, 2.)) + .5 + .5 * mod(row, 2.), row); vec2 r = vec2(g.x - c.x, (g.y - c.y) * .62); if (length(r * vec2(1.10, 1.)) < .78 && -float(j) * 0. + row > best) { best = row; at = r; id = hash(c + 5.); } }   // the lower row lies on the one above it
  float tip = length(at * vec2(1.10, 1.)) / .78, ridge = exp(-abs(at.x) * 16.) * (1. - tip); k.slope = vec2(at.x * 1.1, -at.y * .9) * clear;
  k.base = mix(vec3(.004, .050, .020), vec3(.030, .235, .075), smoothstep(.15, .95, tip) * (.65 + .5 * id)) * (1. - .88 * smoothstep(.86, .99, tip)) + vec3(.05, .16, .04) * ridge; k.base = mix(vec3(.004, .036, .016), k.base, .35 + .65 * clear); k.gloss = 1.35; k.rough = .4;
  float bind = max(smoothstep(px, -px, s.ed - .040), line(s.ed - .062, .005, px)); k.base = mix(k.base, vec3(.86, .47, .10), bind); k.metal = bind; k.rough = mix(.4, .26, bind); k.slope *= 1. - bind; k.ink = vec3(1., .62, .17); k.inkMetal = .45;
#elif STYLE == 4   // the deep: wet skin, suckers along the edges, and a light that is not of this world
  vec3 c = cells(uv * 13. + fl + 1.2 * vec2(noise(uv * 7. + fl), noise(uv.yx * 7. - fl))); float skin_ = smoothstep(.0, .22, c.y), mood = fbm(s.b.xy * 2.1 + s.b.zx * 1.3 + 5.);
  k.base = mix(vec3(.004, .020, .024), mix(vec3(.010, .082, .080), vec3(.055, .030, .085), smoothstep(.42, .62, mood)), skin_ * (.55 + .6 * c.z)); k.slope = vec2(noise(uv * 26. + fl) - .5, noise(uv.yx * 26. - fl) - .5) * .20 * clear; k.gloss = 1.3; k.rough = .35;
  float t = (fract(s.along * 7. + .5) - .5) / 7., r = length(vec2(t, s.ed - .062)), cup = smoothstep(px, -px, r - .043) * smoothstep(-.004, .03, s.ed), hole = smoothstep(.020 + px, .020 - px, r); cup *= max(clear, .15);
  k.base = mix(k.base, mix(vec3(.46, .25, .34), vec3(.05, .012, .035), max(hole, smoothstep(.034, .044, r))), cup); k.slope = mix(k.slope, vec2(0.), cup); k.glow = vec3(.16, 1., .42) * pow(1. - skin_, 3.) * smoothstep(.50, .66, noise(uv * 5. + fl)) * .20 * clear * (1. - cup);
  k.ink = vec3(.12, .22, .14); k.light = vec3(.36, 1., .46) * .92; k.halo = .24;
#elif STYLE == 5   // steam: brushed brass in a copper frame with rivets
  float brush = noise(vec2(uv.x * 7., uv.y * 150.) + fl) * .6 + noise(vec2(uv.x * 19., uv.y * 330.)) * .4, old = smoothstep(.50, .74, fbm(s.b.xy * 3.1 + s.b.zx * 2.3));
  float frame = smoothstep(px, -px, s.ed - .074), cutd = line(s.ed - .074, .007, px), t = (fract(s.along * 8. + .5) - .5) / 8., r = length(vec2(t, s.ed - .038)), nail = smoothstep(px, -px, r - .017), under = smoothstep(.026, .016, r) * (1. - nail);
  float R = length(uv), w = atan(uv.y, uv.x), gear = max(line(R - .200 - .016 * smoothstep(-.35, .35, sin(w * 14.)), .0055, px), line(R - .165, .0035, px)) * (1. - frame) * clear;
  k.base = mix(vec3(.52, .29, .075), vec3(.44, .150, .060), frame) * (.55 + .70 * brush) * (1. - .55 * max(cutd, gear)) * (1. - .6 * under); k.base = mix(k.base, vec3(.86, .56, .20), nail); k.metal = 1. - .55 * old * (1. - nail) * (.4 + .6 * frame); k.base = mix(k.base, vec3(.10, .27, .22), old * .45 * (1. - nail) * (.35 + .65 * frame));
  k.rough = .34; k.gloss = .5; k.slope = vec2(0., (brush - .5) * .10); vec2 grad = vec2(dFdx(r), dFdy(r)); k.slope += nail * (r / .017) * .9 * normalize(uv + 1e-4); k.ink = vec3(.022, .013, .008);
#elif STYLE == 6   // elves: sapphire with a golden vine
  float a = smoke(s.deep, 2.2), veil = pow(1. - abs(2. * a - .94), 5.), lit = smoothstep(.34, .74, fbm(s.deep.zy * 1.5));
  k.base = mix(vec3(.003, .008, .050), vec3(.008, .045, .205), lit) + vec3(.05, .13, .30) * veil * .55; k.gloss = 1.1;
  float u = s.along * 5., stem = .056 + .015 * sin(u * 6.283), side = sign(sin(u * 6.283 + 1.2)); vec2 e = vec2((fract(u * 2. + .3) - .5) / 10., s.ed - stem - side * .021); float tilt = side * .75; e = mat2(cos(tilt), -sin(tilt), sin(tilt), cos(tilt)) * e;
  float leaf = smoothstep(px, -px, (abs(e.y) - .0105 * (1. - pow(abs(e.x) / .025, 2.)))) * step(abs(e.x), .025), vine = max(line(s.ed - stem, .0045, px), leaf) * mix(.0, 1., clear); vine = max(vine, line(s.ed - .014, .0045, px));
  k.base = mix(k.base, vec3(.95, .58, .15), vine); k.metal = vine; k.rough = mix(.45, .25, vine); k.ink = vec3(1., .68, .22); k.inkMetal = .45;
#elif STYLE == 7   // necromancers: old bone, with cracks, and numbers scratched in it
  vec2 w = uv + .05 * vec2(noise(uv * 9. + fl), noise(uv.yx * 9. - fl)); vec3 c = cells(w * 4.6 + fl); float where_ = smoothstep(.36, .56, noise(uv * 3.3 + fl)), crack = smoothstep(.055, .0, c.y) * where_, thin = smoothstep(.05, 0., cells(w * 11. - fl).y) * smoothstep(.5, .7, noise(uv * 5. - fl)) * .5, stain = fbm(s.b.xy * 2.6 + s.b.zx * 1.9), pore = smoothstep(.70, .86, noise(uv * 62. + fl));
  crack = max(crack, thin) * mix(.25, 1., clear); k.base = mix(vec3(.56, .46, .30), vec3(.27, .175, .085), smoothstep(.32, .66, stain)) * (.86 + .28 * noise(vec2(uv.x * 60., uv.y * 8.) + fl)); k.base *= mix(.42, 1., smoothstep(-.02, .10, s.ed + .03 * noise(uv * 21.))); k.base = mix(k.base, vec3(.055, .028, .014), clamp(crack + pore * .35 * clear, 0., 1.));
  k.slope = vec2(noise(uv * 33. + fl) - .5, noise(uv.yx * 33. - fl) - .5) * .28; k.gloss = .55; k.rough = .8; k.ink = vec3(.075, .006, .005);
#elif STYLE == 8   // ice: cracks inside it, frost on its edges
  float depth = fbm(s.deep.xy * 1.6 + s.deep.zx * 1.2); k.base = mix(vec3(.030, .150, .300), vec3(.20, .46, .62), smoothstep(.28, .70, depth));
  vec2 q = vec2(dot(s.deep, vec3(.8, .3, -.5)), dot(s.deep, vec3(-.2, .9, .4))); float c1 = smoothstep(.045, 0., cells(q * 2.6 + 11. + .25 * noise(q * 8.)).y), c2 = smoothstep(.05, 0., cells(uv * 3.4 + fl + .2 * noise(uv * 9.)).y) * smoothstep(.45, .6, noise(uv * 3. + fl)), frost = smoothstep(.055, .0, s.ed - .045 * noise(uv * 30. + fl)) * (.55 + .45 * noise(uv * 90.));
  k.base = mix(k.base, vec3(.78, .90, .97), clamp(c1 * .55 + c2 * .75 * clear + frost * .85, 0., 1.)); k.glow = k.base * vec3(.05, .075, .095); k.gloss = 2.0; k.rough = .25; k.slope = vec2(noise(uv * 11. + fl) - .5, noise(uv.yx * 11. - fl) - .5) * .20; k.ink = vec3(.004, .022, .085);
#elif STYLE == 9   // hell: black rock with fire in its cracks
  vec2 w = uv + .06 * vec2(noise(uv * 8. + fl), noise(uv.yx * 8. - fl)); vec3 c = cells(w * 6.4 + fl), c2 = cells(w * 15. - fl); float heat = smoothstep(.25, .70, noise(uv * 3.6 + fl)), open_ = exp(-c.y / mix(.035, .10, heat)), fine_ = exp(-c2.y / .05) * heat * .4, rim_ = exp(-max(s.ed, 0.) / .022) * (.35 + .65 * noise(vec2(s.along * 14., fl)));
  float fire = max(max(open_ * (.45 + .55 * heat), fine_) * clear, rim_); k.base = vec3(.030, .025, .024) * (.6 + .8 * c.z) * (.7 + .6 * noise(uv * 48. + fl)); k.slope = vec2(noise(uv * 24. + fl) - .5, noise(uv.yx * 24. - fl) - .5) * .8; k.gloss = .6; k.rough = .9;
  k.glow = mix(vec3(.85, .06, .004), vec3(1.5, .62, .10), smoothstep(.35, .95, fire)) * fire * fire * 1.7; k.ink = vec3(.30, .10, .02); k.light = vec3(1.25, .62, .13); k.halo = .34;
#elif STYLE == 10   // space: a nebula, and stars at 2 depths
  vec3 q = s.deep * 1.1; float a = smoke(q, 3.0), b = smoke(q.zxy + 4., 2.4), arm = smoothstep(.36, .70, a), core = smoothstep(.52, .78, a) * smoothstep(.40, .7, b);
  k.base = vec3(.006, .005, .016); k.glow = mix(vec3(.10, .022, .26), vec3(.015, .13, .34), smoothstep(.36, .64, b)) * arm * .85 + vec3(.85, .22, .50) * core * .38;
  for (int j = 0; j < 2; j++) { vec2 g = (j == 0 ? uv : uv + s.deep.xy * .35) * (j == 0 ? 11. : 19.) + fl * float(j + 1), i = floor(g); float h = hash(i + 9.); vec2 c = fract(g) - .5 - .6 * (vec2(fract(h * 91.7), fract(h * 47.3)) - .5); float r = length(c) / (j == 0 ? 11. : 19.), big = step(.70, h) * (h - .55) * 2.2; k.glow += mix(vec3(.65, .78, 1.), vec3(1., .86, .66), fract(h * 13.)) * big * clear * (exp(-r * r / (.000028 + px * px * .3)) * 1.3 + (j == 0 && h > .92 ? exp(-min(abs(c.x), abs(c.y)) * 40.) * exp(-r * 60.) * .7 : 0.)); }
  k.glow += (.5 + .5 * cos(6.283 * (s.b.x * .7 + s.b.y * .5 + vec3(0., .33, .67)))) * line(s.ed - .022, .0055, px) * .55; k.gloss = 1.0; k.ink = vec3(.88, .90, .98); k.light = vec3(.10, .12, .18); k.halo = .0;
#endif
  return k;
}
#endif
