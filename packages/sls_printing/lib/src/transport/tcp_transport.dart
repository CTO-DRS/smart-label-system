import 'dart:io';
import 'dart:typed_data';

import 'printer_transport.dart';

/// Raw TCP ("port 9100") printing, for printers with an Ethernet interface or
/// a print server. Pure `dart:io`, works on Windows and Android.
class TcpTransport implements PrinterTransport {
  TcpTransport(this.host, {this.port = 9100, this.timeout = const Duration(seconds: 5)}) {
    if (host.trim().isEmpty) throw ArgumentError('host');
    RangeError.checkValueInInterval(port, 1, 65535, 'port');
  }

  final String host;
  final int port;
  final Duration timeout;
  Socket? _socket;

  @override
  String get describe => 'tcp://$host:$port';

  @override
  Future<void> open() async {
    try {
      _socket = await Socket.connect(host, port, timeout: timeout);
    } on SocketException catch (e) {
      throw TransportException('cannot connect to $describe: ${e.message}');
    }
  }

  @override
  Future<int> write(Uint8List bytes) async {
    final s = _socket;
    if (s == null) throw TransportException('not open');
    try {
      s.add(bytes);
      await s.flush().timeout(timeout * 6);
      return bytes.length;
    } on Object catch (e) {
      throw TransportException('write to $describe failed: $e');
    }
  }

  @override
  Future<void> close() async {
    final s = _socket;
    _socket = null;
    if (s == null) return;
    try {
      await s.close().timeout(timeout);
    } on Object {
      s.destroy();
    }
  }
}
