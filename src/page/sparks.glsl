#version 300 es
precision highp float;
// light, fire, smoke, lightning and swords, over the picture of the box. The colors are those of the screen. Alpha 0 adds light
uniform sampler2D uCutA, uCutB; uniform vec2 uAtlas; uniform float uNow;
in vec2 vAt; in vec4 vCol; flat in vec4 vHow; out vec4 O;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + 1.), f.x), f.y); }
float fbm(vec2 p) { return noise(p) * .55 + noise(p * 2.1 + 7.3) * .29 + noise(p * 4.3 + 3.1) * .16; }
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
    if (kind == 9) { in_ = smoothstep(-5., 6., (B.r - .5) * 24.); O = vec4(0., 0., 0., in_ * a); return; }
    in_ = clamp((B.r - .5) * 24. / max(wide, .6) + .5, 0., 1.); vec2 xy = A.xy * 2. - 1.; float nz = sqrt(max(1. - dot(xy, xy), 0.)), d = dot(vec3(xy, nz), vHow.yzw); bool metal = B.b > .5 && B.b < .83;
    float up = clamp(d, 0., 1.); vec3 s = metal ? vec3(.27, .28, .31) + vec3(.47, .47, .48) * up + vec3(1., .97, .9) * pow(up, 9.) * .55 : B.b > .83 ? vec3(.8, .95, 1.) : vec3(.20, .11, .06) * (.4 + up); O = vec4((s * (.35 + .65 * B.g) + c) * in_ * a, in_ * a);
  }
  else if (kind == 10) { vec2 k = abs(q); float i = max(1. - k.x, 0.) * exp(-k.y * 26.) + max(1. - k.y, 0.) * exp(-k.x * 26.) + exp(-r * r * 22.); O = vec4(c * i * i * a, 0.); }          // a glint
  else { float s = abs(vHow.z), i = smoothstep(1., .92, r), e = smoothstep(.70, .80, r); vec3 g = mix(vec3(.96, .70, .22), vec3(.58, .34, .06), e * .8) * (.45 + .75 * s + .5 * pow(max(dot(normalize(vec3(q, .9)), normalize(vec3(-.5, .6, .7))), 0.), 12.)); O = vec4(g * i * a, i * a); }   // a coin
}
