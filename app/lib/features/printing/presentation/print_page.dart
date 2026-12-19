import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/printer_repository.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/required_check.dart';
import '../application/print_service.dart';
import '../application/printing_providers.dart';
import 'bitmap_view.dart';
import 'print_feedback.dart';
import 'thermal_preview_view.dart';
import '../../lan/application/lan_providers.dart';
import '../../smart/application/smart_providers.dart';
import '../../smart/presentation/help_button.dart';
import '../../team/presentation/approval_dialog.dart';

/// Print dialog with an exact 1-bit preview of what will be sent.
class PrintPage extends ConsumerStatefulWidget {
  const PrintPage({super.key, required this.designId, this.thermal = false});
  final String designId;

  /// Opens with «معاينة حرارية» on (editor menu).
  final bool thermal;

  @override
  ConsumerState<PrintPage> createState() => _PrintPageState();
}

class _PrintPageState extends ConsumerState<PrintPage> {
  LabelDocument? _doc;
  PrinterSetup? _printer;
  var _copies = 1;
  var _mode = PlanMode.auto;
  PreparedJob? _job;
  Object? _error;
  var _busy = false;
  late var _thermal = widget.thermal;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final doc = await ref.read(designRepositoryProvider).load(widget.designId);
    final p = await ref.read(printerRepositoryProvider).defaultPrinter();
    if (!mounted) return;
    setState(() {
      _doc = doc;
      _printer = p;
    });
    await _prepare();
  }

  Future<void> _prepare() async {
    final doc = _doc, p = _printer;
    if (doc == null || p == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final job = await ref
          .read(printServiceProvider)
          .prepare(doc, p, copies: _copies, mode: _mode);
      if (mounted) setState(() => _job = job);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _job = null;
          _error = e;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _print() async {
    final l = AppLocalizations.of(context);
    final job = _job, doc = _doc;
    if (job == null) return;
    if (doc != null && !await ensureRequiredFilled(context, doc)) return;
    if (!mounted) return;
    final approved = await ensureApproved(
      context,
      ref,
      labels: _copies,
      designId: widget.designId,
      title: doc?.name,
    );
    if (!approved || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(printServiceProvider).printDesign(job);
      ref.read(guidanceMemoryProvider.notifier).master('print');
      if (mounted) showSnack(context, l.sentBytes('${job.bytes.length}'));
    } on Object catch (e) {
      if (mounted) showSnack(context, printErrorText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final printers = ref.watch(printersProvider).value ?? const <PrinterSetup>[];
    final job = _job;
    final lan = ref.watch(lanClientSupportedProvider);
    final lanButton = OutlinedButton.icon(
      key: const Key('lan-print'),
      onPressed: () => context.go('/lan-print/${widget.designId}'),
      icon: const Icon(Icons.computer_rounded),
      label: Text(l.lanPrintViaPc),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.printPreview),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.go('/editor/${widget.designId}'),
        ),
        actions: const [HelpButton(screen: 'print')],
      ),
      body: printers.isEmpty && _printer == null
          ? EmptyState(
              icon: Icons.print_disabled_outlined,
              message: l.noPrinterSelected,
              action: Wrap(
                spacing: SlsSpace.md,
                runSpacing: SlsSpace.sm,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton(
                    onPressed: () => context.go('/printers/edit/new'),
                    child: Text(l.addPrinter),
                  ),
                  if (lan) lanButton,
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(SlsSpace.xl),
              children: [
                Wrap(
                  spacing: SlsSpace.lg,
                  runSpacing: SlsSpace.md,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: DropdownButton<String>(
                        key: const Key('print-printer'),
                        isExpanded: true,
                        value: _printer?.info.id,
                        items: [
                          for (final s in printers)
                            DropdownMenuItem(
                              value: s.info.id,
                              child: Text(s.info.displayName, overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: (id) {
                          setState(() => _printer = printers.firstWhere((s) => s.info.id == id));
                          _prepare();
                        },
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: Text(l.copies)),
                        IconButton(
                          tooltip: l.semCopiesLess,
                          icon: const Icon(Icons.remove),
                          onPressed: _copies > 1 ? () => setState(() => _copies--) : null,
                        ),
                        Text('$_copies', key: const Key('copies')),
                        IconButton(
                          tooltip: l.semCopiesMore,
                          icon: const Icon(Icons.add),
                          onPressed: _copies < 999 ? () => setState(() => _copies++) : null,
                        ),
                      ],
                    ),
                    SegmentedButton<PlanMode>(
                      segments: [
                        ButtonSegment(value: PlanMode.auto, label: Text(l.modeAuto)),
                        ButtonSegment(value: PlanMode.fullRaster, label: Text(l.modeFullRaster)),
                      ],
                      selected: {_mode},
                      onSelectionChanged: (s) {
                        setState(() => _mode = s.first);
                        _prepare();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: SlsSpace.md),
                Text(
                  l.hardwareWarning,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: SlsSpace.md),
                if (_busy) const LinearProgressIndicator(),
                if (_error != null)
                  Text(
                    printErrorText(l, _error!),
                    key: const Key('print-error'),
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                if (job != null) ...[
                  SwitchListTile(
                    key: const Key('thermal-toggle'),
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.grid_on_rounded),
                    title: Text(l.thermalPreview),
                    value: _thermal,
                    onChanged: (v) => setState(() => _thermal = v),
                  ),
                  if (_thermal)
                    ThermalPreviewSection(job: job)
                  else
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 520),
                        child: BitmapView(key: const Key('print-bitmap'), bitmap: job.preview),
                      ),
                    ),
                  const SizedBox(height: SlsSpace.md),
                  Text(l.pathLabel(job.plan.path.name), key: const Key('print-path')),
                  Text(
                    l.payloadInfo(
                      '${job.plan.gwPayloadBytes}',
                      '${job.plan.imageBufferBytes}',
                      '${job.plan.memoryBytes}',
                    ),
                  ),
                  Text(l.previewNote, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: SlsSpace.sm),
                  Wrap(
                    spacing: SlsSpace.xs,
                    runSpacing: SlsSpace.xs,
                    children: [
                      for (final d in job.plan.decisions)
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            '${_name(d.elementId)}: '
                            '${d.path == ElementPath.native ? l.native : l.bitmap} (${d.reason})',
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: SlsSpace.xl),
                FilledButton.icon(
                  key: const Key('do-print'),
                  onPressed: job == null || _busy ? null : _print,
                  icon: const Icon(Icons.print),
                  label: Text(l.print),
                ),
                if (lan) ...[const SizedBox(height: SlsSpace.sm), lanButton],
              ],
            ),
    );
  }

  String _name(String id) {
    final e = _doc?.elementById(id);
    if (e == null) return id;
    return e.name ?? (e is TextElement ? e.text : e.kind.name);
  }
}
