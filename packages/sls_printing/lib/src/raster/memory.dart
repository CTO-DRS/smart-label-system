/// Size estimates used by the planner before anything is sent.
///
/// The EPL2 image buffer is sized by the label (`q` width × `Q` length, both
/// in dots, EPL Programming Guide pp.137–139); `GW` data is written straight
/// into it (p.110). So the buffer needed is `ceil(width/8) × height` bytes
/// whatever the label contains, and `GW` adds `bytesPerRow × rows` bytes of
/// payload on the wire.
abstract final class MemoryEstimate {
  /// Default image memory assumed for a Zebra TLP 2844 (standard model:
  /// 256 KB SRAM). Configurable per printer.
  static const int tlp2844SramBytes = 256 * 1024;

  /// Bytes of a 1-bit image [widthDots] × [heightDots] with rows padded to
  /// whole bytes. Both the image buffer and a `GW` payload have this size.
  static int packedBytes(int widthDots, int heightDots) => ((widthDots + 7) >> 3) * heightDots;
}
