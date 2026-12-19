import 'package:sls_team/sls_team.dart';
import 'package:test/test.dart';

void main() {
  test('permissions matrix', () {
    expect(Permissions.can(null, Permission.users), isTrue, reason: 'single-user mode');
    for (final p in Permission.values) {
      expect(Permissions.can(Role.admin, p), isTrue);
    }
    expect(Permissions.can(Role.supervisor, Permission.approve), isTrue);
    expect(Permissions.can(Role.supervisor, Permission.users), isFalse);
    expect(Permissions.can(Role.supervisor, Permission.settings), isFalse);
    expect(Permissions.can(Role.operator, Permission.print), isTrue);
    expect(Permission.values.where((p) => Permissions.can(Role.operator, p)), [Permission.print]);
  });

  group('ApprovalPolicy', () {
    const p = ApprovalPolicy(enabled: true, maxLabels: 100, templateIds: {'rx'});
    test('operators over the limit or on a listed template wait', () {
      expect(p.check(role: Role.operator, labels: 100), isNull);
      expect(p.check(role: Role.operator, labels: 101), ApprovalReason.tooMany);
      expect(p.check(role: Role.operator, labels: 1, templateId: 'rx'), ApprovalReason.template);
      expect(p.check(role: Role.supervisor, labels: 5000, templateId: 'rx'), isNull);
      expect(p.check(role: Role.admin, labels: 5000), isNull);
      expect(p.check(role: null, labels: 5000), isNull);
      expect(ApprovalPolicy.off.check(role: Role.operator, labels: 5000), isNull);
      expect(const ApprovalPolicy(enabled: true).check(role: Role.operator, labels: 9999), isNull);
    });
    test('who approves', () {
      expect(ApprovalPolicy.canApprove(Role.supervisor), isTrue);
      expect(ApprovalPolicy.canApprove(Role.admin), isTrue);
      expect(ApprovalPolicy.canApprove(Role.operator), isFalse);
      expect(ApprovalPolicy.canApprove(null), isFalse);
    });
    test('JSON round trip and bad input', () {
      expect(ApprovalPolicy.fromJson(p.toJson()), p);
      expect(ApprovalPolicy.fromJson('x'), ApprovalPolicy.off);
      expect(ApprovalPolicy.fromJson({'enabled': true, 'maxLabels': -3}).maxLabels, isNull);
    });
  });

  test('audit CSV: BOM, header, quoting, formula guard, UTC', () {
    final csv = auditToCsv([
      AuditCsvRow(
        at: DateTime.utc(2026, 12, 19, 9, 30),
        actor: 'أحمد',
        action: 'print.done',
        entity: 'print_job',
        entityId: 'j1',
        details: '{"copies":2,"name":"a, b"}',
      ),
      AuditCsvRow(
        at: DateTime.utc(2026, 12, 19),
        actor: '=HYPERLINK("x")',
        action: 'a',
        entity: 'e',
      ),
    ]);
    final lines = csv.split('\r\n');
    expect(csv.startsWith('\uFEFFtime_utc,user,action,entity,entity_id,details'), isTrue);
    expect(
      lines[1],
      '2026-12-19T09:30:00.000Z,أحمد,print.done,print_job,j1,"{""copies"":2,""name"":""a, b""}"',
    );
    expect(lines[2], startsWith('2026-12-19T00:00:00.000Z,"\'=HYPERLINK(""x"")",a,e,,'));
    expect(csvCell('-5'), "'-5");
    expect(csvCell(' x'), '" x"');
  });
}
