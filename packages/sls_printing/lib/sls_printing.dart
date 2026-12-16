/// Printing engine (pure Dart): EPL2 and ZPL encoders, raster tools, the
/// hybrid planner, bar code encoding and the TCP transport. Rendering
/// (`LabelRasterizer`) and OS transports live in the app / platform packages.
library;

export 'src/barcode/symbols.dart';
export 'src/encode/epl2_encoder.dart';
export 'src/encode/zpl_encoder.dart';
export 'src/epl2/epl2_builder.dart';
export 'src/epl2/epl2_types.dart';
export 'src/field_sanitizer.dart';
export 'src/model/print_request.dart';
export 'src/model/printer_profile.dart';
export 'src/planner/geometry.dart' show DotRect, frameBounds, hmmToDots, isDarkColor;
export 'src/planner/native_rules.dart' show fitEpl2Font, epl2BarcodeFor;
export 'src/planner/plan.dart';
export 'src/planner/print_planner.dart';
export 'src/raster/gray_image.dart';
export 'src/raster/memory.dart';
export 'src/raster/mono_bitmap.dart';
export 'src/transport/printer_transport.dart';
export 'src/transport/tcp_transport.dart';
export 'src/zpl/zpl_builder.dart';
export 'src/batch/batch_plan.dart';
export 'src/batch/batch_planner.dart';
