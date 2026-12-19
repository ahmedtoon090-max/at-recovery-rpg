import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/seed_theme.dart';

class AtRecoveryApp extends ConsumerWidget {
  const AtRecoveryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'ATP Pomodoro',
      debugShowCheckedModeBanner: false,
      theme: buildSeedTheme(),
      routerConfig: router,
    );
  }
}
