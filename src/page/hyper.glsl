// THE D100. It is as large as the other dice, and larger inside than outside. Its shell is the shadow that a cube of 4 dimensions throws into our 3: a body with 12 faces, each a diamond. They are windows. Behind them such a cube turns through itself, and behind that lies another world, one for each look
#define HYPER 0
#if HYPER > 0
uniform vec4 uHy[2], uHv[32], uGly[6]; uniform vec3 uFig3[6]; uniform vec3 uFigHow[2];   // uHy: whether it is such a die, its time, how much it flashes, and how clear its number is. uFig3: where that number is, what is right and what is up on it, each as long as it is large. uFigHow: how deep in the other world it still is, how thick it is, and how much magic there is in the die while it rolls. uHv: the 16 corners of the cube, and how near each is in the 4th dimension. uGly: 3 figures: which, where, how large
#if STYLE == 1
const vec3 BEAM = vec3(.05, .85, 1.), BEAM2 = vec3(1., .04, .55), FIGURE = vec3(.62, 1., 1.05);
#elif STYLE == 2
const vec3 BEAM = vec3(.92, .88, .95), BEAM2 = vec3(1., .02, .03), FIGURE = vec3(1., .90, .88);
#elif STYLE == 3
const vec3 BEAM = vec3(1., .66, .20), BEAM2 = vec3(.12, .85, .32), FIGURE = vec3(1., .84, .42);
#elif STYLE == 4
const vec3 BEAM = vec3(.20, 1., .50), BEAM2 = vec3(.50, .16, .80), FIGURE = vec3(.80, 1., .74);
#elif STYLE == 5
const vec3 BEAM = vec3(1., .62, .22), BEAM2 = vec3(.80, .26, .08), FIGURE = vec3(1., .86, .56);
#elif STYLE == 6
const vec3 BEAM = vec3(1., .74, .30), BEAM2 = vec3(.25, .55, 1.15), FIGURE = vec3(1., .91, .64);
#elif STYLE == 7
const vec3 BEAM = vec3(.90, .84, .66), BEAM2 = vec3(.25, .95, .22), FIGURE = vec3(.84, 1., .76);
#elif STYLE == 8
const vec3 BEAM = vec3(.85, 1., 1.12), BEAM2 = vec3(.16, .55, 1.), FIGURE = vec3(1., 1.02, 1.06);
#elif STYLE == 9
const vec3 BEAM = vec3(1.35, .62, .12), BEAM2 = vec3(1.05, .10, .01), FIGURE = vec3(1.25, .96, .48);
#elif STYLE == 10
const vec3 BEAM = vec3(.66, .58, 1.25), BEAM2 = vec3(1., .36, .66), FIGURE = vec3(1., 1., 1.10);
#else
const vec3 BEAM = vec3(.80, .84, .98), BEAM2 = vec3(.26, .30, .44), FIGURE = vec3(1., .99, .96);
#endif
mat2 spun(float a) { float c = cos(a), s = sin(a); return mat2(c, -s, s, c); }
float stars(vec2 q, float t) { float s = 0.; for (int j = 0; j < 2; j++) { vec2 g = q * (j == 0 ? 5. : 9.) + float(j) * 5.3, i = floor(g); float h = hash(i + 9.); vec2 c = fract(g) - .5 - .6 * (vec2(fract(h * 91.7), fract(h * 47.3)) - .5); s += step(.62, h) * (h - .5) * 2. * exp(-dot(c, c) * 260.) * (.7 + .3 * sin(t * 3. + h * 90.)); } return s; }
float gear(vec2 q, float r, float teeth, float a, out float hub) { float d = length(q), w = atan(q.y, q.x) + a; float rim_ = r * (1. + .10 * smoothstep(-.25, .25, sin(w * teeth))); hub = smoothstep(.03, .0, abs(d - r * .78)) + smoothstep(.03, .0, abs(d - r * .28)); float spoke = smoothstep(.10, .07, abs(sin(w * 2.5)) * d / r * .5) + step(r * .72, d) + step(d, r * .32); return smoothstep(.02, -.02, d - rim_) * clamp(spoke, 0., 1.); }
vec3 beyond(vec2 q, float t) {   // the world behind the windows. Its middle is dark, for the number
  float R = length(q) + 1e-3, W = atan(q.y, q.x); vec2 u = q / R; vec3 c = vec3(0.);
#if STYLE == 1   // a tunnel of light that never ends
  float m = max(abs(q.x), abs(q.y)), z = .55 / m + t * .9, along = (abs(q.x) > abs(q.y) ? q.y : q.x) / m, w = .05 + .05 / (m + .2);
  float rings = smoothstep(w, 0., abs(fract(z * 1.5) - .5)), rails = smoothstep(.10, 0., abs(fract(along * 2.5) - .5)); vec3 hue = mix(BEAM2, BEAM, .5 + .5 * sin(z * 1.1)); c = vec3(.004, .005, .018) + hue * (rings * .85 + rails * .40 + exp(-abs(fract(z * .5) - .5) * 14.) * .5) * smoothstep(.06, .75, m);
#elif STYLE == 2   // an eclipse in the mist, with blood that runs from it
  float e = R - .56, ray = fbm(u * 2.6 + vec2(t * .10, -t * .07) + R * .35), mist = fbm(q * 1.5 + vec2(t * .12, 0.)); c = vec3(.030, .001, .003) + vec3(.34, .006, .012) * mist * mist * 1.5;
  c += vec3(1.3, .10, .06) * exp(-max(e, 0.) * 5.2) * smoothstep(-.03, .02, e) * (.35 + 1.25 * ray) + vec3(1.2, .85, .75) * exp(-e * e * 900.); c *= mix(.16, 1., smoothstep(-.03, .03, e)); c += vec3(.5, .01, .02) * smoothstep(.62, .9, noise(vec2(q.x * 7., q.y * .9 + t * .35))) * smoothstep(.2, -1.1, q.y) * .7;
#elif STYLE == 3   // a portal: 3 arms of magic that turn, in a ring of runes
  float arm = .5 + .5 * sin(W * 3. + 5.5 * log(R) - t * 1.7 + 2.2 * fbm(q * 2.2 + t * .2)); c = vec3(.002, .016, .008) + mix(vec3(.02, .36, .13), vec3(1., .66, .18), arm * arm * arm) * pow(arm, 2.2) * smoothstep(.16, .72, R) * smoothstep(1.9, .7, R) * .95;
  float ring = smoothstep(.16, .14, abs(R - .98)); vec2 g = vec2((W + t * .16) / 6.2832 * 22., (R - .84) / .28), l = vec2(fract(g.x) - .5, g.y - .5); float h1 = hash(vec2(floor(g.x), 3.)), h2 = hash(vec2(floor(g.x), 8.)), up = h1 > .5 ? 1. : -1., rune = max(smoothstep(.085, .045, abs(l.x + .16)), step(-.17, l.x) * step(l.x, .24) * max(smoothstep(.085, .045, abs(l.y - (.28 - h2 * .5) - up * (l.x + .16))), step(.35, h2) * smoothstep(.085, .045, abs(l.y - (.28 - h1 * .6) + up * (l.x + .16))))) * smoothstep(.42, .38, abs(l.y)); c = mix(c, vec3(.004, .020, .010) + vec3(1., .72, .24) * (rune * .95 + smoothstep(.018, .0, abs(abs(R - .98) - .15))), ring);
#elif STYLE == 4   // something looks back
  vec2 e = q - .13 * vec2(sin(t * .71) + .5 * sin(t * 1.9), .8 * cos(t * .53)); float r = length(e), w = atan(e.y, e.x), lid = .86 * (1. - .28 * q.x * q.x) * (1. - .97 * exp(-pow((fract(t * .145 + .5) - .5) * 26., 2.)));
  float fibre = noise(vec2(w * 9.55, r * 3.)) * .6 + noise(vec2(w * 19.1, r * 7. + 4.)) * .5, slit = smoothstep(.03, -.03, abs(e.x) - .33 * sqrt(max(1. - e.y * e.y / .56, 0.))); vec3 iris = mix(vec3(.75, .85, .08), vec3(.02, .36, .22), smoothstep(.30, .82, r)) * (.25 + 1.1 * fibre) * (1. - .8 * smoothstep(.72, .84, r));
  float vein = pow(1. - abs(2. * fbm(q * 2.6 + 4.) - .94), 9.); c = mix(iris * (1. - .97 * slit), vec3(.20, .24, .19) * (.6 + .3 * fibre) + vec3(.45, .01, .03) * vein, smoothstep(.80, .87, r)); c += vec3(.9, 1., .9) * exp(-dot(e - vec2(-.36, .40), e - vec2(-.36, .40)) * 150.);
  float skin_ = fbm(q * 5. + 2.), shut = smoothstep(-.03, .05, abs(q.y) - lid); c = mix(c * smoothstep(.06, -.22, abs(q.y) - lid), vec3(.008, .050, .050) + vec3(.03, .07, .08) * skin_ + vec3(.10, .03, .10) * exp(-abs(abs(q.y) - lid) * 16.), shut);
#elif STYLE == 5   // a clockwork as deep as one can see
  c = vec3(.050, .018, .006) + vec3(.55, .17, .03) * exp(-R * R * .9) * (.6 + .6 * fbm(q * 2. + vec2(0., -t * .5))); float h, h2, h3;
  for (int j = 0; j < 3; j++) { float k = float(j), s = 1.35 - .28 * k; vec2 p = q * s; float a = gear(p - vec2(-.98, .62), .74, 14., t * .42 + k, h), b = gear(p - vec2(.70, .96), .60, 11., -t * .535 + k * 2., h2), e = gear(p - vec2(.42, -1.02), .86, 16., t * .37 + k, h3), all = max(a, max(b, e)); p = spun(1.1 * k) * p; c *= 1. - .72 * smoothstep(.0, 1., gear(p - vec2(-.94, .55), .78, 14., t * .42 + k, h) + gear(p - vec2(.74, .89), .64, 11., -t * .535 + k * 2., h) + gear(p - vec2(.46, -1.09), .90, 16., t * .37 + k, h)); c = mix(c, mix(vec3(.26, .10, .025), vec3(1., .60, .20), k / 2.) * (.55 + .45 * noise(vec2(length(p) * 40., 1.)) ) * (.42 + .30 * k) * (1. - .55 * max(a * h, max(b * h2, e * h3))), all); q = spun(1.25) * q; }
  c *= mix(.20, 1., smoothstep(.18, .80, R));
#elif STYLE == 6   // a rose window of golden light in a night with northern lights
  float aur = fbm(vec2(q.x * 1.3 + t * .10, q.y * .55)), veil = smoothstep(.35, .75, aur) * (.5 + .5 * noise(vec2(q.x * 15. + t * .4, q.y * .6))); c = vec3(.004, .010, .050) + mix(vec3(.03, .22, .80), vec3(.06, .70, .60), noise(q * 1.4 + t * .1)) * veil * .75 + vec3(.8, .9, 1.) * stars(q, t);
  float a = abs(R - .78 - .22 * cos(W * 6. + t * .22)), b = abs(R - .78 + .22 * cos(W * 6. + t * .22)), d = abs(R - 1.06 - .12 * abs(sin(W * 6. - t * .22))); c += vec3(1., .70, .24) * (exp(-a * 55.) + exp(-b * 55.) + .8 * exp(-d * 60.) + .10 * exp(-min(a, b) * 9.)) * .95; c *= mix(.25, 1., smoothstep(.20, .66, R));
#elif STYLE == 7   // souls that go round in green fire
  vec2 p = spun(1.1 / (R + .35) + t * .20) * q; vec2 d = vec2(fbm(p * 2.1 + t * .16), fbm(p.yx * 2.1 - t * .13 + 5.)); float n = fbm(p * 2.3 + d * 2.9), fl = smoothstep(.40, .80, n); c = vec3(.008, .004, .016) + vec3(.13, .03, .22) * smoothstep(.25, .6, d.x) + mix(vec3(.05, .55, .08), vec3(.75, 1., .45), fl) * fl * 1.15;
  for (int j = 0; j < 5; j++) { float a = float(j) * 1.2566 + t * .33 + .3 * sin(t * .5 + float(j)); vec2 s = q - vec2(cos(a), sin(a)) * (.92 + .08 * sin(t + float(j) * 2.)); float r = length(s * vec2(1.12, .88)), eyes = min(length(s - vec2(-.075, .01)), length(s - vec2(.075, .01))), mouth = length((s + vec2(0., .115)) * vec2(1.3, .75)); c = mix(c, vec3(.55, .95, .50) * (.5 + .5 * smoothstep(.20, .0, r)) * smoothstep(.045, .062, eyes) * smoothstep(.032, .050, mouth), smoothstep(.20, .13, r) * .85); } c *= mix(.22, 1., smoothstep(.15, .72, R));
#elif STYLE == 8   // crystals that grow out of crystals, for ever
  c = mix(vec3(.004, .030, .085), vec3(.03, .20, .38), smoothstep(.2, 1.5, R)) * (.7 + .6 * fbm(q * 1.8)); for (int j = 0; j < 3; j++) { float z = fract(float(j) / 3. + t * .055), s = mix(2.6, .42, z), a = W + float(j) * .52 + t * .05; a = abs(mod(a, 1.0472) - .5236); vec2 p = vec2(cos(a), sin(a)) * R * s; float d = abs(p.y); for (int k = 1; k < 4; k++) { vec2 b = p - vec2(float(k) * .30, 0.); float l = clamp(dot(b, vec2(.5, .866)), 0., .34 - .07 * float(k)); d = min(d, length(b - vec2(.5, .866) * l)); } d = max(d, p.x - 1.25); c += vec3(.62, .90, 1.10) * (smoothstep(.026, .008, d) + .20 * exp(-max(d, 0.) * 16.)) * smoothstep(0., .25, z) * smoothstep(1., .70, z) * .95; } c *= mix(.30, 1., smoothstep(.12, .62, R));
#elif STYLE == 9   // the throat of hell
  float l = log(R) * 1.5; vec2 p = spun(.9 * log(R) + t * .25) * u; float n = fbm(p * 1.7 + vec2(l - t * 1.05, l * .6 + t * .4)), m = fbm(p * 3.6 + vec2(l * 1.4 - t * 1.7, 3. - l)), h = smoothstep(.28, .78, n * .72 + m * .36); c = mix(vec3(.030, .003, .001), vec3(.95, .085, .006), smoothstep(0., .5, h)); c = mix(c, vec3(1.5, .66, .10), smoothstep(.45, .85, h)); c = mix(c, vec3(1.6, 1.25, .62), smoothstep(.86, 1.05, h)); c *= smoothstep(.08, .82, R) * 1.05;
#elif STYLE == 10   // a black hole that swallows its star
  vec2 p = spun(.45) * q; float r = length(p), disc = length(p * vec2(1., 3.6)), sw = atan(p.y * 3.6, p.x) + 2.6 / (disc + .3) - t * .9, streak = noise(vec2(disc * 13., 0.)) * .5 + .7 * fbm(vec2(cos(sw), sin(sw)) * 1.6 + disc * 2.), hot = .55 + .65 * smoothstep(.9, -.9, p.x);
  c = vec3(.005, .003, .014) + (vec3(.18, .03, .34) * smoothstep(.35, .75, fbm(q * 1.2 + 3.)) + vec3(.02, .10, .26) * smoothstep(.4, .8, fbm(q * 1.5 + 9.))) * .9 + vec3(.9, .95, 1.1) * stars(q, t) * smoothstep(.5, .8, r); float shade = smoothstep(.50, .54, r); c *= shade;
  c += vec3(1.25, .58, .20) * hot * streak * (smoothstep(.16, .0, abs(r - .66)) * .85 + .25 * exp(-abs(r - .66) * 7.)) * shade + vec3(1.2, 1.05, .9) * exp(-pow((r - .55) * 42., 2.)) * hot; float front = smoothstep(.62, .80, disc) * smoothstep(1.9, 1.0, disc) * (p.y < 0. ? 1. : shade); c = mix(c, vec3(1.3, .62, .22) * hot * (.25 + streak), front * .80);
#else   // smoke that is drawn into a dark middle
  vec2 p = spun(1.5 / (R + .35) + t * .26) * q; vec2 d = vec2(fbm(p * 1.7 + t * .09), fbm(p.yx * 1.7 + 5.)); float n = fbm(p * 1.9 + d * 2.7), veil = pow(1. - abs(2. * n - .94), 5.); c = (vec3(.006, .007, .010) + vec3(.16, .18, .24) * smoothstep(.35, .8, n) + vec3(.55, .60, .74) * veil * .75) * smoothstep(.10, .85, R) + vec3(.8, .85, 1.) * stars(p * .8, t) * .5;
#endif
  return c;
}
float brim(int i, vec3 b, vec3 F) {   // how far a place on the shell is from the nearest edge
  float e = 9.; for (int k = 0; k < 6; k++) { vec3 N = uN[i * 12 + k]; float s = dot(N, b), g = dot(N, F); if (abs(g) < .999) e = min(e, (uK[i].z - abs(s)) / sqrt(1. - g * g)); } return e; }
float figureAt(int i, vec2 u) {   // how far inside a figure a place on the number of die i is
  float sd = -1.; for (int g = 0; g < 3; g++) { vec4 G = uGly[i * 3 + g]; if (G.x < 0.) break; vec2 a = (u - G.yz) / G.w; if (max(abs(a.x), abs(a.y)) < .49) { vec2 at = (vec2(mod(G.x, 5.), floor(G.x / 5.)) + vec2(a.x + .5, .5 - a.y)) / vec2(5., 4.); sd = max(sd, ((i == 0 ? textureLod(uNum, at, 0.).r : textureLod(uNum2, at, 0.).r) - .5) * .25 * G.w); } } return sd; }
vec2 onFigure(int i, vec3 o, vec3 d) { vec3 X = uFig3[i * 3 + 1], Y = uFig3[i * 3 + 2], N = cross(X, Y); float b = dot(N, d); vec3 q = o + d * (dot(uFig3[i * 3] - o, N) / (abs(b) < 1e-4 ? 1e-4 : b)) - uFig3[i * 3]; return vec2(dot(q, X), dot(q, Y)) / dot(X, X); }   // where a ray meets the number
vec3 stuff(vec2 u, float sd, float t) {   // what the numbers are made of: the same that lives in the die, and it never stands still
#if STYLE == 1   // light in a tube
  float beat = .92 + .08 * sin(t * 31.) * step(.93, noise(vec2(t * 2.3, 1.))), k = smoothstep(-.6, .6, sin(u.x * 4. + u.y * 5. - t * 1.5)); return (mix(BEAM, BEAM2 * 1.1, k) * .85 + vec3(.75) * smoothstep(.012, .045, sd)) * beat * (.90 + .10 * sin(u.y * 150. - t * 5.));
#elif STYLE == 2   // blood that runs down in it
  float n = noise(vec2(u.x * 17., u.y * 4.5 + t * .55)), m = fbm(vec2(u.x * 9., u.y * 5. + t * .35)); return mix(vec3(.42, .002, .008), vec3(1.25, .055, .05), smoothstep(.25, .75, m)) + vec3(1., .72, .68) * pow(n, 5.) * 1.1;
#elif STYLE == 3   // gold that is still liquid
  vec2 w = u * 5.5 + .8 * vec2(fbm(u * 5. + t * .16), fbm(u.yx * 5. - t * .13)); float n = fbm(w + vec2(0., -t * .22)); return mix(vec3(.62, .26, .025), vec3(1.25, .92, .40), smoothstep(.30, .66, n)) + vec3(1.2, 1.1, .8) * pow(max(1. - abs(2. * n - .98), 0.), 14.) * .8;
#elif STYLE == 4   // slime that glows and breathes
  vec3 c = cells(u * 13. + vec2(sin(t * .5), -t * .5)); return mix(vec3(.03, .42, .22), vec3(.72, 1.15, .50), smoothstep(.10, .55, c.x)) * (.86 + .22 * sin(t * 2.1 + u.x * 6.)) + vec3(.8, 1., .8) * smoothstep(.16, .05, length(vec2(c.x - .22, 0.))) * .35;
#elif STYLE == 5   // brass that glows with heat
  float n = noise(vec2(u.x * 9., u.y * 130.)) * .5 + noise(vec2(u.x * 23., u.y * 260.)) * .4, hot = smoothstep(.20, .75, fbm(u * 4. + vec2(0., -t * .45)) + .25 - u.y * .7); return mix(vec3(.72, .46, .16) * (.7 + .7 * n), vec3(1.35, .62, .14), hot) + vec3(1., .8, .45) * hot * hot * .25;
#elif STYLE == 6   // gold in which the northern lights are caught
  float a = smoothstep(.34, .66, fbm(vec2(u.x * 5. + t * .25, u.y * 1.8))); return mix(vec3(1.10, .78, .32), vec3(.50, .88, 1.35), a) * (.80 + .35 * noise(vec2(u.x * 26. + t * .6, u.y * 2.)));
#elif STYLE == 7   // souls: fire that is cold
  float n = fbm(vec2(u.x * 8., u.y * 5. - t * .95) + .6 * noise(u * 6. + t * .4)); return mix(vec3(.06, .46, .10), vec3(.92, 1.20, .68), smoothstep(.28, .64, n));
#elif STYLE == 8   // ice, with the light in its splinters
  vec3 c = cells(u * 9. + 4.); return mix(vec3(.24, .58, .95), vec3(.98, 1.08, 1.15), fract(c.z + .25 * sin(t * .7 + c.z * 20.))) + vec3(.9, 1., 1.1) * smoothstep(.07, .0, c.y) * .7;
#elif STYLE == 9   // lava under a crust that breaks
  vec3 c = cells(u * 10. + .5 * vec2(noise(u * 9. + t * .25), noise(u.yx * 9. - t * .2))); float crack = exp(-c.y * 7.), glow = .5 + .5 * fbm(u * 4. + t * .3); return mix(vec3(.72, .085, .008), vec3(1.55, 1.02, .36), clamp(crack * .95 + glow * .42, 0., 1.));
#elif STYLE == 10   // a piece of the nebula, full of stars
  float n = fbm(u * 5. + vec2(t * .12, -t * .07)), m = fbm(u.yx * 4. - t * .09 + 5.); return mix(vec3(.42, .26, 1.15), vec3(1.15, .62, 1.05), smoothstep(.3, .66, n)) + vec3(.55, .75, 1.1) * smoothstep(.45, .7, m) * .6 + vec3(1.) * stars(u * 4.5, t * 1.6) * 1.1;
#else   // smoke and quicksilver
  vec2 w = u * 4.5 + .9 * vec2(fbm(u * 4. + t * .14), fbm(u.yx * 4. - t * .12)); float n = fbm(w); return mix(vec3(.20, .22, .29), vec3(1.05, 1.06, 1.12), smoothstep(.30, .60, n));
#endif
}
vec3 figure(int i, vec3 o, vec3 d, vec3 c, float t) {   // the number of a d100. It lies in the glass of its window, and it is a piece of the world behind it: light falls from it into the deep, and flames of the same stuff lick round it
  vec2 u = onFigure(i, o, d); float sure = uHy[i].w, flash = uHy[i].z, deep = uFigHow[i].x; if (sure <= 0. || dot(u, u) > .9) return c;
  vec3 ray = mix(BEAM, BEAM2, .30), hurt = vec3(1., .05, .03); float red = uState[i].y, px = uPx / length(uFig3[i * 3 + 1]) * .75, sd = figureAt(i, u), ink = smoothstep(-px, px, sd) * sure; ray = mix(ray, hurt, red);
  float shafts = 0.; for (int k = 1; k < 8; k++) shafts += smoothstep(-.012, .012, figureAt(i, u * (1. + .085 * float(k) * (1. + 1.5 * deep)))) * (1. - float(k) / 8.); c += ray * shafts * sure * (.022 + .15 * deep + .12 * flash);
  vec2 lick = vec2(noise(u * vec2(13., 8.) + vec2(0., -t * 1.9)) - .5, -noise(u * vec2(15., 7.) + vec2(9., -t * 2.3))) * vec2(.060, .075); float aura = figureAt(i, u + lick); c += mix(ray, mix(BEAM2, hurt, red), smoothstep(-.02, -.09, aura)) * pow(smoothstep(-.095, -.005, aura), 3.) * sure * (1. - ink) * (.34 + .50 * flash + .3 * deep); c *= 1. - .80 * smoothstep(-.030, -.004, sd) * sure * (1. - ink);
  if (ink <= 0.) return c;
  vec2 g = vec2(figureAt(i, u + vec2(.018, 0.)), figureAt(i, u + vec2(0., .018))) - sd; float slant = dot(g / max(length(g), 1e-4), vec2(.55, -.83)) * smoothstep(.040, .016, sd); vec3 top = stuff(u, sd, t); top *= top * .30 + .42; top = mix(top, hurt * (.35 + .8 * max(top.r, max(top.g, top.b))), red);
  top = top * (1. + .55 * slant) + FIGURE * .22 * max(slant, 0.) + mix(mix(BEAM, FIGURE, .5), hurt, red) * smoothstep(.013, .004, abs(sd - .010)) * .42; top = top * (1. + .8 * flash) * (1. - .35 * deep) + uHotC * uState[i].x * .30;
  return mix(c, top * mix(.10, 1., smoothstep(-.001, .005 + px, sd)), ink);
}
vec3 magic(vec3 o, vec3 d, float t, float m) {   // what goes on in a die that rolls: 3 arms of light that whirl round its heart, sparks that are flung out, and lightning. When it lies still, all this falls together into 1 point, and out of that comes the number
  vec3 c = vec3(0.); float wide = mix(.10, 1., smoothstep(0., .8, m)), from = -dot(o, d); vec3 mid = o + d * from; float R = length(mid) / wide;
  for (int k = 0; k < 2; k++) {   // 2 whirls that cross
    float s1 = k == 0 ? 1. : -1., e = .62 + .22 * sin(t * .8 + float(k) * 2.), g = t * .55 * s1 + float(k) * 1.9; vec3 N = vec3(sin(e) * cos(g), sin(e) * sin(g), cos(e)), X = normalize(cross(N, vec3(.3, .9, .1))), Y = cross(N, X); float b = dot(d, N); vec3 q3 = (o - d * dot(o, N) / (abs(b) < .15 ? .15 * sign(b + 1e-5) : b)) / wide; vec2 q = vec2(dot(q3, X), dot(q3, Y)); float r = length(q) + .015, a = atan(q.y, q.x) * s1, turn = a * 3. + 7.5 * log(r) - t * 9.;
    float arm = pow(.5 + .5 * sin(turn), 7.), thread = pow(.5 + .5 * sin(turn * 2. + 2.5 * noise(q * 7.)), 16.); c += mix(mix(FIGURE, BEAM, .6), mix(BEAM, BEAM2, .75), smoothstep(.06, .55, r)) * (arm * (.25 + .95 * noise(vec2(a * 5., log(r) * 6. - t * 4.))) + thread * .55) * smoothstep(.84, .42, r) * smoothstep(.01, .10, r) * .95; }
  vec2 u = mid.xy / wide; float w = atan(u.y, u.x), l = length(u) + .02;
  for (int k = 0; k < 2; k++) { float n = k == 0 ? 13. : 19.; vec2 g = vec2(w / 6.2832 * n + (k == 0 ? t * .9 : -t * .6), log(l) * 3.2 - t * (k == 0 ? 2.6 : 3.7)), f = fract(g) - .5; float h = hash(vec2(mod(floor(g.x), n), floor(g.y)) + float(k) * 31.); f -= .5 * vec2(fract(h * 71.3) - .5, fract(h * 37.9) - .5); f *= vec2(l * 6.2832 / n, l / 3.2); c += mix(FIGURE, BEAM, .4) * step(.50, h) * exp(-dot(f * f, vec2(1100., 15000.))) * 2.6 * smoothstep(.95, .6, l) * smoothstep(.10, .38, l); }   // sparks
  for (int k = 0; k < 4; k++) { float beat = floor(t * 9. + float(k) * .37), h = hash(vec2(beat, float(k) * 7. + 1.)), on = step(.42, fract(h * 57.)); vec2 to = vec2(cos(h * 6.2832), sin(h * 6.2832)); float al = dot(u, to), off = dot(u, vec2(-to.y, to.x)) + (noise(vec2(al * 9., beat * 3.1 + float(k))) - .5) * .26 * smoothstep(0., .2, al) + (noise(vec2(al * 27., beat * 5.3)) - .5) * .07; c += on * mix(BEAM, FIGURE, .6) * (.0055 / (abs(off) + .0045)) * smoothstep(-.02, .05, al) * smoothstep(.80, .35, al) * .75; }   // lightning
  c += mix(FIGURE, BEAM, .35) * (exp(-R * R * 90.) * 1.3 + exp(-R * 7.5) * .24) * (.80 + .20 * sin(t * 23.) + .5 * (1. - smoothstep(0., .8, m)));   // its heart
  return c * smoothstep(0., .10, m); }
vec3 hyper(int i, vec3 p, vec3 n, vec3 v, vec3 shell, float ed, float fr) {
  float A = uB[i], t = uHy[i].y, flash = uHy[i].z, px = uPx / A * .75, sd = -1.; vec3 o = (p - uC[i]) / A, rd = -v;
  sd = figureAt(i, onFigure(i, vec3(0., 0., uDeep + uDist), rd));   // behind its number the other world steps back
  float clear = mix(1., smoothstep(-.012, -.100, sd), uHy[i].w * (1. - uFigHow[i].x));
  vec3 w = refract(rd, n, .965); vec2 q = (o.xy + w.xy * ((o.z + 1.8) / max(-w.z, .3))) * 1.22; vec3 c = beyond(q, t); c *= (.10 + .52 * smoothstep(0., .9, max(c.r, max(c.g, c.b)))) * mix(.16, 1., clear) * (1. + 1.7 * flash) * mix(.45, 1., smoothstep(.05, .30, ed));   // dark, and darker towards the frame: one looks into the deep
  for (int j = 0; j < 4; j++) for (int a = 0; a < 16; a++) {   // the 32 edges of the cube
    if (((a >> j) & 1) == 1) continue; vec4 P = uHv[i * 16 + a], Q = uHv[i * 16 + (a | (1 << j))]; vec3 e = Q.xyz - P.xyz, m = o - P.xyz; float ee = dot(e, e), eb = dot(e, w), me = dot(m, e), mb = dot(m, w), k = clamp((me - mb * eb) / max(ee - eb * eb, 1e-4), 0., 1.), s = max(eb * k - mb, 0.), d = length(m + w * s - e * k), near = mix(P.w, Q.w, k), r = .005 + .013 * near;
    vec3 hue = mix(BEAM2, BEAM, smoothstep(.15, .75, near)); float core = smoothstep(r + px, r - px, d); c = mix(c, hue * (.30 + .95 * sqrt(max(1. - d * d / (r * r), 0.))) * (.45 + .75 * near) * (1. + flash), core * mix(.0, 1., clear) * .92); c += hue * exp(-max(d - r, 0.) / (.022 + .03 * flash)) * (.03 + .10 * near) * (1. + 2.6 * flash) * (1. - core) * mix(.10, 1., clear);
  }
  float here = smoothstep(.90, .985, n.z) * uHy[i].w * (1. - uFigHow[i].x), pulse = .5 + .5 * sin(t * 2.6); c *= 1. - .86 * here * smoothstep(.05, .18, ed) * (1. - .45 * min(flash, 1.));   // the window with the number goes dark, so that one reads it
  if (here > 0.) {   // and all that window answers to the number: veins of its light run from it to the frame, and the frame glows
    vec2 e = onFigure(i, vec3(0., 0., uDeep + uDist), rd); vec2 k = e * 5.5 + .9 * vec2(noise(e * 7. + t * .5), noise(e.yx * 7. - t * .45)); float vein = pow(max(1. - abs(2. * noise(k) - 1.), 0.), 46.) + .55 * pow(max(1. - abs(2. * noise(k * 2.1 + 7.) - 1.), 0.), 40.); vec3 glow = mix(BEAM, vec3(1., .05, .03), uState[i].y);
    c += glow * here * (vein * (.42 + .8 * flash + .26 * pulse) * (.35 + .65 * smoothstep(.20, .05, ed) + .8 * smoothstep(-.11, -.02, sd)) + exp(-max(ed - .06, 0.) / .022) * (.20 + .14 * pulse + .6 * flash)); shell += glow * here * (.10 + .08 * pulse + .35 * flash); }
  float m = uFigHow[i].z; if (m > 0.) c = c * (1. - .55 * m) + magic(o, w, t, m);
  c = figure(i, vec3(0., 0., uDeep + uDist), rd, c, t);
  vec3 r = reflect(-v, n), see = around(p, r, .07); c = c * (1. - fr * .6) + see * fr * .55 * clear * (1. - .7 * here) + BEAM * .035 * smoothstep(.16, .09, ed);   // the glass of the window
  float open_ = smoothstep(.060 - px, .060 + px, ed); c *= mix(.30, 1., smoothstep(.060, .088, ed)); shell += BEAM * flash * .25; c = mix(shell, c, open_);
  return c;
}
#endif
