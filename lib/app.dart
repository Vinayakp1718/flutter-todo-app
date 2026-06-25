import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'presentation/providers/dependency_providers.dart';
import 'presentation/themes/app_theme.dart';

class MyTodoApp extends ConsumerWidget {
  const MyTodoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    ref.listen(themeServiceProvider, (previous, next) {
      next.whenData((service) {
        ref.read(themeModeProvider.notifier).bind(service);
      });
    });

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: appRouterProvider,
    );
  }
}
