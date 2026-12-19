#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform vec3 uPrimary;
uniform vec3 uSecondary;

out vec4 fragColor;

void main() {
  vec2 uv = (FlutterFragCoord().xy / max(uSize, vec2(1.0))) * 2.0 - 1.0;
  float d = length(uv);
  float ang = atan(uv.y, uv.x);
  float pulse = 0.88 + 0.12 * sin(uTime * 1.8 + ang * 3.0);
  float ring = exp(-pow((d - 0.62 * pulse) * 7.0, 2.0));
  float core = exp(-d * d * 4.5) * 0.55;
  vec3 col = mix(uPrimary, uSecondary, 0.5 + 0.5 * sin(ang * 2.0 + uTime));
  float alpha = clamp(ring * 0.75 + core, 0.0, 0.85);
  fragColor = vec4(col * alpha, alpha);
}
