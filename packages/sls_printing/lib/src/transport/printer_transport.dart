import 'dart:typed_data';

/// Sends raw bytes to a printer. Implementations (Winspool FFI, Android USB,
/// TCP 9100, serial) arrive in Phase 2. No implementation exists yet.
abstract interface class PrinterTransport {
  Future<void> open();
  Future<int> write(Uint8List bytes);
  Future<void> close();
}
