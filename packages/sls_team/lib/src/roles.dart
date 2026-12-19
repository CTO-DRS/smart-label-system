/// The three local roles. Single-user mode (the default) has no roles at
/// all: everything is allowed, as before v0.5.0 chunk E.
enum Role {
  admin('مدير'),
  supervisor('مشرف'),
  operator('مشغّل');

  const Role(this.ar);

  /// Arabic name shown in the app.
  final String ar;
}

/// What a role may do.
enum Permission {
  /// Create, edit and delete designs and templates.
  editTemplates('تعديل القوالب والتصاميم'),

  /// Add, edit, import and delete library products and batches.
  editLibrary('تعديل مكتبة المنتجات'),

  /// Print and send to the queue (subject to the approval policy).
  print('الطباعة'),

  /// Approve or reject print jobs that wait for approval.
  approve('الموافقة على الطباعة'),

  /// Change app settings, LAN host and sync.
  settings('تغيير الإعدادات والمزامنة'),

  /// Add, edit, verify and delete printers.
  printers('إدارة الطابعات'),

  /// Add users, change roles and PINs, turn roles off.
  users('إدارة المستخدمين'),

  /// Read and export the audit log.
  viewAudit('عرض سجل التدقيق');

  const Permission(this.ar);
  final String ar;
}

/// The permissions matrix (ADR 0018). A pure table so the UI, the router
/// guard and the tests read the same thing.
abstract final class Permissions {
  static const Map<Role, Set<Permission>> matrix = {
    Role.admin: {...Permission.values},
    Role.supervisor: {
      Permission.editTemplates,
      Permission.editLibrary,
      Permission.print,
      Permission.approve,
      Permission.printers,
      Permission.viewAudit,
    },
    Role.operator: {Permission.print},
  };

  /// `role == null` means single-user mode: allowed.
  static bool can(Role? role, Permission p) => role == null || matrix[role]!.contains(p);
}
