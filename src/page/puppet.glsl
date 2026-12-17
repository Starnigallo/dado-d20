#version 300 es
precision highp float;
// 1 carved part of a figure, turned and put in its place: its slope and height, the shade in its hollows, and what it is made of
uniform sampler2D uCutA, uCutB;
uniform vec2 uAtlas; uniform vec4 uTurn, uHow;   // uHow: its size in units of the figure, how far it stands out, 1 or -1 for a mirror, how strong its light is
in vec2 vAt;
layout(location = 0) out vec4 A; layout(location = 1) out vec4 B;
void main() {
  vec2 at = vAt / uAtlas; vec3 a = texture(uCutA, at).rgb, b = texture(uCutB, at).rgb; float wide = length(vec2(dFdx(vAt.x), dFdy(vAt.x))), in_ = clamp((b.r - .5) * 24. / max(wide, .6) + .5, 0., 1.);
  float z = a.z * uHow.x + uHow.y; in_ *= smoothstep(0., .02, z); if (in_ <= 0.) discard;   // what is still under the wood does not show
  vec2 n = a.xy * 2. - 1.; n.x *= uHow.z; n = vec2(n.x * uTurn.z - n.y * uTurn.w, n.x * uTurn.w + n.y * uTurn.z);
  float m = b.b, stuff = m < .4 ? m * 1.667 : m < .6 ? (.6 - m) * 3.333 : max(m - .8, 0.) * 5., skin = m < .8 ? max(m - .4, 0.) * 2.5 : (1. - m) * 5.;   // stored are wood 0, stained wood .2, steel .4, bone .6, flesh .8 and light 1
  A = vec4(n * .5 + .5, clamp(z, 0., 1.), in_); B = vec4(b.g, stuff > .83 ? mix(.34, 1., uHow.w) : stuff, skin, in_);
}
