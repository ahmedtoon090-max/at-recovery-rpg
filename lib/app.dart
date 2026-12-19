import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme_engine.dart';
import 'core/theme/shader_backdrop.dart';

class AtRecoveryRpgApp extends ConsumerWidget {
  const AtRecoveryRpgApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final themeId = ref.watch(activeThemeProvider);
    final spec = AppThemeEngine.specFor(themeId);
    return MaterialApp.router(
      title: 'ATP Pomodoro',
      debugShowCheckedModeBanner: false,
      theme: AppThemeEngine.buildThemeData(themeId),
      routerConfig: router,
      builder: (context, child) {
        final body = child ?? const SizedBox.shrink();
        if (!spec.useCrtOverlay) return body;
        return Stack(
          fit: StackFit.expand,
          children: [
            body,
            const Positioned.fill(
              child: SafeShaderOverlay(
                shaderAsset: 'assets/shaders/crt_retro.frag',
                time: 1.0,
              ),
            ),
          ],
        );
      },
    );
  }
}
