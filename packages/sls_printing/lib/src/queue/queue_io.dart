import 'dart:typed_data';

import '../transport/printer_transport.dart';
import 'queue_job.dart';

/// The bytes for units `[from, from + count)` of a job.
class QueueChunk {
  const QueueChunk({
    required this.bytes,
    required this.labels,
    this.skippedUnits = 0,
    this.payload,
  });

  /// Encoded printer commands; empty when every unit was skipped.
  final Uint8List bytes;

  /// Physical labels these bytes print (copies included).
  final int labels;

  /// Units in the range that make no label (invalid row, zero copies).
  final int skippedUnits;

  /// Anything else a sender needs (e.g. pages for an OS driver).
  final Object? payload;
}

/// Builds chunks of one job on demand. The queue asks for one chunk at a
/// time and drops it after sending, so a 10 000-row job never holds more
/// than one chunk of labels.
abstract interface class QueueChunkSource {
  Future<QueueChunk> chunk(int from, int count);
}

/// How much of a chunk reached the printer when sending failed.
enum SentAmount { none, all, unknown }

class QueueSendException implements Exception {
  QueueSendException(this.message, this.sent);
  final String message;
  final SentAmount sent;
  @override
  String toString() => 'QueueSendException(${sent.name}): $message';
}

/// Sends one chunk; throws [QueueSendException] saying what went out.
abstract interface class QueueSender {
  Future<void> send(QueueJob job, QueueChunk chunk);
}

/// Raw bytes through a [PrinterTransport]. The transport's own result says
/// what went out: a failed `open` sent nothing; a failed `write` with
/// [TransportException.bytesSent] 0 sent nothing; equal to the chunk sent it
/// all; anything else (or unknown) is "unknown".
class TransportQueueSender implements QueueSender {
  TransportQueueSender(this.transportFor);
  final PrinterTransport Function(QueueJob job) transportFor;

  @override
  Future<void> send(QueueJob job, QueueChunk chunk) async {
    if (chunk.bytes.isEmpty) return;
    final t = transportFor(job);
    try {
      await t.open();
    } on TransportException catch (e) {
      throw QueueSendException(e.message, SentAmount.none);
    }
    try {
      final n = await t.write(chunk.bytes);
      if (n < chunk.bytes.length) {
        throw QueueSendException(
          'short write: $n of ${chunk.bytes.length} bytes',
          n == 0 ? SentAmount.none : SentAmount.unknown,
        );
      }
    } on TransportException catch (e) {
      final sent = switch (e.bytesSent) {
        0 => SentAmount.none,
        final b? when b >= chunk.bytes.length => SentAmount.all,
        _ => SentAmount.unknown,
      };
      if (sent != SentAmount.all) throw QueueSendException(e.message, sent);
    } finally {
      try {
        await t.close();
      } on Object {
        // The bytes are out; a failed close does not change that.
      }
    }
  }
}
