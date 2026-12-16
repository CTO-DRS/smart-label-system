import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:sls_printing/sls_printing.dart';

/// Shows a [MonoBitmap] dot for dot (no smoothing), black on white.
class BitmapView extends StatefulWidget {
  const BitmapView({super.key, required this.bitmap});
  final MonoBitmap bitmap;

  @override
  State<BitmapView> createState() => _BitmapViewState();
}

class _BitmapViewState extends State<BitmapView> {
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  @override
  void didUpdateWidget(BitmapView old) {
    super.didUpdateWidget(old);
    if (!identical(old.bitmap, widget.bitmap)) _decode();
  }

  void _decode() {
    final b = widget.bitmap;
    final rgba = Uint8List(b.width * b.height * 4);
    for (var y = 0; y < b.height; y++) {
      for (var x = 0; x < b.width; x++) {
        final i = (y * b.width + x) * 4;
        final v = b.getPixel(x, y) ? 0 : 255;
        rgba[i] = v;
        rgba[i + 1] = v;
        rgba[i + 2] = v;
        rgba[i + 3] = 255;
      }
    }
    ui.decodeImageFromPixels(rgba, b.width, b.height, ui.PixelFormat.rgba8888, (img) {
      if (!mounted) return img.dispose();
      setState(() {
        _image?.dispose();
        _image = img;
      });
    });
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final img = _image;
    return AspectRatio(
      aspectRatio: widget.bitmap.width / widget.bitmap.height,
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border.all(color: Colors.black26)),
        child: img == null
            ? const ColoredBox(color: Colors.white)
            : RawImage(image: img, fit: BoxFit.fill, filterQuality: FilterQuality.none),
      ),
    );
  }
}
