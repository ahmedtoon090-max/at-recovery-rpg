#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform vec2 uRot;
uniform float uPulse;
uniform vec3 uCoreColor;
uniform vec3 uAuraColor;

out vec4 fragColor;

float hash(vec3 p) {
  p = fract(p * 0.3183099 + 0.1);
  p *= 17.0;
  return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 x) {
  vec3 i = floor(x);
  vec3 f = fract(x);
  f = f * f * (3.0 - 2.0 * f);
  return mix(
    mix(mix(hash(i + vec3(0,0,0)), hash(i + vec3(1,0,0)), f.x),
        mix(hash(i + vec3(0,1,0)), hash(i + vec3(1,1,0)), f.x), f.y),
    mix(mix(hash(i + vec3(0,0,1)), hash(i + vec3(1,0,1)), f.x),
        mix(hash(i + vec3(0,1,1)), hash(i + vec3(1,1,1)), f.x), f.y),
    f.z
  );
}

float fbm(vec3 p) {
  float v = 0.0;
  float a = 0.5;
  for (int i = 0; i < 4; i++) {
    v += a * noise(p);
    p = p * 2.05 + vec3(0.4, -0.3, 0.2);
    a *= 0.5;
  }
  return v;
}

mat2 rot2(float a) {
  float c = cos(a);
  float s = sin(a);
  return mat2(c, -s, s, c);
}

void main() {
  vec2 uv = (FlutterFragCoord().xy - 0.5 * uSize) / max(min(uSize.x, uSize.y), 1.0);
  float radius = 0.34 * uPulse;
  float dist = length(uv);

  // Soft outer ambient halo around the 3D sphere
  float halo = exp(-pow(max(dist - radius * 0.85, 0.0) * 4.2, 2.0)) * 0.42;
  vec3 col = uAuraColor * halo;
  float alpha = clamp(halo, 0.0, 1.0);

  if (dist < radius) {
    float z = sqrt(max(radius * radius - dist * dist, 0.0));
    vec3 n = normalize(vec3(uv.x, uv.y, z));

    // Apply interactive 3D drag rotation
    vec3 rn = n;
    rn.xz = rot2(uRot.x + uTime * 0.35) * rn.xz;
    rn.yz = rot2(uRot.y) * rn.yz;

    // Volumetric flowing plasma inside the sphere
    float p1 = fbm(rn * 2.8 + vec3(uTime * 0.28, -uTime * 0.18, uTime * 0.14));
    float p2 = fbm(rn * 5.2 - vec3(uTime * 0.22, uTime * 0.31, -uTime * 0.15) + p1 * 1.4);
    float plasma = smoothstep(0.22, 0.85, p2);

    // 3D directional lighting + Fresnel rim glow + specular highlight
    vec3 lightDir = normalize(vec3(-0.45, -0.55, 0.72));
    float diff = max(dot(n, lightDir), 0.0);
    float fresnel = pow(1.0 - max(n.z, 0.0), 2.4);
    vec3 halfVec = normalize(lightDir + vec3(0.0, 0.0, 1.0));
    float spec = pow(max(dot(n, halfVec), 0.0), 36.0);

    vec3 deepBase = mix(vec3(0.03, 0.04, 0.08), uAuraColor * 0.45, plasma);
    vec3 coreGlow = uCoreColor * (0.45 + 0.85 * plasma) * (0.45 + 0.55 * diff);
    vec3 rimGlow = mix(uAuraColor, vec3(1.0), 0.35) * fresnel * 1.15;

    vec3 sphereCol = deepBase + coreGlow + rimGlow + vec3(1.0) * spec * 0.65;
    float edgeAA = smoothstep(radius, radius - 0.008, dist);
    col = mix(col, sphereCol, edgeAA);
    alpha = max(alpha, edgeAA);
  }

  fragColor = vec4(col, clamp(alpha, 0.0, 1.0));
}
