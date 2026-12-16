import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/editor/presentation/editor_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/printing/presentation/print_jobs_page.dart';
import '../features/printing/presentation/print_page.dart';
import '../features/printing/presentation/printer_form_page.dart';
import '../features/printing/presentation/printers_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/templates/presentation/templates_page.dart';
import 'shell.dart';

abstract final class Routes {
  static const home = '/';
  static const templates = '/templates';
  static const settings = '/settings';
  static const printers = '/printers';
  static String editor(String id) => '/editor/$id';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.home,
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: Routes.home, builder: (_, _) => const HomePage()),
          GoRoute(path: Routes.templates, builder: (_, _) => const TemplatesPage()),
          GoRoute(path: Routes.settings, builder: (_, _) => const SettingsPage()),
          GoRoute(path: Routes.printers, builder: (_, _) => const PrintersPage()),
          GoRoute(path: '/printers/jobs', builder: (_, _) => const PrintJobsPage()),
          GoRoute(
            path: '/printers/edit/:id',
            builder: (_, state) => PrinterFormPage(printerId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/print/:id',
        builder: (_, state) => PrintPage(designId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/editor/:id',
        builder: (_, state) => EditorPage(designId: state.pathParameters['id']!),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
