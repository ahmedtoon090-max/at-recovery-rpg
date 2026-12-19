import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Writes structured AI-readable recovery context files to
/// `Documents/ATP-Chronicle-AI-Bridge/` on Windows/Desktop when opted in.
abstract final class AiBridgePlatform {
  static bool get supportsLocalFolder =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  static Future<String?> syncLocalBridge({
    required String stateJson,
    required String journalMarkdown,
    required String coachBriefingMarkdown,
  }) async {
    if (!supportsLocalFolder) return null;
    try {
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docs.path, 'ATP-Chronicle-AI-Bridge'));
      if (!dir.existsSync()) {
        await dir.create(recursive: true);
      }
      await File(p.join(dir.path, 'recovery_state.json')).writeAsString(stateJson);
      await File(p.join(dir.path, 'milestone_journal.md')).writeAsString(journalMarkdown);
      await File(p.join(dir.path, 'ai_coach_briefing.md')).writeAsString(coachBriefingMarkdown);
      return dir.path;
    } catch (_) {
      return null;
    }
  }
}
