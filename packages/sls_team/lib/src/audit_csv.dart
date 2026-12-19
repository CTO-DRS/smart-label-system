/// One audit line as the CSV export writes it.
class AuditCsvRow {
  const AuditCsvRow({
    required this.at,
    required this.actor,
    required this.action,
    required this.entity,
    this.entityId,
    this.details = '',
  });
  final DateTime at;
  final String actor, action, entity;
  final String? entityId;
  final String details;
}

/// RFC 4180 CSV (CRLF, quoted fields) with a UTF-8 BOM so Excel opens the
/// Arabic names correctly. Cells that a spreadsheet would run as a formula
/// (`=`, `+`, `-`, `@`, tab, CR) get a leading `'` (OWASP CSV injection).
String auditToCsv(Iterable<AuditCsvRow> rows) {
  final b = StringBuffer('\uFEFF')
    ..write(_line(['time_utc', 'user', 'action', 'entity', 'entity_id', 'details']));
  for (final r in rows) {
    b.write(
      _line([
        r.at.toUtc().toIso8601String(),
        r.actor,
        r.action,
        r.entity,
        r.entityId ?? '',
        r.details,
      ]),
    );
  }
  return b.toString();
}

String _line(List<String> cells) => '${cells.map(csvCell).join(',')}\r\n';

String csvCell(String v) {
  var s = v;
  if (s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
  if (s.contains(RegExp('[",\r\n]')) || s != s.trim()) return '"${s.replaceAll('"', '""')}"';
  return s;
}
