import 'package:flutter/material.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/transport_factory.dart';
import 'form_fields.dart';

/// Builds one labelled text field bound to a controller key.
typedef FieldBuilder =
    Widget Function(String key, String label, {String? Function(String?)? validator});

/// Transport picker plus the fields each transport needs.
class ConnectionFields extends StatelessWidget {
  const ConnectionFields({
    super.key,
    required this.transport,
    required this.transports,
    required this.onTransportChanged,
    required this.field,
    required this.onDiscover,
  });

  final TransportKind transport;
  final List<TransportKind> transports;
  final ValueChanged<TransportKind> onTransportChanged;
  final FieldBuilder field;
  final VoidCallback onDiscover;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String? req(String? v) => requiredText(context, v);
    String? num(String? v) => intText(context, v);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.connection),
        DropdownButtonFormField<TransportKind>(
          key: const Key('transport'),
          initialValue: transport,
          items: [
            for (final t in transports)
              DropdownMenuItem(
                value: t,
                child: Text(switch (t) {
                  TransportKind.winspool => l.transportWinspool,
                  TransportKind.usb => l.transportUsb,
                  TransportKind.tcp => l.transportTcp,
                  TransportKind.serial => l.transportSerial,
                  TransportKind.system => l.transportSystem,
                  TransportKind.bluetooth => l.transportBluetooth,
                }),
              ),
          ],
          onChanged: (t) => onTransportChanged(t!),
        ),
        const SizedBox(height: SlsSpace.md),
        ...switch (transport) {
          TransportKind.winspool => [
            field(TransportParams.printerName, l.windowsPrinter, validator: req),
          ],
          TransportKind.usb => [field(TransportParams.usbDevice, l.usbDevice, validator: req)],
          TransportKind.tcp => [
            field(TransportParams.host, l.host, validator: req),
            field(TransportParams.port, l.port, validator: num),
          ],
          TransportKind.serial => [
            field(TransportParams.comPort, l.comPort, validator: req),
            field(TransportParams.baud, l.baudRate, validator: num),
          ],
          TransportKind.system => <Widget>[],
          TransportKind.bluetooth => [
            field(TransportParams.btAddress, l.btAddress, validator: req),
          ],
        },
        if (transport == TransportKind.winspool ||
            transport == TransportKind.usb ||
            transport == TransportKind.bluetooth)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: onDiscover,
              icon: const Icon(Icons.search),
              label: Text(l.findPrinters),
            ),
          ),
      ],
    );
  }
}

/// Label stock: size, media sensing, speed, darkness, direction.
class MediaFields extends StatelessWidget {
  const MediaFields({
    super.key,
    required this.field,
    required this.media,
    required this.onMedia,
    required this.speed,
    required this.onSpeed,
    required this.density,
    required this.onDensity,
    required this.direction,
    required this.onDirection,
  });

  final FieldBuilder field;
  final MediaType media;
  final ValueChanged<MediaType> onMedia;
  final int speed;
  final ValueChanged<int> onSpeed;
  final double density;
  final ValueChanged<double> onDensity;
  final PrintDirection direction;
  final ValueChanged<PrintDirection> onDirection;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String? mm(String? v) => mmText(context, v);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.mediaProfile),
        field('w', l.labelWidthMm, validator: mm),
        field('h', l.labelHeightMm, validator: mm),
        SegmentedButton<MediaType>(
          segments: [
            ButtonSegment(value: MediaType.gap, label: Text(l.mediaGap)),
            ButtonSegment(value: MediaType.blackMark, label: Text(l.mediaBlackMark)),
            ButtonSegment(value: MediaType.continuous, label: Text(l.mediaContinuous)),
          ],
          selected: {media},
          onSelectionChanged: (s) => onMedia(s.first),
        ),
        const SizedBox(height: SlsSpace.md),
        field('gap', l.gapMm, validator: mm),
        // TLP/LP 2844 accepts S2, S3, S4 (EPL Programming Guide p.144).
        LabeledRow(
          label: l.speed,
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 2, label: Text('2 ips')),
              ButtonSegment(value: 3, label: Text('2.5 ips')),
              ButtonSegment(value: 4, label: Text('3.5 ips')),
            ],
            selected: {speed.clamp(2, 4)},
            onSelectionChanged: (s) => onSpeed(s.first),
          ),
        ),
        const SizedBox(height: SlsSpace.md),
        Text('${l.density}: ${density.round()}'),
        Slider(value: density, min: 0, max: 15, divisions: 15, onChanged: onDensity),
        SegmentedButton<PrintDirection>(
          segments: [
            ButtonSegment(value: PrintDirection.topFirst, label: Text(l.directionTop)),
            ButtonSegment(value: PrintDirection.bottomFirst, label: Text(l.directionBottom)),
          ],
          selected: {direction},
          onSelectionChanged: (s) => onDirection(s.first),
        ),
      ],
    );
  }
}
