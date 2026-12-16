import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:win32/win32.dart';

/// Serial line settings. The printer's own settings are printed on its
/// configuration label (EPL2 `U`, p.148); defaults here are 9600 8N1.
class SerialSettings {
  const SerialSettings({this.baud = 9600, this.hardwareFlowControl = false});
  final int baud;
  final bool hardwareFlowControl;
}

/// Writes to a COM port with CreateFile("\\.\COMn") + SetCommState + WriteFile.
/// NOT verified against real hardware; see docs/PHASE2_REPORT_AR.md.
class SerialTransport implements PrinterTransport {
  SerialTransport(this.port, {this.settings = const SerialSettings()}) {
    if (!RegExp(r'^COM[1-9][0-9]{0,2}$').hasMatch(port)) {
      throw ArgumentError.value(port, 'port', 'expected COM1..COM999');
    }
  }

  final String port;
  final SerialSettings settings;
  HANDLE? _h;

  @override
  String get describe => 'serial://$port@${settings.baud}';

  @override
  Future<void> open() async {
    using((arena) {
      final r = CreateFile(
        '\\\\.\\$port'.toPcwstr(allocator: arena),
        GENERIC_WRITE,
        FILE_SHARE_NONE,
        null,
        OPEN_EXISTING,
        FILE_ATTRIBUTE_NORMAL,
        null,
      );
      if (!r.value.isValid) throw TransportException('cannot open $port: ${r.error}');
      final h = r.value;
      final dcb = arena<DCB>();
      dcb.ref.DCBlength = sizeOf<DCB>();
      if (!GetCommState(h, dcb).value) {
        CloseHandle(h);
        throw TransportException('GetCommState($port) failed');
      }
      dcb.ref
        ..BaudRate = settings.baud
        ..ByteSize = 8
        ..Parity = NOPARITY
        ..StopBits = ONESTOPBIT
        ..fBinary = 1
        ..fOutxCtsFlow = settings.hardwareFlowControl ? 1 : 0
        ..fRtsControl = RTS_CONTROL_ENABLE
        ..fDtrControl = DTR_CONTROL_ENABLE;
      if (!SetCommState(h, dcb).value) {
        CloseHandle(h);
        throw TransportException('SetCommState($port, ${settings.baud}) failed');
      }
      final t = arena<COMMTIMEOUTS>();
      t.ref
        ..WriteTotalTimeoutConstant = 10000
        ..WriteTotalTimeoutMultiplier = 2;
      SetCommTimeouts(h, t);
      _h = h;
    });
  }

  @override
  Future<int> write(Uint8List bytes) async {
    final h = _h;
    if (h == null) throw TransportException('not open');
    return using((arena) {
      final buf = arena<Uint8>(bytes.length);
      buf.asTypedList(bytes.length).setAll(0, bytes);
      final n = arena<Uint32>();
      final r = WriteFile(h, buf, bytes.length, n, null);
      if (!r.value || n.value != bytes.length) {
        throw TransportException('WriteFile($port) wrote ${n.value}/${bytes.length}: ${r.error}');
      }
      return n.value;
    });
  }

  @override
  Future<void> close() async {
    final h = _h;
    _h = null;
    if (h != null) CloseHandle(h);
  }
}
