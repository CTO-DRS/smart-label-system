import 'dart:convert';
import 'dart:typed_data';

import 'package:meta/meta.dart';

/// Wire version. The host refuses jobs with another `v`.
/// 2 (v0.5.0): trusted devices and per-request HMAC replace bearer tokens.
const lanProtocolVersion = 2;

/// Largest request body the host reads (a 104 mm × 300 mm label at 300 dpi
/// is about 0.6 MB as base64).
const lanMaxBodyBytes = 4 * 1024 * 1024;
const lanMaxDots = 4800;
const lanMaxCopies = 100;

/// Error codes in `{"error": code}` bodies. The app maps each to an Arabic
/// message.
abstract final class LanError {
  static const badPin = 'bad_pin';
  static const locked = 'locked';
  static const rateLimited = 'rate_limited';
  static const unauthorized = 'unauthorized';
  static const forbidden = 'not_lan';
  static const badJob = 'bad_job';
  static const unknownPrinter = 'unknown_printer';
  static const printFailed = 'print_failed';
  static const tooLarge = 'too_large';
  static const notFound = 'not_found';

  /// The PC has not allowed sync from trusted devices.
  static const syncOff = 'sync_off';
  static const syncFailed = 'sync_failed';

  /// The phone speaks an older protocol (v0.4.0 bearer tokens).
  static const oldClient = 'old_client';
}

class LanException implements Exception {
  const LanException(this.code, [this.detail]);
  final String code;
  final String? detail;
  @override
  String toString() => 'LanException($code${detail == null ? '' : ': $detail'})';
}

/// A printer the host offers, with what the phone needs to render for it.
@immutable
class LanPrinter {
  const LanPrinter({
    required this.id,
    required this.name,
    required this.dpi,
    required this.maxWidthDots,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final int dpi;
  final int maxWidthDots;
  final bool isDefault;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'dpi': dpi,
    'maxWidthDots': maxWidthDots,
    'isDefault': isDefault,
  };

  static LanPrinter fromJson(Map<String, Object?> j) {
    final id = j['id'], name = j['name'], dpi = j['dpi'], w = j['maxWidthDots'];
    if (id is! String || name is! String || dpi is! int || w is! int) {
      throw const LanException(LanError.badJob, 'printer');
    }
    return LanPrinter(
      id: id,
      name: name,
      dpi: dpi,
      maxWidthDots: w,
      isDefault: j['isDefault'] == true,
    );
  }
}

/// One print job: an already rendered 1-bit label (rows of packed bits,
/// MSB first, 1 = black, `((widthDots + 7) >> 3) * heightDots` bytes) for
/// one host printer, rendered by the phone at that printer's [dpi].
@immutable
class LanJob {
  LanJob({
    required this.printerId,
    required this.copies,
    required this.dpi,
    required this.widthHmm,
    required this.heightHmm,
    required this.widthDots,
    required this.heightDots,
    required this.bits,
    this.name = '',
  });

  final String printerId;
  final int copies;
  final int dpi;

  /// Label size in hundredths of a millimetre (the design's canvas).
  final int widthHmm, heightHmm;
  final int widthDots, heightDots;
  final Uint8List bits;

  /// Design name, for the host's job log only.
  final String name;

  static int bytesFor(int w, int h) => ((w + 7) >> 3) * h;

  Map<String, Object?> toJson() => {
    'v': lanProtocolVersion,
    'printerId': printerId,
    'copies': copies,
    'name': name,
    'label': {
      'dpi': dpi,
      'widthHmm': widthHmm,
      'heightHmm': heightHmm,
      'widthDots': widthDots,
      'heightDots': heightDots,
      'bits': base64.encode(bits),
    },
  };

  /// Validates everything; throws [LanException] `bad_job` with the field
  /// that is wrong.
  static LanJob fromJson(Object? raw) {
    Never bad(String why) => throw LanException(LanError.badJob, why);
    if (raw is! Map<String, Object?>) bad('body');
    if (raw['v'] != lanProtocolVersion) bad('v');
    final printerId = raw['printerId'], copies = raw['copies'], label = raw['label'];
    if (printerId is! String || printerId.isEmpty) bad('printerId');
    if (copies is! int || copies < 1 || copies > lanMaxCopies) bad('copies');
    if (label is! Map<String, Object?>) bad('label');
    int dim(String k, int min, int max) {
      final v = label[k];
      if (v is! int || v < min || v > max) bad(k);
      return v;
    }

    final dpi = dim('dpi', 100, 600);
    final w = dim('widthDots', 1, lanMaxDots), h = dim('heightDots', 1, lanMaxDots);
    final wh = dim('widthHmm', 100, 100000), hh = dim('heightHmm', 100, 100000);
    final b64 = label['bits'];
    if (b64 is! String) bad('bits');
    final Uint8List bits;
    try {
      bits = base64.decode(b64);
    } on FormatException {
      bad('bits');
    }
    if (bits.length != bytesFor(w, h)) bad('bits_length');
    final name = raw['name'];
    return LanJob(
      printerId: printerId,
      copies: copies,
      dpi: dpi,
      widthHmm: wh,
      heightHmm: hh,
      widthDots: w,
      heightDots: h,
      bits: bits,
      name: name is String ? (name.length > 80 ? name.substring(0, 80) : name) : '',
    );
  }
}

/// One line of the host's job log.
@immutable
class LanJobRecord {
  const LanJobRecord({
    required this.at,
    required this.device,
    required this.printerName,
    required this.name,
    required this.copies,
    this.error,
  });
  final DateTime at;
  final String device;
  final String printerName;
  final String name;
  final int copies;
  final String? error;
  bool get ok => error == null;
}
