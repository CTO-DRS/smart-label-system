import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_team/sls_team.dart';

import '../features/crash/crash_reports_page.dart';
import '../features/expiry/expiry_page.dart';
import '../features/gs1/gs1_page.dart';
import '../features/gs1/scale_page.dart';
import '../features/templates/presentation/gallery_page.dart';
import '../features/lan/presentation/lan_client_page.dart';
import '../features/ocr/ocr_page.dart';
import '../features/assistant/presentation/assistant_page.dart';
import '../features/batch/presentation/batch_page.dart';
import '../features/data/presentation/data_source_page.dart';
import '../features/data/presentation/data_sources_page.dart';
import '../features/editor/presentation/editor_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/library/presentation/library_page.dart';
import '../features/printing/presentation/print_jobs_page.dart';
import '../features/queue/presentation/queue_page.dart';
import '../features/printing/presentation/print_page.dart';
import '../features/printing/presentation/add_printer_page.dart';
import '../features/printing/presentation/printer_form_page.dart';
import '../features/printing/presentation/printers_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/smart/presentation/help_page.dart';
import '../features/smart/presentation/wizard_page.dart';
import '../features/templates/presentation/templates_page.dart';
import '../features/sync/presentation/sync_page.dart';
import '../features/team/application/route_guard.dart';
import '../features/team/application/team_controller.dart';
import '../features/team/presentation/audit_page.dart';
import '../features/team/presentation/switch_user_page.dart';
import '../features/team/presentation/users_page.dart';
import 'popup_watch.dart';
import 'shell.dart';

abstract final class Routes {
  static const home = '/';
  static const templates = '/templates';
  static const settings = '/settings';
  static const printers = '/printers';
  static const data = '/data';
  static const assistant = '/assistant';
  static const create = '/create';
  static const help = '/help';
  static const library = '/library';
  static const queue = '/printers/queue';
  static const expiry = '/library/expiry';
  static const gs1 = '/library/gs1';
  static const scale = '/library/scale';
  static const gallery = '/templates/gallery';
  static const switchUser = '/team/switch';
  static const users = '/team/users';
  static const audit = '/team/audit';
  static const sync = '/settings/sync';
  static const crashes = '/settings/crashes';
  static String editor(String id) => '/editor/$id';
  static String batch(String id) => '/batch/$id';
  static String dataSource(String id) => '/data/$id';
}

/// First screen; bootstrap overrides it to open a design passed on the
/// command line (double-clicked `.slabel` file).
final initialLocationProvider = Provider<String>((ref) => Routes.home);

/// Open sheets/dialogs on the app's navigators (see [PopupWatch]).
final popupWatchProvider = Provider<PopupWatch>((ref) {
  final w = PopupWatch();
  ref.onDispose(w.dispose);
  return w;
});

final routerProvider = Provider<GoRouter>((ref) {
  final popups = ref.read(popupWatchProvider);
  // Roles (ADR 0018): re-run the redirect when the user or roles change.
  final teamChanges = ValueNotifier(0);
  ref.listen(teamProvider, (_, _) => teamChanges.value++);
  ref.onDispose(teamChanges.dispose);
  final router = GoRouter(
    initialLocation: ref.read(initialLocationProvider),
    observers: [popups.observer()],
    refreshListenable: teamChanges,
    redirect: (_, state) => teamRedirect(ref.read(teamProvider), state.uri),
    routes: [
      // Shell navigators also report to the root observers (notifyRootObserver).
      ShellRoute(
        builder: (context, state, child) => AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: Routes.home, builder: (_, _) => const HomePage()),
          GoRoute(path: Routes.templates, builder: (_, _) => const TemplatesPage()),
          GoRoute(path: Routes.settings, builder: (_, _) => const SettingsPage()),
          GoRoute(path: Routes.printers, builder: (_, _) => const PrintersPage()),
          GoRoute(path: Routes.data, builder: (_, _) => const DataSourcesPage()),
          GoRoute(path: Routes.library, builder: (_, _) => const LibraryPage()),
          GoRoute(path: Routes.expiry, builder: (_, _) => const ExpiryPage()),
          GoRoute(path: Routes.gs1, builder: (_, _) => const Gs1Page()),
          GoRoute(path: Routes.scale, builder: (_, _) => const ScalePage()),
          GoRoute(path: Routes.gallery, builder: (_, _) => const GalleryPage()),
          GoRoute(path: Routes.users, builder: (_, _) => const UsersPage()),
          GoRoute(path: Routes.audit, builder: (_, _) => const AuditPage()),
          GoRoute(path: Routes.sync, builder: (_, _) => const SyncPage()),
          GoRoute(path: Routes.crashes, builder: (_, _) => const CrashReportsPage()),
          GoRoute(
            path: '/data/:id',
            builder: (_, state) => DataSourcePage(sourceId: state.pathParameters['id']!),
          ),
          GoRoute(path: '/printers/jobs', builder: (_, _) => const PrintJobsPage()),
          GoRoute(path: Routes.queue, builder: (_, _) => const QueuePage()),
          GoRoute(path: '/printers/add', builder: (_, _) => const AddPrinterPage()),
          GoRoute(
            path: '/printers/edit/:id',
            builder: (_, state) => PrinterFormPage(printerId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: Routes.switchUser,
        builder: (_, state) => SwitchUserPage(
          need: Permission.values.asNameMap()[state.uri.queryParameters['need']],
          from: state.uri.queryParameters['from'],
        ),
      ),
      GoRoute(path: Routes.create, builder: (_, _) => const WizardPage()),
      GoRoute(path: Routes.help, builder: (_, _) => const HelpPage()),
      GoRoute(
        path: Routes.assistant,
        builder: (_, state) => AssistantPage(initial: state.uri.queryParameters['q']),
      ),
      GoRoute(
        path: '/batch/:id',
        builder: (_, state) => BatchPage(
          designId: state.pathParameters['id']!,
          sourceId: state.uri.queryParameters['source'],
        ),
      ),
      GoRoute(path: '/ocr', builder: (_, _) => const OcrPage()),
      GoRoute(
        path: '/lan-print/:id',
        builder: (_, state) => LanClientPage(designId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/print/:id',
        builder: (_, state) => PrintPage(
          designId: state.pathParameters['id']!,
          thermal: state.uri.queryParameters['view'] == 'thermal',
        ),
      ),
      GoRoute(
        path: '/editor/:id',
        builder: (_, state) => EditorPage(
          designId: state.pathParameters['id']!,
          openReview: state.uri.queryParameters['review'] == '1',
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
