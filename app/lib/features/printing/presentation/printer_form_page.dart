import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:uuid/uuid.dart';

import '../../../data/repositories/printer_repository.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/printing_providers.dart';
import '../application/transport_factory.dart';
import 'form_fields.dart';
import 'print_feedback.dart';
import 'printer_delete.dart';
import 'printer_form_sections.dart';
import 'printer_language_ui.dart';
import '../../smart/presentation/help_button.dart';

/// Add or edit a printer and its label stock profile.
class PrinterFormPage extends ConsumerStatefulWidget {
  const PrinterFormPage({super.key, required this.printerId});

  /// `new` for a new printer.
  final String printerId;

  @override
  ConsumerState<PrinterFormPage> createState() => _PrinterFormPageState();
}

class _PrinterFormPageState extends ConsumerState<PrinterFormPage> {
  final _form = GlobalKey<FormState>();
  final _c = <String, TextEditingController>{};
  var _language = PrinterLanguage.epl2;
  var _transport = availableTransports().first;
  var _media = MediaType.gap;
  var _direction = PrintDirection.topFirst;
  var _dpi = 203;
  var _speed = 3;
  var _density = 8.0;
  var _isDefault = true;
  String? _profileId;
  PrinterSetup? _orig;
  var _loaded = false;

  TextEditingController c(String k, [String init = '']) =>
      _c.putIfAbsent(k, () => TextEditingController(text: init));

  @override
  void initState() {
    super.initState();
    for (final (k, v) in [
      ('name', 'Zebra TLP 2844'),
      ('model', 'TLP 2844'),
      ('maxDots', '832'),
      ('memKb', '256'),
      ('w', '50'),
      ('h', '25'),
      ('gap', '3'),
      ('dx', '0'),
      ('dy', '0'),
      (TransportParams.port, '9100'),
      (TransportParams.baud, '9600'),
    ]) {
      c(k, v);
    }
    _load();
  }

  Future<void> _load() async {
    if (widget.printerId != 'new') {
      final s = await ref.read(printerRepositoryProvider).get(widget.printerId);
      if (s != null) {
        _orig = s;
        final i = s.info, p = s.profile;
        c('name').text = i.displayName;
        c('model').text = i.model;
        c('maxDots').text = '${i.maxWidthDots}';
        c('memKb').text = '${i.imageMemoryBytes ~/ 1024}';
        c('w').text = formatMm(Hmm(p.widthHmm));
        c('h').text = formatMm(Hmm(p.heightHmm));
        c('gap').text = formatMm(Hmm(p.gapHmm));
        c('dx').text = '${p.offsetXDots}';
        c('dy').text = '${p.offsetYDots}';
        i.transportParams.forEach((k, v) => c(k).text = v);
        _language = i.language;
        _transport = i.transport;
        _dpi = i.dpi;
        _media = p.media;
        _direction = p.direction;
        _speed = p.speed;
        _density = p.density.toDouble();
        _isDefault = s.isDefault;
        _profileId = p.id;
      }
    }
    if (mounted) setState(() => _loaded = true);
  }

  @override
  void dispose() {
    for (final x in _c.values) {
      x.dispose();
    }
    super.dispose();
  }

  Map<String, String> _params() {
    String v(String k) => c(k).text.trim();
    return switch (_transport) {
      TransportKind.winspool => {TransportParams.printerName: v(TransportParams.printerName)},
      TransportKind.tcp => {
        TransportParams.host: v(TransportParams.host),
        TransportParams.port: v(TransportParams.port),
      },
      TransportKind.serial => {
        TransportParams.comPort: v(TransportParams.comPort).toUpperCase(),
        TransportParams.baud: v(TransportParams.baud),
      },
      TransportKind.usb => {TransportParams.usbDevice: v(TransportParams.usbDevice)},
      TransportKind.system => const {},
      TransportKind.bluetooth => {
        TransportParams.btAddress: v(TransportParams.btAddress).toUpperCase(),
      },
    };
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if (!_form.currentState!.validate()) return;
    try {
      final id = widget.printerId == 'new' ? const Uuid().v4() : widget.printerId;
      int n(String k) => int.parse(normalizeDigits(c(k).text.trim()));
      final info = PrinterInfo(
        id: id,
        displayName: c('name').text.trim(),
        model: c('model').text.trim(),
        language: _language,
        transport: _transport,
        transportParams: _params(),
        dpi: _dpi,
        maxWidthDots: n('maxDots'),
        imageMemoryBytes: n('memKb') * 1024,
      );
      final profile = PrinterProfile(
        id: _profileId ?? const Uuid().v4(),
        printerId: id,
        name: '${c('w').text}×${c('h').text} mm',
        media: _media,
        widthHmm: parseMm(c('w').text)!.value,
        heightHmm: parseMm(c('h').text)!.value,
        gapHmm: parseMm(c('gap').text)!.value,
        speed: _speed,
        density: _density.round(),
        direction: _direction,
        offsetXDots: n('dx'),
        offsetYDots: n('dy'),
      );
      // A verified (locked) printer stays verified only while what the test
      // label proved is unchanged: language, resolution, head and label size.
      final o = _orig;
      final keep =
          o != null &&
          o.info.language == info.language &&
          o.info.dpi == info.dpi &&
          o.info.maxWidthDots == info.maxWidthDots &&
          o.profile.widthHmm == profile.widthHmm &&
          o.profile.heightHmm == profile.heightHmm;
      await ref
          .read(printerRepositoryProvider)
          .save(
            PrinterSetup(
              info,
              profile,
              isDefault: _isDefault,
              verifiedAt: keep ? o.verifiedAt : null,
              detectedAs: o?.detectedAs,
              stockPresetId: o?.stockPresetId,
            ),
          );
      if (mounted) context.go('/printers');
    } on Object catch (e) {
      if (mounted) showSnack(context, l.printFailed('$e'));
    }
  }

  Future<void> _discover() async {
    final l = AppLocalizations.of(context);
    try {
      final found = await discoverPrinters(_transport);
      if (!mounted) return;
      final key = switch (_transport) {
        TransportKind.usb => TransportParams.usbDevice,
        TransportKind.bluetooth => TransportParams.btAddress,
        _ => TransportParams.printerName,
      };
      final pick = await showDialog<String>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text(l.findPrinters),
          children: found.isEmpty
              ? [Padding(padding: const EdgeInsets.all(SlsSpace.lg), child: Text(l.noneFound))]
              : [
                  for (final (v, label) in found)
                    SimpleDialogOption(onPressed: () => Navigator.pop(ctx, v), child: Text(label)),
                ],
        ),
      );
      if (pick != null) setState(() => c(key).text = pick);
    } on Object catch (e) {
      if (mounted) showSnack(context, l.printFailed('$e'));
    }
  }

  Widget _field(String k, String label, {String? Function(String?)? validator}) =>
      LabeledField(controller: c(k), fieldKey: Key('field-$k'), label: label, validator: validator);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (!_loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final transports = {...availableTransports(), _transport}.toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.printerId == 'new' ? l.addPrinter : l.editPrinter),
        actions: [
          const HelpButton(screen: 'printers'),
          if (widget.printerId != 'new')
            IconButton(
              tooltip: l.deletePrinter,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => deletePrinterWithUndo(context, ref, widget.printerId),
            ),
          FilledButton(key: const Key('save-printer'), onPressed: _save, child: Text(l.save)),
          const SizedBox(width: SlsSpace.md),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(SlsSpace.xl),
          children: [
            _field('name', l.printerName, validator: (v) => requiredText(context, v)),
            _field('model', l.printerModel, validator: (v) => requiredText(context, v)),
            SectionHeader(l.printerLanguage),
            LanguagePicker(value: _language, onChanged: (v) => setState(() => _language = v)),
            const SizedBox(height: SlsSpace.lg),
            ConnectionFields(
              transport: _transport,
              transports: transports,
              onTransportChanged: (t) => setState(() => _transport = t),
              field: _field,
              onDiscover: _discover,
            ),
            const SizedBox(height: SlsSpace.lg),
            LabeledRow(
              label: l.dpi,
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 203, label: Text('203')),
                  ButtonSegment(value: 300, label: Text('300')),
                  ButtonSegment(value: 600, label: Text('600')),
                ],
                selected: {_dpi},
                onSelectionChanged: (s) => setState(() => _dpi = s.first),
              ),
            ),
            const SizedBox(height: SlsSpace.md),
            _field('maxDots', l.maxWidthDots, validator: (v) => intText(context, v)),
            _field('memKb', l.memoryKb, validator: (v) => intText(context, v)),
            MediaFields(
              field: _field,
              media: _media,
              onMedia: (v) => setState(() => _media = v),
              speed: _speed,
              onSpeed: (v) => setState(() => _speed = v),
              density: _density,
              onDensity: (v) => setState(() => _density = v),
              direction: _direction,
              onDirection: (v) => setState(() => _direction = v),
            ),
            const SizedBox(height: SlsSpace.md),
            _field('dx', l.offsetX, validator: (v) => intText(context, v)),
            _field('dy', l.offsetY, validator: (v) => intText(context, v)),
            SwitchListTile(
              value: _isDefault,
              onChanged: (v) => setState(() => _isDefault = v),
              title: Text(l.setDefault),
            ),
          ],
        ),
      ),
    );
  }
}
