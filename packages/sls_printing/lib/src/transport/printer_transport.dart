import 'dart:typed_data';

/// Sends raw bytes to a printer. Implementations: [TcpTransport] (here),
/// Windows spooler RAW / COM port (`sls_transport_windows`), Android USB host
/// (`sls_transport_android`).
abstract interface class PrinterTransport {
  /// Human-readable target, e.g. `tcp://192.168.1.50:9100`.
  String get describe;
  Future<void> open();
  Future<int> write(Uint8List bytes);
  Future<void> close();
}

/// Failure while opening or writing to a printer connection.
class TransportException implements Exception {
  TransportException(this.message, {this.bytesSent});
  final String message;

  /// Bytes of the failed write that reached the printer, when the transport
  /// knows (`0` = nothing went out, safe to resend); `null` = unknown.
  final int? bytesSent;
  @override
  String toString() => 'TransportException: $message';
}

/// Opens [t], writes [bytes] and always closes it. Returns bytes written.
Future<int> sendAll(PrinterTransport t, Uint8List bytes) async {
  await t.open();
  try {
    return await t.write(bytes);
  } finally {
    await t.close();
  }
}
