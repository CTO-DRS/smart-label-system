import 'package:sls_team/sls_team.dart';

import 'team_controller.dart';

/// The permission a route needs when roles are on (ADR 0018). Reading the
/// library, designs list, queue and printers list is open to everyone
/// signed in; changing things needs the matching permission.
Permission? permissionFor(String path) {
  bool under(String p) => path == p || path.startsWith('$p/');
  if (under('/team/users')) return Permission.users;
  if (under('/team/audit')) return Permission.viewAudit;
  if (under('/settings')) return Permission.settings;
  if (path == '/printers/add' || under('/printers/edit')) return Permission.printers;
  if (under('/editor') || under('/create') || under('/ocr') || under('/assistant')) {
    return Permission.editTemplates;
  }
  if (under('/templates/gallery') || under('/library/gs1') || under('/library/scale')) {
    return Permission.editTemplates;
  }
  if (under('/data') || under('/library/expiry')) return Permission.editLibrary;
  if (under('/print') || under('/batch') || under('/lan-print')) return Permission.print;
  return null;
}

/// Where to send the user instead of [uri], or null to let them in.
/// Roles off: never. Nobody signed in: the switch-user page. Missing
/// permission: the switch-user page, saying which permission is needed.
String? teamRedirect(TeamState s, Uri uri) {
  final path = uri.path;
  if (!s.on || path == '/team/switch') return null;
  final from = Uri.encodeQueryComponent(uri.toString());
  if (s.locked) return '/team/switch?from=$from';
  final need = permissionFor(path);
  if (need == null || s.can(need)) return null;
  return '/team/switch?need=${need.name}&from=$from';
}
