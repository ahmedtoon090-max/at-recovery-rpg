/// v6.0 "The Eclipse Chronicle" domain models & research-backed content catalogs:
/// - Milestone Chronicle Journal entries (UUID-merged across devices)
/// - 5 Named Shadow Bosses (Midnight Mirage, Boredom Leviathan, Stress Wraith,
///   Chaser Hydra, Doomscroll Siren)
/// - 30-Lesson Neuroscience & Dopamine Rewiring Codex
/// - 6 Offline Audio Rewiring & Grounding Scripts
/// - Energy-Matched Dopamine Menu & Perimeter Fortifications
/// - 90-Day Flatline & Withdrawal Weather Forecaster
library;

class MilestoneJournalEntry {
  const MilestoneJournalEntry({
    required this.id,
    required this.entryType,
    this.milestoneDay,
    required this.howCompleted,
    required this.hardestMoments,
    required this.whatWorked,
    required this.futureMessage,
    required this.mood,
    required this.energyLevel,
    required this.urgePeak,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.isDeleted = false,
  });

  final String id;
  /// 'milestone' | 'daily' | 'campfire'
  final String entryType;
  final int? milestoneDay;
  final String howCompleted;
  final String hardestMoments;
  final String whatWorked;
  final String futureMessage;
  final String mood;
  final int energyLevel;
  final int urgePeak;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;
  final bool isDeleted;

  String get displayTitle => milestoneDay != null
      ? 'Day $milestoneDay Milestone Scroll'
      : (entryType == 'campfire' ? 'Campfire Post-Mortem' : 'Daily Chronicle');

  MilestoneJournalEntry copyWith({
    String? entryType,
    int? milestoneDay,
    String? howCompleted,
    String? hardestMoments,
    String? whatWorked,
    String? futureMessage,
    String? mood,
    int? energyLevel,
    int? urgePeak,
    DateTime? updatedAtUtc,
    bool? isDeleted,
  }) =>
      MilestoneJournalEntry(
        id: id,
        entryType: entryType ?? this.entryType,
        milestoneDay: milestoneDay ?? this.milestoneDay,
        howCompleted: howCompleted ?? this.howCompleted,
        hardestMoments: hardestMoments ?? this.hardestMoments,
        whatWorked: whatWorked ?? this.whatWorked,
        futureMessage: futureMessage ?? this.futureMessage,
        mood: mood ?? this.mood,
        energyLevel: energyLevel ?? this.energyLevel,
        urgePeak: urgePeak ?? this.urgePeak,
        createdAtUtc: createdAtUtc,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
        isDeleted: isDeleted ?? this.isDeleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'entryType': entryType,
        'milestoneDay': milestoneDay,
        'howCompleted': howCompleted,
        'hardestMoments': hardestMoments,
        'whatWorked': whatWorked,
        'futureMessage': futureMessage,
        'mood': mood,
        'energyLevel': energyLevel,
        'urgePeak': urgePeak,
        'createdAtUtc': createdAtUtc.toUtc().toIso8601String(),
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
        'isDeleted': isDeleted,
      };

  factory MilestoneJournalEntry.fromJson(Map<String, dynamic> json) =>
      MilestoneJournalEntry(
        id: json['id'] as String,
        entryType: json['entryType'] as String? ?? 'daily',
        milestoneDay: (json['milestoneDay'] as num?)?.toInt(),
        howCompleted: json['howCompleted'] as String? ?? '',
        hardestMoments: json['hardestMoments'] as String? ?? '',
        whatWorked: json['whatWorked'] as String? ?? '',
        futureMessage: json['futureMessage'] as String? ?? '',
        mood: json['mood'] as String? ?? 'Steady',
        energyLevel: (json['energyLevel'] as num?)?.toInt() ?? 3,
        urgePeak: (json['urgePeak'] as num?)?.toInt() ?? 4,
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String).toUtc(),
        updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
      );

  String toMarkdown() => '''
### $displayTitle (${createdAtUtc.toLocal().toIso8601String().substring(0, 10)})
- **Mood:** $mood | **Energy:** $energyLevel/5 | **Urge Peak:** $urgePeak/10
- **How I completed it:** $howCompleted
- **Hardest moments / urges:** $hardestMoments
- **What actually worked:** $whatWorked
- **Message to future self:** $futureMessage
''';
}

const List<int> kMilestoneScrollDays = [7, 14, 21, 30, 45, 60, 75, 90, 120, 180, 365];

class ShadowBossProfile {
  const ShadowBossProfile({
    required this.id,
    required this.name,
    required this.title,
    required this.triggerTag,
    required this.assetPath,
    required this.whisper,
    required this.defusionMantra,
    required this.accentHex,
  });

  final String id;
  final String name;
  final String title;
  final String triggerTag;
  final String assetPath;
  final String whisper;
  final String defusionMantra;
  final int accentHex;
}

const List<ShadowBossProfile> kShadowBosses = [
  ShadowBossProfile(
    id: 'boss_mirage',
    name: 'The Midnight Mirage',
    title: 'Shadow Wraith of Late-Night Isolation',
    triggerTag: 'Late Night',
    assetPath: 'assets/art/boss_mirage.png',
    whisper: '"Everyone is asleep — just one quick peek won\'t matter."',
    defusionMantra: 'I am noticing the thought that one peek is harmless. It is a dopamine mirage.',
    accentHex: 0xFFEF4444,
  ),
  ShadowBossProfile(
    id: 'boss_leviathan',
    name: 'The Boredom Leviathan',
    title: 'Void Serpent of Empty Hours',
    triggerTag: 'Boredom',
    assetPath: 'assets/art/boss_leviathan.png',
    whisper: '"Nothing feels stimulating right now — fill the void instantly."',
    defusionMantra: 'Boredom is not an emergency; it is my brain recalibrating baseline dopamine.',
    accentHex: 0xFF06B6D4,
  ),
  ShadowBossProfile(
    id: 'boss_wraith',
    name: 'The Stress Wraith',
    title: 'Crimson Specter of Cortisol Overload',
    triggerTag: 'Stress',
    assetPath: 'assets/art/boss_wraith.png',
    whisper: '"You had a brutal day — you deserve instant numbness."',
    defusionMantra: 'Stress needs somatic release (breath + movement), not a shame loop.',
    accentHex: 0xFFFF3B5C,
  ),
  ShadowBossProfile(
    id: 'boss_hydra',
    name: 'The Chaser Hydra',
    title: 'Three-Headed Echo of the 72h Slip Loop',
    triggerTag: 'Chaser',
    assetPath: 'assets/art/boss_hydra.png',
    whisper: '"You already slipped once — might as well binge and restart Monday."',
    defusionMantra: 'One slip never erases my Sovereignty Ratio. I cut the chaser loop right now.',
    accentHex: 0xFFA855F7,
  ),
  ShadowBossProfile(
    id: 'boss_siren',
    name: 'The Doomscroll Siren',
    title: 'Neon Phantom of Endless Feeds',
    triggerTag: 'Social Media',
    assetPath: 'assets/art/boss_siren.png',
    whisper: '"Just five more minutes of short videos before bed."',
    defusionMantra: 'Algorithmic feeds are cue-factories. I close the app and reclaim my attention.',
    accentHex: 0xFFFF3EA5,
  ),
];

ShadowBossProfile selectShadowBoss({
  required DateTime nowLocal,
  required bool chaserActive,
  String? dominantTrigger,
}) {
  if (chaserActive) return kShadowBosses[3];
  final t = (dominantTrigger ?? '').toLowerCase();
  if (t.contains('bored')) return kShadowBosses[1];
  if (t.contains('stress') || t.contains('anxi')) return kShadowBosses[2];
  if (t.contains('social') || t.contains('scroll') || t.contains('reel')) {
    return kShadowBosses[4];
  }
  if (nowLocal.hour >= 22 || nowLocal.hour <= 4) return kShadowBosses[0];
  return kShadowBosses[nowLocal.hour % kShadowBosses.length];
}

class NeuroCodexLesson {
  const NeuroCodexLesson({
    required this.id,
    required this.index,
    required this.category,
    required this.title,
    required this.summary,
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  final String id;
  final int index;
  final String category;
  final String title;
  final String summary;
  final String question;
  final List<String> options;
  final int correctIndex;
}

const List<NeuroCodexLesson> kNeuroCodexLessons = [
  NeuroCodexLesson(id: 'nc_01', index: 1, category: 'Dopamine', title: 'Supernormal Stimuli', summary: 'Infinite novelty hijacks evolutionary reward pathways far beyond natural stimuli, causing rapid D2 receptor downregulation.', question: 'Why do infinite feeds feel so compelling?', options: ['Novelty spikes dopamine beyond natural baselines', 'They increase deep sleep', 'They raise serotonin permanently'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_02', index: 2, category: 'Neurobiology', title: 'Delta-FosB Accumulation', summary: 'Repeated binge spikes accumulate the transcription factor Delta-FosB, sensitizing cue-triggered cravings for weeks until abstinent decay.', question: 'What does Delta-FosB do?', options: ['Locks in sensitized habit pathways', 'Erases memory overnight', 'Blocks melatonin'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_03', index: 3, category: 'Habits', title: 'Cue-Routine-Reward Loop', summary: 'Every compulsion starts with an antecedent cue (room, device, mood). Disrupting the cue breaks the loop faster than raw willpower.', question: 'What is the highest-leverage point to break a habit?', options: ['Alter the cue & environment', 'Wait until peak urge', 'Skip sleep'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_04', index: 4, category: 'Brain', title: 'Hypofrontality & Willpower', summary: 'Chronic overstimulation weakens prefrontal cortex executive braking. Abstinence and deep focus rebuild top-down impulse control.', question: 'Which brain region governs impulse braking?', options: ['Prefrontal cortex', 'Brainstem only', 'Inner ear'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_05', index: 5, category: 'Timeline', title: 'The Flatline Phase', summary: 'Between Days 7–35, libido and drive may dip temporarily as receptors resensitize. This is healing, not permanent damage.', question: 'What does a flatline usually indicate?', options: ['Receptor resensitization in progress', 'Permanent loss of energy', 'Need to test urges'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_06', index: 6, category: 'Relapse', title: 'The 72-Hour Chaser Effect', summary: 'After a slip, sensitized dopamine pathways fire intensely for 48–72 hours. Treating those 3 days as high-shield prevents binges.', question: 'How long does the acute chaser window typically last?', options: ['48–72 hours', '10 minutes', '6 months'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_07', index: 7, category: 'Urges', title: 'Cue-Induced Craving Spikes', summary: 'An urge feels permanent in the moment, yet physiological craving waves peak and fall within 90 seconds to 15 minutes if unfed.', question: 'What happens to an unfed urge wave?', options: ['It peaks and subsides naturally', 'It rises forever', 'It requires scrolling to stop'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_08', index: 8, category: 'Plasticity', title: '90-Day Neuroplasticity Arc', summary: 'Myelination of new neural circuits and D2 receptor recovery accelerate measurably across 30, 60, and 90 days of consistent replacement.', question: 'What drives neuroplastic rewiring?', options: ['Repeated new routines + abstinence', 'Single bursts of guilt', 'Passive wishing'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_09', index: 9, category: 'ACT', title: 'Cognitive Defusion', summary: 'Saying "I notice I am having the thought that..." creates psychological distance between your identity and an intrusive impulse.', question: 'What does cognitive defusion separate?', options: ['Your identity from passing thoughts', 'Sleep from waking', 'Water from food'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_10', index: 10, category: 'ACT', title: 'Urge Surfing (Marlatt)', summary: 'Observe urge sensations in the chest or stomach like a wave without fighting or obeying. Observation weakens conditioned reactivity.', question: 'In urge surfing, you treat a craving as:', options: ['A temporary wave to ride out', 'A command to obey', 'A permanent crisis'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_11', index: 11, category: 'Strategy', title: 'Gollwitzer If-Then Plans', summary: 'Pre-decided IF [cue] THEN [action] scripts automate responses when tired, showing large clinical effect sizes (d = 0.77).', question: 'Why do If-Then plans beat vague goals?', options: ['They pre-wire automatic action under fatigue', 'They require zero practice', 'They eliminate all emotions'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_12', index: 12, category: 'Psychology', title: 'Abstinence Violation Effect', summary: 'All-or-nothing shame after a slip ("I ruined everything") triggers binges. Tracking Sovereignty % keeps progress visible.', question: 'What fuels the Abstinence Violation Effect?', options: ['All-or-nothing shame', 'Calm post-mortem reflection', 'High sleep quality'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_13', index: 13, category: 'Physiology', title: 'The Physiological Sigh', summary: 'Two quick nasal inhales followed by one long slow exhale offloads CO2 rapidly and activates parasympathetic vagal braking.', question: 'Which breath pattern slows heart rate fastest?', options: ['Double inhale + long slow exhale', 'Rapid shallow mouth breathing', 'Holding breath indefinitely'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_14', index: 14, category: 'Monitoring', title: 'HALT-B Vulnerability States', summary: 'Hungry, Angry, Lonely, Tired, and Bored states lower prefrontal braking. Fixing the physical state often dissolves the urge.', question: 'What does the B in HALT-B stand for?', options: ['Bored', 'Busy', 'Balanced'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_15', index: 15, category: 'Sleep', title: 'Late-Night Willpower Cliff', summary: 'After 10:30 PM, adenosine buildup impairs judgment while solitude removes social friction. Charging phones outside the bedroom cuts risk.', question: 'Best defense against 11 PM urges?', options: ['Phone charging outside the bedroom', 'Scrolling until exhausted', 'Drinking espresso'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_16', index: 16, category: 'Environment', title: 'Friction Architecture', summary: 'Adding 20 seconds of friction (DNS filters, grayscale, logout) gives the rational prefrontal cortex time to come back online.', question: 'Why does 20 seconds of friction help?', options: ['Lets executive braking catch up', 'Eliminates boredom', 'Replaces sleep'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_17', index: 17, category: 'Attention', title: 'Algorithmic Stepping Stones', summary: 'Soft-trigger scrolling on short-video feeds primes dopamine receptors long before conscious intent to relapse appears.', question: 'What are algorithmic stepping stones?', options: ['Mild triggers that escalate cravings', 'Deep work sessions', 'Morning walks'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_18', index: 18, category: 'Identity', title: 'Narrative Protagonist Identity', summary: 'Viewing yourself as an active Lampbearer building a Citadel increases long-term adherence over passive "trying not to fail" framing.', question: 'Which framing builds stronger adherence?', options: ['Active identity & values', 'Fear-based shame', 'Ignoring triggers'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_19', index: 19, category: 'Reward', title: 'Tonic vs Phasic Dopamine', summary: 'Steady effortful pursuits (training, coding, reading) build resilient tonic dopamine, whereas cheap clicks crash baseline mood.', question: 'What raises healthy baseline drive?', options: ['Effortful real-world mastery', 'Endless passive novelty', 'All-nighters'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_20', index: 20, category: 'Somatic', title: 'Cold Exposure & Norepinephrine', summary: 'Splashing ice-cold water triggers the mammalian dive reflex, dropping heart rate and snapping the brain out of tunnel vision.', question: 'Cold water on the face triggers:', options: ['The mammalian dive reflex', 'Instant craving escalation', 'Sleepiness'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_21', index: 21, category: 'Cognition', title: 'Play the Tape Forward', summary: 'Compulsion focuses only on the next 30 seconds. Simulating +15 minutes and +24 hours restores realistic consequence weighting.', question: 'What does Play the Tape Forward counteract?', options: ['Short-term temporal discounting', 'Long-term planning', 'Physical exercise'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_22', index: 22, category: 'Replacement', title: 'The Dopamine Menu', summary: 'When bored, a fatigued brain defaults to the easiest habit. Pre-sorted 2m/10m/30m healthy activities remove decision paralysis.', question: 'Why pre-build a Dopamine Menu?', options: ['Removes decision fatigue during boredom', 'Adds extra chores', 'Delays recovery'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_23', index: 23, category: 'Focus', title: 'Deep Work as Shield', summary: 'Structured 25-minute Focus Raids channel restless energy into competence and flow, naturally crowding out compulsive loops.', question: 'How do Focus Raids protect recovery?', options: ['Channel energy into flow & mastery', 'Increase isolation', 'Prevent breaks'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_24', index: 24, category: 'Connection', title: 'Secrecy vs Accountability', summary: 'Compulsive habits thrive in isolation. Sharing clean milestone metrics with a trusted ally weakens secrecy without oversharing.', question: 'What thrives in total secrecy?', options: ['Compulsive shame loops', 'Healthy discipline', 'Restful sleep'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_25', index: 25, category: 'Emotion', title: 'Stress-Induced Relapse', summary: 'High cortisol narrows attention toward rapid relief. 3 minutes of brisk movement metabolizes stress hormones cleanly.', question: 'Best immediate stress metabolizer?', options: ['Brisk physical movement + breath', 'Endless doomscrolling', 'Skipping meals'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_26', index: 26, category: 'Mindfulness', title: 'The 10-Minute Sovereign Delay', summary: 'Telling yourself "wait 10 minutes before deciding" avoids panic resistance while letting the acute craving peak pass.', question: 'Why does a 10-minute delay work?', options: ['Lets acute craving intensity subside', 'Forces permanent suppression', 'Increases urgency'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_27', index: 27, category: 'Journaling', title: 'Milestone Consolidation', summary: 'Writing down how you passed Day 7, 14, or 30 converts lived experience into retrievable tactics for future high-risk days.', question: 'Why document Milestone Scrolls?', options: ['Preserves proven tactics for future urges', 'Only for aesthetics', 'To dwell on guilt'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_28', index: 28, category: 'Resilience', title: 'Euphoric Recall Trap', summary: 'Weeks into recovery, memory edits out the regret and exaggerates the rush. Reading past journal notes breaks euphoric recall.', question: 'How do you defeat euphoric recall?', options: ['Read your honest past journal entries', 'Test your willpower on triggers', 'Stop tracking'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_29', index: 29, category: 'Values', title: 'Values-Driven Vitality', summary: 'Recovery sticks when it serves something bigger: presence with loved ones, sharp intellect, physical strength, and integrity.', question: 'What sustains Day 90+ freedom?', options: ['Living aligned with core values', 'White-knuckling forever', 'Counting only hours'], correctIndex: 0),
  NeuroCodexLesson(id: 'nc_30', index: 30, category: 'Mastery', title: 'The Sovereign Horizon', summary: 'At 90+ days, vigilance shifts from constant battle to calm lifestyle architecture—protecting sleep, focus, and purpose effortlessly.', question: 'What defines Day 90+ Sovereignty?', options: ['Calm lifestyle architecture & vigilance', 'Zero awareness of triggers', 'Abandoning routines'], correctIndex: 0),
];

class AudioRewiringSession {
  const AudioRewiringSession({
    required this.id,
    required this.title,
    required this.durationLabel,
    required this.soundscapeKey,
    required this.steps,
  });

  final String id;
  final String title;
  final String durationLabel;
  final String soundscapeKey;
  final List<String> steps;
}

const List<AudioRewiringSession> kAudioRewiringSessions = [
  AudioRewiringSession(
    id: 'audio_urge_emergency',
    title: 'Urge Emergency Override',
    durationLabel: '3 min',
    soundscapeKey: 'brownNoise',
    steps: [
      'Drop your shoulders. Put both feet flat on the floor.',
      'Take two short inhales through your nose, then one slow exhale through your mouth.',
      'Name the wave silently: "This is a temporary dopamine spike, not a command."',
      'Watch the craving peak for 90 seconds without fighting or obeying it.',
      'Choose your next 2-minute physical action and stand up now.',
    ],
  ),
  AudioRewiringSession(
    id: 'audio_curfew_insomnia',
    title: '11 PM Insomnia Shield',
    durationLabel: '5 min',
    soundscapeKey: 'rain',
    steps: [
      'Place your phone face-down away from your pillow.',
      'Inhale softly for 4 counts, hold gently for 7, exhale completely for 8.',
      'Release every unfinished task from today — tomorrow has its own strength.',
      'Let the steady night rain anchor your attention away from screens.',
    ],
  ),
  AudioRewiringSession(
    id: 'audio_morning_anchor',
    title: 'Morning Identity Anchor',
    durationLabel: '2 min',
    soundscapeKey: 'campfire',
    steps: [
      'Before checking any feed, breathe deeply and state your Guiding Vow.',
      'Picture one high-value task you will complete cleanly today.',
      'Anticipate your peak danger hour tonight and pre-arm your If-Then Counter-Spell.',
    ],
  ),
  AudioRewiringSession(
    id: 'audio_flatline',
    title: 'Flatline Resilience',
    durationLabel: '4 min',
    soundscapeKey: 'campfire',
    steps: [
      'Low energy or numbness during recovery is neural recalibration, not failure.',
      'Do not test your urges to check if you feel alive.',
      'Take one small real-world action: sunlight, hydration, or a 10-minute walk.',
    ],
  ),
  AudioRewiringSession(
    id: 'audio_shame_release',
    title: 'Zero-Shame Campfire Reset',
    durationLabel: '3 min',
    soundscapeKey: 'campfire',
    steps: [
      'Notice any harsh inner voice telling you everything is ruined — that is the Chaser Hydra.',
      'Extract one factual lesson from the cue chain and discard the shame.',
      'Your Sovereignty Ratio, skills, and Citadel remain standing. Step forward cleanly.',
    ],
  ),
  AudioRewiringSession(
    id: 'audio_deep_focus',
    title: 'Deep Focus Raid Prep',
    durationLabel: '2 min',
    soundscapeKey: 'brownNoise',
    steps: [
      'Close distracting tabs and silence non-essential notifications.',
      'Lock onto one single deliverable for the next 25 minutes.',
      'Let steady brown noise shield your attention from boredom drift.',
    ],
  ),
];

class DopamineMenuItem {
  const DopamineMenuItem({
    required this.id,
    required this.title,
    required this.energy,
    required this.minutes,
    required this.xp,
  });

  final String id;
  final String title;
  /// 'Low' | 'Medium' | 'High'
  final String energy;
  final int minutes;
  final int xp;
}

const List<DopamineMenuItem> kDopamineMenuItems = [
  DopamineMenuItem(id: 'dm_cold_water', title: 'Cold water face splash + tall glass of water', energy: 'Low', minutes: 2, xp: 12),
  DopamineMenuItem(id: 'dm_box_breath', title: '5 cycles of Physiological Sigh breathing', energy: 'Low', minutes: 2, xp: 12),
  DopamineMenuItem(id: 'dm_read_pages', title: 'Read 5 pages of a physical or study book', energy: 'Low', minutes: 10, xp: 20),
  DopamineMenuItem(id: 'dm_pushups', title: '20 pushups or 25 bodyweight squats', energy: 'Medium', minutes: 2, xp: 18),
  DopamineMenuItem(id: 'dm_walk_outside', title: 'Brisk 10-minute walk outside without phone', energy: 'Medium', minutes: 10, xp: 25),
  DopamineMenuItem(id: 'dm_journal_scroll', title: 'Write 4 lines in your Chronicle Journal', energy: 'Low', minutes: 10, xp: 20),
  DopamineMenuItem(id: 'dm_deep_raid', title: 'Complete a 25-min Focus Dungeon Raid', energy: 'High', minutes: 30, xp: 35),
  DopamineMenuItem(id: 'dm_workout', title: 'Full 30-min strength training or run', energy: 'High', minutes: 30, xp: 40),
];

class PerimeterFortification {
  const PerimeterFortification({
    required this.id,
    required this.title,
    required this.detail,
    required this.defenseBonus,
  });

  final String id;
  final String title;
  final String detail;
  final int defenseBonus;
}

const List<PerimeterFortification> kPerimeterFortifications = [
  PerimeterFortification(
    id: 'pf_dns',
    title: 'Family DNS Shield (1.1.1.3 / NextDNS)',
    detail: 'Set router or Private DNS to family.cloudflare-dns.com / NextDNS blocklists.',
    defenseBonus: 25,
  ),
  PerimeterFortification(
    id: 'pf_bedroom',
    title: 'Phone Charging Outside Bedroom',
    detail: 'Dock phone in another room before curfew; use a basic alarm clock.',
    defenseBonus: 25,
  ),
  PerimeterFortification(
    id: 'pf_grayscale',
    title: 'Night Grayscale Shortcut Enabled',
    detail: 'Strip vibrant dopamine colors from your display after 10:30 PM.',
    defenseBonus: 15,
  ),
  PerimeterFortification(
    id: 'pf_app_limits',
    title: 'Short-Video / Social App Limits Set',
    detail: 'Cap Reels/Shorts/feeds to 15 min/day with Screen Time or Digital Wellbeing.',
    defenseBonus: 20,
  ),
  PerimeterFortification(
    id: 'pf_curfew',
    title: '11 PM Curfew Guardian Protocol',
    detail: 'Activate evening low-stimulation shield & dusk debrief before bed.',
    defenseBonus: 15,
  ),
];

({String phase, String forecast, String guidance}) flatlineForecastForDay(int days) {
  if (days < 7) {
    return (
      phase: 'Stormfront (Days 1–6)',
      forecast: 'Acute cue-cravings & restlessness peak sharply as routines shift.',
      guidance: 'Use friction barriers, 10-min Sovereign Delays, and physical resets.',
    );
  }
  if (days < 21) {
    return (
      phase: 'Early Flatline Fog (Days 7–20)',
      forecast: 'Energy or motivation may dip temporarily as D2 receptors begin recalibrating.',
      guidance: 'Expect low mood without panicking. Lean on Low-Energy Dopamine Menu items.',
    );
  }
  if (days < 36) {
    return (
      phase: 'Deep Recalibration (Days 21–35)',
      forecast: 'Subtle boredom & euphoric recall whispers may surface unexpectedly.',
      guidance: 'Read your Day 7 & 14 Milestone Scrolls to counteract rosy memory traps.',
    );
  }
  if (days < 60) {
    return (
      phase: 'Clearing Horizon (Days 36–59)',
      forecast: 'Baseline focus, sleep depth, and natural drive steadily strengthen.',
      guidance: 'Channel surplus energy into Focus Raids and real-world creative mastery.',
    );
  }
  if (days < 90) {
    return (
      phase: 'Sovereign Ascent (Days 60–89)',
      forecast: 'Impulse braking is stronger; guard against complacency on stressful nights.',
      guidance: 'Maintain Dawn Vows and keep your Perimeter Fortifications intact.',
    );
  }
  return (
    phase: 'Celestial Mastery (Day 90+)',
    forecast: 'New neural pathways are consolidated into calm daily identity.',
    guidance: 'Mentor your future self via Milestone Scrolls and defend your sleep & focus.',
  );
}
