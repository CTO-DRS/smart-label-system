# ADR-0004: SQLite عبر drift + `sqlite3` v3 (hooks) بدلاً من `sqlite3_flutter_libs`

- **الحالة:** معتمد
- **السياق:** المهمة ذكرت `sqlite3_flutter_libs`. عند حل الاعتماديات مع drift 2.36 اختار pub الإصدار `0.6.0+eol`، والحزمة نفسها تقول إنها **لم تعد تفعل شيئاً** بعد `sqlite3` 3.x، وتطلب إزالتها.
- **القرار:** الاعتماد على `sqlite3: ^3.0.0` الذي يضمّن مكتبة SQLite مبنية مسبقاً عبر Dart build hooks لكل منصة (Windows/Android/Linux للاختبارات). لا حاجة لـ `sqlite3_flutter_libs`.
- **تحقق:** اختبارات drift تعمل محلياً (Linux arm64) والمكتبة نُزّلت تلقائياً إلى `build/native_assets/linux/libsqlite3.so`. بناء Windows/Android يُتحقق منه في CI.
- **الترحيل:** `schemaVersion = 1`، خطوات `onUpgrade` مرتبة `if (from < N)`، ولقطة المخطط محفوظة في `app/drift_schemas/drift_schema_v1.json` لاختبارات الترحيل المستقبلية.
- **سجل التدقيق:** `audit_log` إلحاقي فقط عبر Triggers تمنع UPDATE/DELETE (مختبر).
