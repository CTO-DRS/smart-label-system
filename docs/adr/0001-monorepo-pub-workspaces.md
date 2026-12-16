# ADR-0001: Monorepo عبر Dart pub workspaces (مع melos.yaml اختياري)

- **الحالة:** معتمد (المرحلة 1)
- **السياق:** تقرير المرحلة 0 طلب Monorepo بأداة Melos. منذ Dart 3.6 يدعم `pub` مساحات العمل (workspaces) أصلياً: حل واحد للاعتماديات وملف `pubspec.lock` واحد.
- **القرار:** `pubspec.yaml` في الجذر يعرّف `workspace:` لكل الحزم والتطبيق، وكل حزمة تحمل `resolution: workspace`. أُضيف `melos.yaml` للسكربتات فقط، لكن لا شيء يعتمد عليه: CI والسكربت `tool/test_all.sh` يعملان بـ `flutter`/`dart` فقط.
- **النتائج:** `flutter pub get` واحد في الجذر يكفي. `flutter analyze` في الجذر يحلل كل الحزم. الحزم الخالصة تُختبر بـ `dart test` داخل مجلدها.
