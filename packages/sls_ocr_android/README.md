# sls_ocr_android

Offline Arabic + English OCR for Smart Label System on Android.

- Kotlin plugin over [Tesseract4Android](https://github.com/adaptech-cz/Tesseract4Android)
  4.9.0 (Apache-2.0; Tesseract 5.5.1, Leptonica 1.85.0, libjpeg v9f, libpng 1.6.48),
  from JitPack (`cz.adaptech.tesseract4android:tesseract4android:4.9.0`).
- No language data in the APK. The app downloads `ara` + `eng` from
  [tessdata_fast](https://github.com/tesseract-ocr/tessdata_fast) (Apache-2.0) on request
  with `OcrPackManager` (package `sls_assistant`), pinned by commit, size and SHA-256.
- Not verified on a real phone yet; see `docs/adr/0015-arabic-ocr-thermal-preview-size.md`.
