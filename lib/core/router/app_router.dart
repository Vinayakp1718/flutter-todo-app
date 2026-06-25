import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/task.dart';
import '../../presentation/screens/dashboard/dashboard_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/shell/main_shell_screen.dart';
import '../../presentation/screens/task_detail/task_detail_screen.dart';
import '../../presentation/screens/task_form/task_form_screen.dart';
import '../../presentation/screens/task_list/task_list_screen.dart';

/// Application route paths.
class AppRoutes {
  AppRoutes._();

  static const dashboard = '/';
  static const tasks = '/tasks';
  static const settings = '/settings';
  static const taskDetail = '/tasks/:id';
  static const taskCreate = '/tasks/create';
  static const taskEdit = '/tasks/:id/edit';
}

final appRouterProvider = GoRouter(
  initialLocation: AppRoutes.dashboard,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShellScreen(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.dashboard,
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.tasks,
              builder: (context, state) => const TaskListScreen(),
              routes: [
                GoRoute(
                  path: 'create',
                  builder: (context, state) => const TaskFormScreen(),
                ),
                GoRoute(
                  path: ':id',
                  builder: (context, state) {
                    final id = state.pathParameters['id']!;
                    return TaskDetailScreen(taskId: id);
                  },
                  routes: [
                    GoRoute(
                      path: 'edit',
                      builder: (context, state) {
                        final id = state.pathParameters['id']!;
                        return TaskFormScreen(taskId: id);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.settings,
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);

void openTaskDetail(BuildContext context, Task task) {
  context.go('${AppRoutes.tasks}/${task.id}');
}

void openTaskCreate(BuildContext context) {
  context.push('${AppRoutes.tasks}/create');
}

void openTaskEdit(BuildContext context, String taskId) {
  context.push('${AppRoutes.tasks}/$taskId/edit');
}
