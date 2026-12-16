# ADR 0007 — Phase 2 printing pipeline

**Status:** accepted (software only; not verified on hardware).

## Decision
- `sls_printing` stays pure Dart: EPL2 builder, ZPL builder, raster tools,
  bar code/QR encoding (`barcode`, `qr` packages), planner, encoders, TCP.
- One `PrintPlanner` per job decides, per element, native command vs bitmap.
  Native: printable-ASCII text in a resident font with an acceptable size,
  supported linear bar codes whose module fits the EPL2 narrow range, boxes,
  filled rectangles and straight lines. Bitmap: Arabic/non-ASCII, bold/italic,
  custom fonts, RTL, rotation, QR, images, ellipses, rounded or coloured shapes.
- Because EPL2 draws graphics last (guide p.34), any native element whose real
  dots overlap a bitmap block is rasterized too. If the hybrid bitmaps are not
  smaller than the whole label, the whole label is one bitmap.
- The label image buffer is checked against the printer's configured image
  memory (256 KB default) before anything is sent.
- Rendering lives in the app (`FlutterLabelRasterizer`) so Arabic is shaped by
  Flutter. Bar codes/QR are drawn with whole-dot modules and no anti-aliasing.
- Transports: `TcpTransport` (pure Dart), `sls_transport_windows` (winspool RAW
  and COM via `win32` FFI), `sls_transport_android` (Kotlin USB host plugin).
- Every print saves a manual revision and logs `print_jobs` with the profile
  snapshot and payload SHA-256, so a reprint is byte-identical.

## Consequences
- Native text uses the printer's fonts, so it looks different from the editor
  preview. The print preview says so and lets the user choose "full image".
- Schema v2 adds `printers.image_memory_bytes`.
