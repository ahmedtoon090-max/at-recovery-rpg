#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;

out vec4 fragColor;

void main() {
  vec2 pos = FlutterFragCoord().xy;
  vec2 uv = pos / max(uSize, vec2(1.0));
  float scan = 0.5 + 0.5 * sin(pos.y * 2.1 + uTime * 0.6);
  vec2 c = uv - 0.5;
  float vig = smoothstep(0.32, 0.78, length(c));
  float alpha = (1.0 - scan) * 0.08 + vig * 0.16;
  fragColor = vec4(0.02, 0.06, 0.04, alpha);
}
