import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_import/sls_import.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/printer_repository.dart';
import '../../printing/application/printing_providers.dart';
import '../../data/application/data_import_service.dart';

/// Everything the batch page shows. [plan] is recomputed (pure Dart) after
/// every change, so the preview is always the exact merged label.
@immutable
class BatchState {
  const BatchState({
    this.template,
    this.sourceId,
    this.columns = const [],
    this.rows = const [],
    this.recordIds = const [],
    ColumnMapping? mapping,
    this.copies = 1,
    this.copiesField,
    this.from,
    this.to,
    this.printer,
    this.current = 0,
    this.plan,
    this.error,
  }) : _mapping = mapping;

  final LabelDocument? template;
  final String? sourceId;
  final List<String> columns;
  final List<ImportedRow> rows;
  final List<int> recordIds;
  final ColumnMapping? _mapping;
  ColumnMapping get mapping => _mapping ?? ColumnMapping();
  final int copies;
  final String? copiesField;
  final int? from, to;
  final PrinterSetup? printer;
  final int current;
  final BatchPlan? plan;
  final String? error;

  Set<String> get fields => template == null ? const {} : MergeEngine.dataFields(template!);
  List<Map<String, Object?>> get records => [for (final r in rows) mapping.recordFor(r)];
}

class BatchController extends Notifier<BatchState> {
  BatchController(this.designId);
  final String designId;

  @override
  BatchState build() {
    _load();
    return const BatchState();
  }

  Future<void> _load() async {
    final doc = await ref.read(designRepositoryProvider).load(designId);
    // Start on the default printer so the batch is one confirm away.
    final printer = await ref.read(printerRepositoryProvider).defaultPrinter();
    state = _replan(
      BatchState(
        template: doc,
        printer: state.printer ?? printer,
        error: doc == null ? 'design.missing' : null,
      ),
    );
  }

  Future<void> selectSource(String? id) async {
    if (id == null) {
      state = _replan(
        BatchState(template: state.template, printer: state.printer, copies: state.copies),
      );
      return;
    }
    final repo = ref.read(dataSourceRepositoryProvider);
    final s = await repo.get(id);
    final rows = await repo.records(id);
    final ids = await repo.recordIds(id);
    final cols = s?.columns ?? const <String>[];
    final saved = s?.mapping;
    final mapping = saved != null && saved.columns.isNotEmpty
        ? saved
        : ColumnMapper.suggest(state.fields, cols);
    final qty = cols.where((c) => synonymGroupOf(c) == 'qty').firstOrNull;
    state = _replan(
      BatchState(
        template: state.template,
        sourceId: id,
        columns: cols,
        rows: rows,
        recordIds: ids,
        mapping: mapping,
        copies: state.copies,
        copiesField: qty,
        printer: state.printer,
      ),
    );
  }

  void setMapping(String field, String? column) {
    final m = state.mapping.withColumn(field, column);
    if (state.sourceId != null) {
      ref.read(dataSourceRepositoryProvider).saveMapping(state.sourceId!, m);
    }
    state = _replan(_copy(mapping: m));
  }

  void setCopies(int n) => state = _replan(_copy(copies: n.clamp(1, 999)));
  void setCopiesField(String? f) => state = _replan(_copy(copiesField: () => f));
  void setRange(int? from, int? to) => state = _replan(_copy(from: () => from, to: () => to));
  void setPrinter(PrinterSetup? p) => state = _replan(_copy(printer: () => p));

  void go(int index) {
    final n = state.plan?.records.length ?? 0;
    if (n == 0) return;
    state = _copy(current: index.clamp(0, n - 1));
  }

  BatchState _copy({
    ColumnMapping? mapping,
    int? copies,
    String? Function()? copiesField,
    int? Function()? from,
    int? Function()? to,
    PrinterSetup? Function()? printer,
    int? current,
  }) => BatchState(
    template: state.template,
    sourceId: state.sourceId,
    columns: state.columns,
    rows: state.rows,
    recordIds: state.recordIds,
    mapping: mapping ?? state.mapping,
    copies: copies ?? state.copies,
    copiesField: copiesField == null ? state.copiesField : copiesField(),
    from: from == null ? state.from : from(),
    to: to == null ? state.to : to(),
    printer: printer == null ? state.printer : printer(),
    current: current ?? state.current,
    plan: state.plan,
  );

  /// Planner for the chosen printer, or the TLP 2844 defaults sized to the
  /// label when no printer is set up yet (preview still works).
  PrintPlanner plannerFor(BatchState s) {
    final p = s.printer;
    if (p != null) return PrintPlanner(printer: p.info, profile: p.profile);
    final info = DesignAdvisor.defaultPrinter;
    final c = s.template!.canvas;
    return PrintPlanner(
      printer: info,
      profile: PrinterProfile(
        id: 'preview',
        printerId: info.id,
        name: 'preview',
        widthHmm: c.width.clamp(100, 1 << 20),
        heightHmm: c.height.clamp(100, 1 << 20),
      ),
    );
  }

  BatchState _replan(BatchState s) {
    final t = s.template;
    if (t == null) return s;
    final records = s.rows.isEmpty ? [SampleData.recordFor(t)] : s.records;
    try {
      final plan = BatchPlanner.plan(
        template: t,
        records: records,
        planner: plannerFor(s),
        options: BatchOptions(
          copies: s.copies,
          copiesField: s.rows.isEmpty ? null : s.copiesField,
          from: s.from,
          to: s.to,
        ),
      );
      return BatchState(
        template: t,
        sourceId: s.sourceId,
        columns: s.columns,
        rows: s.rows,
        recordIds: s.recordIds,
        mapping: s.mapping,
        copies: s.copies,
        copiesField: s.copiesField,
        from: s.from,
        to: s.to,
        printer: s.printer,
        current: s.current.clamp(0, plan.records.isEmpty ? 0 : plan.records.length - 1),
        plan: plan,
      );
    } on BatchException catch (e) {
      return BatchState(
        template: t,
        sourceId: s.sourceId,
        columns: s.columns,
        rows: s.rows,
        recordIds: s.recordIds,
        mapping: s.mapping,
        copies: s.copies,
        copiesField: s.copiesField,
        printer: s.printer,
        error: e.code,
      );
    }
  }
}

final batchControllerProvider = NotifierProvider.autoDispose
    .family<BatchController, BatchState, String>(BatchController.new);
