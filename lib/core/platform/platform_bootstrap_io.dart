import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:window_manager/window_manager.dart';

import '../theme/retro_theme.dart';

abstract final class PlatformBootstrap {
  static bool get isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  static Future<void> initialize() async {
    if (isDesktop) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    if (Platform.isWindows) {
      await windowManager.ensureInitialized();
      final options = WindowOptions(
        size: const Size(1120, 780),
        minimumSize: const Size(420, 680),
        center: true,
        backgroundColor: RetroThemes.guildLight.scaffoldBg,
        title: 'ATP Pomodoro',
      );
      await windowManager.waitUntilReadyToShow(options, () async {
        await windowManager.show();
        await windowManager.focus();
      });
    }
  }

  static Future<void> setDiscreetWindowTitle(bool discreet) async {
    if (!Platform.isWindows) return;
    try {
      await windowManager.setTitle(discreet ? 'ATP Pomodoro' : 'ATP Pomodoro · Focus');
    } catch (_) {}
  }

  static Widget wrapDesktopFrame({required Widget child, required bool discreetMode}) =>
      child;
}
