import 'package:flutter/material.dart';

/// The 7 visual evolution stages of the Seed 3D Evolving Orb.
class SeedOrbStage {
  const SeedOrbStage({
    required this.stageNumber,
    required this.minDays,
    required this.name,
    required this.subtitle,
    required this.coreColor,
    required this.auraColor,
    required this.ringCount,
    required this.particleCount,
    required this.affirmation,
  });

  final int stageNumber;
  final int minDays;
  final String name;
  final String subtitle;
  final Color coreColor;
  final Color auraColor;
  final int ringCount;
  final int particleCount;
  final String affirmation;
}

const List<SeedOrbStage> kSeedOrbStages = [
  SeedOrbStage(
    stageNumber: 1,
    minDays: 0,
    name: 'Seed Spark',
    subtitle: 'Obsidian-indigo sphere · warm amber core',
    coreColor: Color(0xFFF59E0B),
    auraColor: Color(0xFF4F46E5),
    ringCount: 0,
    particleCount: 16,
    affirmation: 'Every great reset begins with a single quiet spark.',
  ),
  SeedOrbStage(
    stageNumber: 2,
    minDays: 3,
    name: 'First Light',
    subtitle: 'Teal-cyan glow · 1 slow-orbiting light ring',
    coreColor: Color(0xFF2DD4BF),
    auraColor: Color(0xFF06B6D4),
    ringCount: 1,
    particleCount: 24,
    affirmation: 'The sharpest dopamine spike is passing. Stay steady.',
  ),
  SeedOrbStage(
    stageNumber: 3,
    minDays: 7,
    name: 'Emerald Pulse',
    subtitle: 'Emerald-aqua plasma · orbiting stardust',
    coreColor: Color(0xFF10E8A0),
    auraColor: Color(0xFF14B8A6),
    ringCount: 1,
    particleCount: 34,
    affirmation: 'One full week of clarity. Your mind is already lighter.',
  ),
  SeedOrbStage(
    stageNumber: 4,
    minDays: 14,
    name: 'Sapphire Sphere',
    subtitle: 'Electric sapphire aura · dual tilted rings',
    coreColor: Color(0xFF38BDF8),
    auraColor: Color(0xFF3B82F6),
    ringCount: 2,
    particleCount: 40,
    affirmation: 'Two weeks clean. Real energy and focus are returning.',
  ),
  SeedOrbStage(
    stageNumber: 5,
    minDays: 30,
    name: 'Amethyst Core',
    subtitle: 'Violet-magenta nebula · crystalline shards',
    coreColor: Color(0xFFC084FC),
    auraColor: Color(0xFF9333EA),
    ringCount: 2,
    particleCount: 48,
    affirmation: 'Thirty days. Old compulsive loops are visibly weakening.',
  ),
  SeedOrbStage(
    stageNumber: 6,
    minDays: 60,
    name: 'Solar Halo',
    subtitle: 'Molten gold shell · luminous twin halos',
    coreColor: Color(0xFFFBBF24),
    auraColor: Color(0xFFF97316),
    ringCount: 3,
    particleCount: 54,
    affirmation: 'Sixty days of emotional stability and calm self-command.',
  ),
  SeedOrbStage(
    stageNumber: 7,
    minDays: 90,
    name: 'Celestial Prism',
    subtitle: 'Diamond-gold & emerald · full harmonic rings',
    coreColor: Color(0xFF34D399),
    auraColor: Color(0xFFF5B942),
    ringCount: 3,
    particleCount: 64,
    affirmation: 'Ninety days. Deep neural rewiring achieved — keep guarding it.',
  ),
];

SeedOrbStage orbStageForDays(int days) {
  var current = kSeedOrbStages.first;
  for (final s in kSeedOrbStages) {
    if (days >= s.minDays) current = s;
  }
  return current;
}
