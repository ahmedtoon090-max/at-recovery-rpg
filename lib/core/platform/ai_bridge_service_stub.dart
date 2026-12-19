abstract final class AiBridgePlatform {
  static bool get supportsLocalFolder => false;

  static Future<String?> syncLocalBridge({
    required String stateJson,
    required String journalMarkdown,
    required String coachBriefingMarkdown,
  }) async =>
      null;
}
