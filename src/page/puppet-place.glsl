#version 300 es
uniform vec4 uRect, uWin, uTurn, uView; uniform vec3 uBig;   // its place in the atlas. Its left and top edge, pixels in 1 unit, mirror. The joint and the turn. The screen and its middle. Size, squeeze, and how the bottom of the box shrinks
out vec2 vAt;
void main() {
  vec2 c = vec2(gl_VertexID & 1, gl_VertexID >> 1); vAt = uRect.xy + c * uRect.zw;
  vec2 q = vec2((uWin.x + c.x * uRect.z / uWin.z) * uWin.w * uBig.y, uWin.y - c.y * uRect.w / uWin.z) * uBig.x; q = vec2(q.x * uTurn.z - q.y * uTurn.w, q.x * uTurn.w + q.y * uTurn.z) + uTurn.xy;
  vec2 s = uView.zw + vec2(q.x, -q.y) * uBig.z; gl_Position = vec4(s.x / uView.x * 2. - 1., 1. - s.y / uView.y * 2., 0., 1.);
}
