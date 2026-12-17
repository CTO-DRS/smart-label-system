import 'dart:io';
import 'dart:math';

import 'package:meta/meta.dart';

/// Default host port. Configurable in the app settings.
const lanDefaultPort = 8787;

/// A fresh 6-digit PIN from a cryptographic random source. Leading zeros
/// are kept ("004211").
String generatePin([Random? random]) {
  final r = random ?? Random.secure();
  return List.generate(6, (_) => r.nextInt(10)).join();
}

bool isValidPin(String pin) => RegExp(r'^\d{6}$').hasMatch(pin);

/// Compares two strings in time that depends only on their length, so a
/// wrong PIN or token does not leak how many characters matched.
bool constantTimeEquals(String a, String b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return diff == 0;
}

/// What the host's QR code holds: `ip:port:pin` (IPv4 only), e.g.
/// `192.168.1.20:8787:042113`.
@immutable
class PairingPayload {
  const PairingPayload(this.host, this.port, this.pin);

  final String host;
  final int port;
  final String pin;

  String encode() => '$host:$port:$pin';

  /// Parses a scanned or typed payload. Returns `null` for anything that is
  /// not exactly a private IPv4 address, a port and a 6-digit PIN.
  static PairingPayload? tryParse(String raw) {
    final parts = raw.trim().split(':');
    if (parts.length != 3) return null;
    final ip = InternetAddress.tryParse(parts[0]);
    final port = int.tryParse(parts[1]);
    if (ip == null || ip.type != InternetAddressType.IPv4 || !isLanAddress(ip)) return null;
    if (port == null || port < 1 || port > 65535) return null;
    if (!isValidPin(parts[2])) return null;
    return PairingPayload(parts[0], port, parts[2]);
  }

  @override
  bool operator ==(Object other) =>
      other is PairingPayload && other.host == host && other.port == port && other.pin == pin;

  @override
  int get hashCode => Object.hash(host, port, pin);
}

/// True for loopback and private/link-local ranges: 127/8, 10/8,
/// 172.16/12, 192.168/16, 169.254/16; IPv6 ::1, fc00::/7, fe80::/10.
/// The host refuses every other peer.
bool isLanAddress(InternetAddress a) {
  final b = a.rawAddress;
  if (a.type == InternetAddressType.IPv4) {
    return b[0] == 127 ||
        b[0] == 10 ||
        (b[0] == 172 && b[1] >= 16 && b[1] <= 31) ||
        (b[0] == 192 && b[1] == 168) ||
        (b[0] == 169 && b[1] == 254);
  }
  if (a.type == InternetAddressType.IPv6) {
    if (a.isLoopback) return true;
    // IPv4-mapped (::ffff:a.b.c.d): judge the IPv4 part.
    final mapped = b.sublist(0, 10).every((x) => x == 0) && b[10] == 0xff && b[11] == 0xff;
    if (mapped) return isLanAddress(InternetAddress.fromRawAddress(b.sublist(12)));
    return (b[0] & 0xfe) == 0xfc || (b[0] == 0xfe && (b[1] & 0xc0) == 0x80);
  }
  return false;
}

/// This machine's private IPv4 addresses, for the QR code and the
/// «عنوان الحاسوب» line. Empty when the PC is not on a LAN.
Future<List<String>> localLanAddresses() async {
  final out = <String>[];
  for (final nic in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
    for (final a in nic.addresses) {
      if (!a.isLoopback && isLanAddress(a)) out.add(a.address);
    }
  }
  return out;
}
