#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform vec3 uAccent;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / max(uSize, vec2(1.0));
  vec2 edge = min(uv, 1.0 - uv);
  float border = 1.0 - smoothstep(0.0, 0.035, min(edge.x, edge.y));
  float sweep = 0.5 + 0.5 * sin((uv.x + uv.y) * 5.0 - uTime * 1.4);
  float alpha = border * (0.28 + 0.45 * sweep);
  vec3 col = mix(vec3(1.0), uAccent, 0.65);
  fragColor = vec4(col * alpha, alpha);
}
