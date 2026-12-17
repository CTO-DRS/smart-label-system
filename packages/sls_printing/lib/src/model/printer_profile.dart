import 'package:meta/meta.dart';

import '../raster/memory.dart';

/// Printer command language. `raster` = whole label as one EPL2 `GW` image;
/// `tspl` = TSC TSPL/TSPL2; `escpos` = Epson ESC/POS raster (`GS v 0`);
/// `cpcl` = Zebra CPCL (bitmap only); `systemDriver` = no command language:
/// the rendered label goes through the operating system's printer driver
/// (Windows GDI, Android print framework). Stored by [Enum.name].
enum PrinterLanguage { epl2, zpl, raster, tspl, escpos, cpcl, systemDriver }

/// How bytes reach the printer. `system` = the OS print system (used with
/// [PrinterLanguage.systemDriver] on Android; on Windows the driver path uses
/// the `winspool` printer name).
/// Stored by name; new kinds are appended (`bluetooth` = Android SPP, v0.5.0).
enum TransportKind { winspool, usb, tcp, serial, system, bluetooth }

/// Media sensing type.
enum MediaType { gap, blackMark, continuous }

/// Print direction (EPL2 `ZT` / `ZB`).
enum PrintDirection { topFirst, bottomFirst }

/// A physical printer known to the app.
@immutable
class PrinterInfo {
  PrinterInfo({
    required this.id,
    required this.displayName,
    required this.model,
    required this.language,
    required this.transport,
    this.transportParams = const {},
    required this.dpi,
    required this.maxWidthDots,
    this.imageMemoryBytes = MemoryEstimate.tlp2844SramBytes,
  }) {
    if (id.isEmpty || displayName.trim().isEmpty) {
      throw ArgumentError('id/name');
    }
    if (dpi < 100 || dpi > 1200) throw RangeError.range(dpi, 100, 1200, 'dpi');
    if (maxWidthDots < 8 || maxWidthDots > 10000) {
      throw RangeError.range(maxWidthDots, 8, 10000, 'maxWidthDots');
    }
    if (imageMemoryBytes < 16 * 1024) throw RangeError.value(imageMemoryBytes, 'imageMemoryBytes');
  }

  final String id;
  final String displayName;
  final String model;
  final PrinterLanguage language;
  final TransportKind transport;
  final Map<String, String> transportParams;
  final int dpi;
  final int maxWidthDots;

  /// Image memory the planner checks the label buffer against.
  final int imageMemoryBytes;

  /// Maximum printable width in hmm.
  int get maxWidthHmm => (maxWidthDots * 2540 / dpi).floor();
}

/// Media and darkness settings for one printer + label stock. A snapshot of
/// this is stored with every print job so reprints are identical.
@immutable
class PrinterProfile {
  PrinterProfile({
    required this.id,
    required this.printerId,
    required this.name,
    this.media = MediaType.gap,
    required this.widthHmm,
    required this.heightHmm,
    this.gapHmm = 300,
    this.speed = 3,
    this.density = 8,
    this.direction = PrintDirection.topFirst,
    this.offsetXDots = 0,
    this.offsetYDots = 0,
  }) {
    if (widthHmm < 100 || heightHmm < 100) {
      throw ArgumentError('label size too small');
    }
    if (gapHmm < 0 || gapHmm > 2000) {
      throw RangeError.range(gapHmm, 0, 2000, 'gapHmm');
    }
    if (density < 0 || density > 15) {
      throw RangeError.range(density, 0, 15, 'density');
    }
    if (speed < 1 || speed > 12) throw RangeError.range(speed, 1, 12, 'speed');
    if (offsetXDots.abs() > 400 || offsetYDots.abs() > 400) {
      throw ArgumentError('offset out of range');
    }
  }

  final String id;
  final String printerId;
  final String name;
  final MediaType media;
  final int widthHmm;
  final int heightHmm;
  final int gapHmm;

  /// Speed setting as the printer understands it (inches/second class).
  final int speed;

  /// Darkness 0–15 (EPL2 `D`).
  final int density;
  final PrintDirection direction;
  final int offsetXDots;
  final int offsetYDots;

  Map<String, Object?> toJson() => {
    'id': id,
    'printerId': printerId,
    'name': name,
    'media': media.name,
    'widthHmm': widthHmm,
    'heightHmm': heightHmm,
    'gapHmm': gapHmm,
    'speed': speed,
    'density': density,
    'direction': direction.name,
    'offsetXDots': offsetXDots,
    'offsetYDots': offsetYDots,
  };

  factory PrinterProfile.fromJson(Map<String, Object?> j) {
    T get<T>(String k) {
      final v = j[k];
      if (v is! T) throw FormatException('PrinterProfile.$k');
      return v;
    }

    E en<E extends Enum>(String k, List<E> values) {
      final n = get<String>(k);
      return values.firstWhere(
        (v) => v.name == n,
        orElse: () => throw FormatException('PrinterProfile.$k'),
      );
    }

    return PrinterProfile(
      id: get<String>('id'),
      printerId: get<String>('printerId'),
      name: get<String>('name'),
      media: en('media', MediaType.values),
      widthHmm: get<int>('widthHmm'),
      heightHmm: get<int>('heightHmm'),
      gapHmm: get<int>('gapHmm'),
      speed: get<int>('speed'),
      density: get<int>('density'),
      direction: en('direction', PrintDirection.values),
      offsetXDots: get<int>('offsetXDots'),
      offsetYDots: get<int>('offsetYDots'),
    );
  }
}
