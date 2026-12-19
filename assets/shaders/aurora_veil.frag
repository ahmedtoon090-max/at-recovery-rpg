#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform vec3 uColorA;
uniform vec3 uColorB;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / max(uSize, vec2(1.0));
  float wave1 = sin(uv.x * 4.5 + uTime * 0.55) * 0.14;
  float wave2 = cos(uv.x * 7.2 - uTime * 0.38) * 0.08;
  float band = exp(-pow((uv.y - 0.32 - wave1 - wave2) * 4.2, 2.0));
  float shimmer = 0.55 + 0.45 * sin(uv.x * 9.0 + uTime * 0.9);
  vec3 col = mix(uColorA, uColorB, clamp(uv.x * 0.8 + shimmer * 0.2, 0.0, 1.0));
  fragColor = vec4(col * band * 0.55, band * 0.42);
}
