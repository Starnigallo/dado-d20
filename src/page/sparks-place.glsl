#version 300 es
layout(location = 0) in vec4 aAt; layout(location = 1) in vec4 aCol; layout(location = 2) in vec4 aHow;
uniform vec2 uScreen; out vec2 vAt; out vec4 vCol; flat out vec4 vHow;
void main() { vAt = aAt.zw; vCol = aCol; vHow = aHow; gl_Position = vec4(aAt.x / uScreen.x * 2. - 1., 1. - aAt.y / uScreen.y * 2., 0., 1.); }
