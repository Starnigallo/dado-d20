#version 300 es
precision highp float;
// light, fire, smoke, lightning, and what lies in front of the die, over the picture of the box. The colors are those of the screen. Alpha 0 adds light
@LIGHT@
uniform sampler2D uCutA, uCutB; uniform vec2 uAtlas; uniform float uNow;
in vec2 vAt; in vec4 vCol; flat in vec4 vHow; out vec4 O;
float fbm(vec2 p) { return noise(p) * .55 + noise(p * 2.1 + 7.3) * .29 + noise(p * 4.3 + 3.1) * .16; }
vec2 here() { return vec2(gl_FragCoord.x * uPx - uMid.x, uMid.y - (uSize.y - gl_FragCoord.y) * uPx); }   // the place on the screen, from the middle of the box
float open() { return smoothstep(uPx, -uPx, around4(here(), uHalf, 10.)); }   // 1 in the opening of the box, 0 on its rim
vec3 shown(vec3 base, vec3 n, vec3 p, float ao, float gloss, float tight) {   // the same light as in the picture of the box
  vec3 l, v = vec3(0, 0, 1); float lit = lamp(p, l); vec3 c = base * (MOON * (max(dot(n, l), 0.) * lit * KEY * 1.25 + SOFT * ao * (1. - .25 * uDim)) + fires(p, n, .28) * ao);
  c += gloss * ao * (MOON * lit * .8 * pow(max(dot(n, normalize(l + v)), 0.), tight) + mix(vec3(.012, .010, .009), vec3(.085, .090, .105), smoothstep(-.5, .8, n.y)) * (1. - .7 * uDim));
  for (int i = 0; i < 3; i++) if (uLit[i].w > 0.) c += gloss * ao * uLitC[i] * .4 * pow(max(dot(n, normalize(normalize(uLit[i].xyz - p) + v)), 0.), tight);
  vec2 z = here() / (uHalf + 40.); return c * max(1. - (.24 + .34 * uDim) * dot(z, z), .05);
}
float rod(vec2 p, vec2 a, vec2 b) { p -= a; b -= a; return length(p - b * clamp(dot(p, b) / dot(b, b), 0., 1.)); }
float lines20(vec2 p) {   // how far a place is from the lines of a d20 that shows a face, 1 high from its middle to its top. It is the same 6 times over, so 1 slice is enough
  float a = abs(mod(atan(p.x, p.y) + 1.0471976, 2.0943951) - 1.0471976); p = length(p) * vec2(sin(a), cos(a)); const vec2 A = vec2(0., 1.), B = vec2(.8660254, .5), C = vec2(0., .62);
  return min(min(rod(p, A, B), rod(p, C, B * .31)), min(rod(p, C, A), rod(p, C, B)));
}
void main() {
  int kind = int(vHow.x + .5); vec2 q = vAt; float r = length(q), a = vCol.a; vec3 c = vCol.rgb;
  if (kind == 0) { float i = exp(-r * r * 5.) * .75 + .25 * pow(max(1. - r, 0.), 2.); O = vec4(c * i * a * step(r, 1.), 0.); }                                       // a soft light
  else if (kind == 1) { float i = exp(-q.y * q.y * 9.) * smoothstep(1., .55, abs(q.x)) * mix(.10, 1., q.x * .5 + .5); O = vec4((c * i + vec3(i * i * i * .6)) * a, 0.); }   // a spark with a tail
  else if (kind == 2) { float w = vHow.y, d = (r - 1. + w * 2.) / w, i = exp(-d * d * 2.) + .35 * exp(-max(1. - w * 2. - r, 0.) * 7.) * step(r, 1. - w * 2.); O = vec4(c * i * a * smoothstep(1., .97, r), 0.); }   // a ring that spreads
  else if (kind == 3) { float n = fbm(q * 1.5 + vHow.y * 17. + vec2(0., -vHow.z * .6)), i = smoothstep(1., .15, r + (n - .5) * 1.3) * a; O = vec4(c * i * (.55 + .75 * n), i); }   // smoke and dust
  else if (kind == 4) {                                                                                                                                               // a tongue of fire: hot in the middle, and red at the end of its life
    float n = fbm(q * 1.35 + vHow.y * 23. + vec2(0., vHow.z * 2.2)), d = r + (n - .45) * 1.25, i = smoothstep(1., .12, d), heat = clamp(i * 1.22 - vHow.z * .95, 0., 1.) * min(.55 + vHow.z * 4., 1.);
    vec3 f = mix(vec3(.55, .06, .01), vec3(1., .36, .04), smoothstep(0., .35, heat)); f = mix(f, vec3(1., .78, .28), smoothstep(.3, .7, heat)); f = mix(f, vec3(1., .97, .82), smoothstep(.76, 1.05, heat)); O = vec4(f * c * i * a, i * a * .62);
  }
  else if (kind == 5) { float v = q.y * q.y, i = exp(-v * 90.) * 1.3 + exp(-v * 14.) * .55 + exp(-v * 3.) * .16 * (1. - abs(q.y)); O = vec4((c * i + vec3(exp(-v * 130.))) * a, 0.); }          // lightning
  else if (kind == 6) { float n = .62 + .38 * noise(vec2(q.x * 7. + vHow.y, uNow * .8)) * noise(vec2(q.x * 19. - vHow.y, 3. - uNow * .5)) * 2., i = pow(max(1. - abs(q.x), 0.), 1.6) * n * smoothstep(1., .72, abs(q.y)); O = vec4(c * i * a, 0.); }   // a shaft of light
  else if (kind == 7) { float y = q.y, f = pow(max(1. - q.x, 0.), 1.8), e = (y - .965) / .03; O = vec4((c * y * y * .42 + (c + .5) * exp(-e * e) * 1.25 * smoothstep(1., .985, y)) * f * a, 0.); }   // the trail of a blade, from its middle to its point: x is its age
  else if (kind == 8 || kind == 9) {                                                                                                                                  // a sword, or its shadow
    vec2 at = vAt / uAtlas; vec3 A = texture(uCutA, at).rgb, B = texture(uCutB, at).rgb; float wide = length(vec2(dFdx(vAt.y), dFdy(vAt.y))), in_;
    if (kind == 9) { in_ = smoothstep(-5., 6., (B.r - .5) * 24.); O = vec4(0., 0., 0., in_ * a * open()); return; }
    in_ = clamp((B.r - .5) * 24. / max(wide, .6) + .5, 0., 1.); vec2 xy = A.xy * 2. - 1.; float nz = sqrt(max(1. - dot(xy, xy), 0.)), d = dot(vec3(xy, nz), vHow.yzw); bool metal = B.b > .3 && B.b < .5;
    float up = clamp(d, 0., 1.); vec3 s = metal ? vec3(.27, .28, .31) + vec3(.47, .47, .48) * up + vec3(1., .97, .9) * pow(up, 9.) * .55 : B.b > .9 ? vec3(.8, .95, 1.) : vec3(.20, .11, .06) * (.4 + up); O = vec4((s * (.35 + .65 * B.g) + c) * in_ * a, in_ * a);
  }
  else if (kind == 10) { vec2 k = abs(q); float i = max(1. - k.x, 0.) * exp(-k.y * 26.) + max(1. - k.y, 0.) * exp(-k.x * 26.) + exp(-r * r * 22.); O = vec4(c * i * i * a, 0.); }          // a glint
  else if (kind == 12 || kind == 13) {                                                                                                                                // a carved part in front of the die: its turn, its mirror and its height
    vec2 at = vAt / uAtlas; vec3 A = texture(uCutA, at).rgb, B = texture(uCutB, at).rgb; float wide = length(vec2(dFdx(vAt.x), dFdy(vAt.x))), in_ = clamp((B.r - .5) * 24. / max(wide, .6) + .5, 0., 1.), k = B.b; if (kind == 12) in_ *= open(); if (in_ <= 0.) discard;
    vec2 m = A.xy * 2. - 1.; m.x *= vHow.z; float C = cos(vHow.y), S = sin(vHow.y); m = vec2(m.x * C - m.y * S, m.x * S + m.y * C); vec3 n = normalize(vec3(m * 1.55, sqrt(max(1. - dot(m, m), .02)))), w = texture(uOak, gl_FragCoord.xy / uSize).rgb; w *= w;
    vec3 p = vec3(here() * (uDist + uDeep - vHow.w) / uDist, vHow.w + A.z * 50.), base = k < .1 ? w * vec3(1.06, .94, .84) : k < .3 ? w * .36 : k < .5 ? STEEL : k < .7 ? uBone * (.72 + .9 * w.r) : uFlesh * (.85 + .5 * w.r); float gloss = k < .3 ? .05 : k < .5 ? 1. : k < .7 ? .10 : .55;
    vec3 c = k > .9 ? uEyes * (1.1 + .5 * n.z) : shown(base, n, p, B.g, gloss, k < .5 ? 26. : k < .7 ? 14. : 34.); O = vec4(film(c * vCol.rgb), 1.) * in_ * a;
  }
  else if (kind == 14) {                                                                                                                                              // half of a mouth of boards that shuts over the box, with an iron band: px from the middle, and px behind its lip
    float Y = vAt.y, side = vHow.y, u = vHow.z, in_ = open() * smoothstep(-1., 1., Y); bool lid = fract(vHow.x) > .1; if (lid && Y < 1.) { O = vec4(0., 0., 0., open() * mix(.62 * smoothstep(-.55 * u, 0., Y) * smoothstep(-.55 * u, 0., Y), 1., smoothstep(-1., 1., Y))); if (Y < -1.) return; } if (in_ <= 0.) discard; vec2 f = vec2(vAt.x, side * (Y + 6.)) * uDist / (uDist + uDeep) * .985, uv = vec2(uMid.x + f.x, uSize.y * uPx - uMid.y + f.y) / (uSize * uPx);
    vec3 w = texture(uOak, uv).rgb, n = vec3(0., -side * .75 * smoothstep(.20 * u, 0., Y), 1.); w *= w; float y = Y - 1.42 * u, b = abs(y) - .21 * u, band = smoothstep(.8, -.8, b), ao = mix(1., .45, smoothstep(7., 0., abs(b)) * (1. - band)); vec2 rv = vec2(mod(vAt.x + .25 * u, .5 * u) - .25 * u, y) / (.088 * u); float rd = length(rv), nail = smoothstep(1.08, .95, rd);
    n.y += side * band * (smoothstep(-.06 * u, 0., y - .15 * u) - smoothstep(.06 * u, 0., y + .15 * u)) * .5; n = mix(n, vec3(rv.x, rv.y * side, .7), nail); vec3 base = mix(w, STEEL * (.55 + .5 * noise(vAt * .16)), band); ao *= mix(1., .5, band * (1. - nail) * smoothstep(1.7, 1.05, rd));
    if (lid) { base = mix(base, STEEL * (.17 + .20 * noise(vAt * .16) + .16 * nail), band); float R = 1.02 * u, d = (lines20(vec2(vAt.x, side * Y) / R) - .036) * R, m = smoothstep(.7, -.7, d); vec2 g = vec2(dFdx(d), dFdy(d)); g /= length(g) + 1e-4; ao *= mix(1., .42, smoothstep(6., 0., d) * (1. - m)); n = mix(n, vec3(g * .85 * smoothstep(-2.6, -.2, d), 1.), m); base = mix(base, STEEL * (.60 + .4 * noise(vAt * .16)), m); band = mix(band * .42, .62, m); }   // the iron d20 over the gap
    O = vec4(film(shown(base, normalize(n), vec3(here(), uDeep), ao, .05 + .75 * band, 20.) * vCol.rgb), 1.) * in_ * a;
  }
  else if (kind == 15) {                                                                                                                                              // an eye: where it looks, and how far it is open
    float y = q.y - .10 * q.x, k = length(vec2(q.x, y / (.50 * max(vHow.w, .02)))), in_ = smoothstep(1.02, .95, k) * open(); if (in_ <= 0.) discard; float sea = step(.1, fract(vHow.x)), big = mix(.40, .56, sea); vec2 e = q - vHow.yz * vec2(.40, .16); float s = length(e) / big, t = atan(e.y, e.x), rays = noise(vec2(t * 5., s * 2.)) * .6 + noise(vec2(t * 13., s * 4.)) * .4;
    vec3 g = mix(vec3(.52, .42, .17), vec3(.30, .05, .03), smoothstep(.45, 1.05, length(q * vec2(1., 1.5)))) * (.75 + .5 * noise(q * 9.)); g = mix(g, vec3(.030, .075, .070) * (.6 + noise(q * 11.)), sea); float vein = abs(noise(q * vec2(4., 9.) + 3.) - .5); g = mix(g, vec3(.42, .03, .02), smoothstep(.05, .0, vein) * smoothstep(.45, .9, length(q)) * .7);
    vec3 iris = c * (.30 + 1.25 * rays) * mix(1.35, .55, s); g = mix(g, iris, smoothstep(1.04, .96, s)); g *= 1. - .75 * smoothstep(.14, .0, abs(s - 1.)); g = mix(g, vec3(.003), smoothstep(1.12, .88, length(mix(vec2(e.x / .070, e.y / .37), vec2(e.x / .30, (e.y - .9 * e.x * e.x) / .10), sea))));
    g *= mix(.22, 1., smoothstep(1., .50, k)) * mix(.45, 1., smoothstep(.50 * vHow.w, -.1, y)); g += vec3(.9) * smoothstep(.085, .035, length(q - vec2(-.17, .17 * vHow.w))) + vec3(.25) * smoothstep(.05, .01, length(q - vec2(.20, -.10))); O = vec4(film(g), 1.) * in_ * a;
  }
  else if (kind == 16) { float i = smoothstep(1., .82, length(vec2(q.x, q.y / (.40 - .16 * q.x)))), m = smoothstep(.10, .02, abs(q.y)) * smoothstep(1., .6, abs(q.x)); O = vec4(c * (.62 + .38 * vHow.y + .25 * q.y) * (1. - .35 * m), 1.) * i * a; }          // a feather, or a chip
  else if (kind == 17) { float i = smoothstep(1., .93, r), e = smoothstep(.55, .98, r); O = vec4(c * (e * .85 + .12) + vec3(1.) * smoothstep(.26, .08, length(q - vec2(-.38, .42))) * .8, .10 + .35 * e) * i * a; }          // a bubble
  else if (kind == 18) { float n = fbm(q * 1.4 + vHow.y * 19. + vec2(0., vHow.z * 2.4)), i = smoothstep(1., .10, r + (n - .46) * 1.3); O = vec4((c * i + vec3(i * i * i * .35)) * a, 0.); }          // a wisp of cold light
  else { float s = abs(vHow.z), i = smoothstep(1., .92, r), e = smoothstep(.70, .80, r); vec3 g = mix(vec3(.96, .70, .22), vec3(.58, .34, .06), e * .8) * (.45 + .75 * s + .5 * pow(max(dot(normalize(vec3(q, .9)), normalize(vec3(-.5, .6, .7))), 0.), 12.)); O = vec4(g * i * a, i * a); }   // a coin
}
