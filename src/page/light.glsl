// what the picture of the box and the things drawn over it have in common: the box, its lamp, the lights of a scene, and the film
uniform vec2 uSize, uMid, uHalf;   // the drawing in device px. The opening of the box: its middle from the top left and half its size, in CSS px
uniform float uPx, uDist, uDeep, uDim, uCold;   // CSS px in 1 device px, the eye over the rim, the depth of the box, the lamp that goes down in a scene, the light of a 1
uniform vec3 uLamp, uEyes, uFlesh, uBone;   // the lamp's place. The colors of eyes, flesh and bone
uniform vec4 uLit[3]; uniform vec3 uLitC[3];   // 3 lights: their place, their reach and their color
uniform sampler2D uOak;
#define MOON mix(vec3(1.), vec3(.50, .70, 1.16), min(uDim * 1.25, 1.))   // as it goes down, the lamp turns to moonlight
const float KEY = .46, SOFT = .15;   // how much the lamp and the room light the wood
const vec3 STEEL = vec3(.20, .21, .235);
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + 1.), f.x), f.y); }
float lamp(vec3 p, out vec3 l) {   // its light is strongest near the middle of the box, and fades to the corners
  l = uLamp - p; float d = length(l); l /= d; float k = uLamp.z / d; vec2 w = p.xy / uHalf - vec2(-.10, .08);
  return k * k * (1. - .55 * uCold) * (1. - uDim) * mix(.58, 1.42, exp(-dot(w, w) * 1.7));
}
vec3 fires(vec3 p, vec3 n, float soft) {   // the light that the 3 lights throw on a place
  vec3 c = vec3(0.);
  for (int i = 0; i < 3; i++) { vec3 d = uLit[i].xyz - p; float q = dot(d, d), r2 = uLit[i].w * uLit[i].w; if (r2 > 0.) c += uLitC[i] * mix(max(dot(n, d) / sqrt(q + 1.), 0.), 1., soft) * r2 / (q + r2 * .55) * exp(-q / (r2 * 4.)); }
  return c;
}
float around4(vec2 q, vec2 h, float r) { vec2 d = abs(q) - h + r; return length(max(d, 0.)) + min(max(d.x, d.y), 0.) - r; }
vec3 film(vec3 c) { c *= 1.18; c = (c * (2.51 * c + .03)) / (c * (2.43 * c + .59) + .14); return pow(clamp(c, 0., 1.), vec3(1. / 2.2)); }
