# Smart Label System — تقرير المرحلة صفر

## 1. الملخص التنفيذي
- **القرار:** Flutter/Dart مناسب لكل مسارات الطباعة المطلوبة، بشرط كتابة طبقتي نقل أصليتين صغيرتين: FFI لواجهة Winspool على Windows، وإضافة Kotlin لـ USB Host على Android. لا توجد مكتبة جاهزة نعتمد عليها في الحالتين.
- **أهم اكتشاف:** طابعة Zebra TLP 2844 تتحدث **EPL2 فقط** (وضع الصفحة)، ولا تدعم ZPL. الطراز الذي يدعم ZPL هو **TLP 2844-Z**، وهو طابعة مختلفة. لذلك يكون EPL2 المسار الأصلي الأول، ويبقى ZPL محوّلاً جاهزاً للطابعات الأحدث.
- **أخطر قيد:** ذاكرة الصورة في الطابعة صغيرة (256KB SRAM في الإصدار القياسي). الملصق الكامل بعرض 104mm وطول 279mm يحتاج تقريباً 232KB إذا أرسلناه صورة واحدة، وهذا قريب من الحد. لذلك سنعتمد **الطباعة الهجينة**: الباركود والخطوط اللاتينية بأوامر EPL2 الأصلية، والعربي والصور والـ QR فقط كرسوم نقطية (GW).
- **العربية:** لا نفترض أي دعم عربي داخل الطابعة. كل نص عربي يُرسم بمحرك Flutter (الذي يشكّل الحروف ويصلها ويدعم RTL)، ثم يُحوَّل إلى صورة أحادية اللون ويُرسل للطابعة.

## 2. نتائج دراسة Zebra TLP 2844 (موثقة)
| الخاصية | القيمة | الحالة |
|---|---|---|
| لغة الأوامر | EPL2 (Page Mode) | موثق من Zebra |
| ZPL | غير مدعوم (موجود في 2844-Z فقط) | موثق |
| الدقة | 203 dpi = 8 نقاط/مم | موثق |
| أقصى عرض طباعة | 104mm = 832 نقطة | موثق |
| أقصى طول | 279mm (قياسي)، 558mm (ذاكرة إضافية) | موثق |
| السرعة القصوى | 4 بوصة/ث (جدول EPL2 يذكر 2.0 / 2.5 / 3.5) | يُتحقق على الجهاز |
| الذاكرة | 512KB Flash + 256KB SRAM | موثق |
| المنافذ | USB 1.1 + Serial + Parallel، أو USB + Ethernet + Serial | موثق، ويُحدَّد طرازك فعلياً |
| الحساسات | انعكاسي ونفاذي، وحساس رفع رأس الطباعة | موثق |
| تعريف Windows | تعريف ZDesigner ما زال يدرج TLP 2844 (إصدار 2026) | موثق |
| حالة المنتج | متوقف عن البيع منذ 2012، والدعم الرسمي انتهى 2015 | موثق |

**أوامر EPL2 المخطط استخدامها** (تُختبر كلها على طابعتك قبل اعتمادها): `N` مسح الذاكرة، `q` عرض الملصق، `Q` طول الملصق والفجوة، `S` السرعة، `D` الكثافة 0–15، `ZT/ZB` اتجاه الطباعة، `A` نص، `B` باركود، `GW` رسم نقطي، `LO/X` خطوط ومربعات، `P` عدد النسخ، `xa` المعايرة التلقائية، `U/UQ` تقرير الإعدادات.

**ما لا نفترضه:** دعم QR داخل البرنامج الثابت (نرسمه صورة إلى أن يثبت العكس)، قراءة الحالة عبر USB (نقرأها عبر Serial إن توفر)، أي ترميز عربي داخلي.

## 3. التحقق من مسارات الطباعة
| المسار | Windows | Android |
|---|---|---|
| ١. أوامر أصلية مباشرة (EPL2) | Winspool بنوع بيانات RAW عبر `win32` FFI، يمر عبر تعريف ZDesigner دون تحويل | USB Host: واجهة Printer Class (7) ونقطة Bulk OUT، بإضافة Kotlin خاصة |
| ٢. عبر تعريف النظام | GDI عبر التعريف، ونرسل صفحة بقياس الملصق | غير متاح: لا يوجد تعريف EPL2 في Android |
| ٣. صورة أحادية اللون | صورة 1-bit تُغلَّف بأمر GW وتُرسل RAW | المسار نفسه عبر USB |
| شبكة (إن وُجد Ethernet) | TCP 9100 | TCP 9100 |
| تسلسلي | منفذ COM | محوّل USB-Serial عبر حزمة `usb_serial` |

**شروط Android:** جهاز يدعم OTG، وكابل OTG، وموافقة المستخدم على صلاحية USB. منفذ USB 1.1 بطيء لكنه كافٍ لملصقات الأسعار.

## 4. المعمارية المقترحة
**Monorepo بأداة Melos:** محركات Dart خالصة (تُختبر بلا Flutter) + تطبيق Flutter مبني بـ Feature-Sliced.

```
محركات Dart خالصة            طبقة المنصة              التطبيق
sls_core  (النموذج، الوحدات)  ─┐
sls_layout (الدمج والبيانات)   ├─► sls_printing ─► transport_windows (FFI)
sls_import (CSV/Excel/JSON)    │    (EPL2/ZPL/Raster)   transport_android (Kotlin)
sls_assistant (فهم العربية)    │                     ─► app (Flutter)
sls_integration (عقود التكامل)─┘
```

**مبادئ:**
- الواجهة لا تعرف شيئاً عن EPL2. تتعامل مع `PrintRequest` فقط.
- نموذج التصميم مستقل عن الطابعة: كل الإحداثيات بوحدة 0.01mm كأعداد صحيحة (لا أخطاء تقريب)، وتُحوَّل إلى نقاط عند الطباعة حسب دقة كل طابعة.
- التصيير الرسومي (Flutter Canvas) معزول خلف واجهة `LabelRasterizer`، فيبقى محرك الطباعة نقياً وقابلاً للاختبار.
- الحالة: Riverpod. التنقل: go_router. قاعدة البيانات: drift فوق SQLite.

## 5. شجرة الملفات
```
smart-label-system/
├─ melos.yaml
├─ docs/  (ADR قرارات، EPL2 notes، تقارير المراحل، خطة الاختبار)
├─ packages/
│  ├─ sls_core/lib/src/
│  │  ├─ units/        (Length, Mm, Dots, Dpi)
│  │  ├─ document/     (LabelDocument, elements/*, binding)
│  │  ├─ validation/
│  │  └─ serialization/ (schema v1 + migrations)
│  ├─ sls_layout/      (smart_guides, alignment, merge_engine, formatters)
│  ├─ sls_printing/lib/src/
│  │  ├─ model/        (PrinterProfile, PrintRequest, PrintResult)
│  │  ├─ languages/epl2/ (encoder, commands, gw_graphic, sanitizer)
│  │  ├─ languages/zpl/  (للطابعات المستقبلية)
│  │  ├─ raster/       (threshold, dither, packer_1bpp)
│  │  ├─ planner/      (يقرر: أصلي أم هجين أم صورة كاملة)
│  │  └─ transport/    (واجهة PrinterTransport فقط)
│  ├─ sls_transport_windows/ (winspool_ffi, enum_printers, com_port)
│  ├─ sls_transport_android/ (Dart API + android/ Kotlin UsbPrinterPlugin)
│  ├─ sls_import/      (csv, xlsx, json, column_mapper)
│  ├─ sls_assistant/   (arabic_normalizer, intent_parser, design_generator, cloud_adapter)
│  └─ sls_integration/ (contracts, product_dto, fatoora_adapter stub)
└─ app/lib/
   ├─ app/             (bootstrap, router, di)
   ├─ designsystem/    (tokens, glass_surface, themes light/dark, components)
   ├─ shared/          (l10n ar/en, errors, logging, utils)
   └─ features/
      ├─ home/         (presentation, domain, data)
      ├─ editor/       (canvas, inspector, layers, toolbar_contextual, history)
      ├─ templates/
      ├─ printers/     (discovery, profile, calibration, test_print)
      ├─ print_jobs/   (preview, queue, reprint)
      ├─ data_sources/ (import wizard, mapping, records)
      ├─ assistant/
      ├─ backup/
      └─ settings/
```
كل ميزة تحتوي `presentation/ domain/ data/` خاصة بها، ولا يتجاوز الملف حداً معقولاً (هدف: أقل من 300 سطر).

## 6. تصميم قاعدة البيانات (SQLite عبر drift)
| الجدول | الحقول الأساسية |
|---|---|
| `designs` | id (UUID), name, kind (design/template), category_id, width_um, height_um, document_json, schema_version, thumbnail, checksum_sha256, created_at, updated_at, deleted_at |
| `design_revisions` | id, design_id, revision_no, document_json, reason (autosave/manual), created_at |
| `template_categories` | id, key, name_ar, name_en, sort |
| `assets` | id, sha256, mime, bytes/path, width_px, height_px |
| `printers` | id, display_name, model, language (epl2/zpl/raster), transport (winspool/usb/tcp/serial), transport_params_json, dpi, max_width_dots, is_default |
| `printer_profiles` | id, printer_id, name, media (gap/blackmark/continuous), width_um, height_um, gap_um, speed, density, direction, offset_x_dots, offset_y_dots, calibrated_at |
| `data_sources` | id, name, type (csv/xlsx/json/manual/local/fatoora), config_json, column_map_json, imported_at |
| `data_records` | id, source_id, row_no, payload_json, valid, errors_json |
| `products` | id, sku, name_ar, name_en, price_minor, currency, unit, barcode, source, external_ref |
| `print_jobs` | id, design_id, revision_no, printer_id, profile_snapshot_json, source_id, record_count, copies, path_used (native/hybrid/raster), payload_sha256, status, error, created_at, finished_at |
| `print_job_items` | id, job_id, record_id, status |
| `audit_log` | id, at, actor, action, entity, entity_id, details_json (غير قابل للتعديل) |
| `consents` | id, scope (cloud_ai), granted, at |
| `integration_links` | id, system, external_id, local_entity, local_id, synced_at |
| `settings` | key, value_json |

**ملف التصميم القابل للنقل `.slabel`:** ملف ZIP يحتوي `manifest.json` (إصدار المخطط وبصمات SHA-256)، و`document.json`، و`assets/`. يُرفض الملف إذا لم تتطابق البصمة، ويمكن تشفيره اختيارياً.

## 7. خطة محرك الطباعة
**التدفق:** `LabelDocument + Record` ← دمج البيانات ← تخطيط (Planner) ← مُرمِّز اللغة ← تعقيم الأوامر ← النقل ← التحقق والتسجيل.

- **Planner:** لكل عنصر يقرر: نص لاتيني بخط داخلي = أمر `A`، باركود مدعوم = أمر `B`، عربي/صورة/QR/خط مخصص = `GW`. ويحسب حجم الحمولة مقابل ذاكرة الطابعة، وينتقل للمسار الأقل حجماً عند الحاجة.
- **Raster:** عتبة ثابتة للنصوص والباركود (حواف حادة)، وتنقيط Floyd–Steinberg للصور فقط، ومحاذاة العرض على 8 نقاط.
- **الأمان:** لا يُرسل للطابعة إلا ما يولّده المُرمِّز. القيم المتغيرة تُعقَّم (علامات الاقتباس، فواصل الأسطر، أوامر مدسوسة)، ولا يوجد إرسال أوامر خام من المستخدم إلا في وضع مطور مقفل.
- **الإعدادات لكل طابعة:** سرعة، كثافة، اتجاه، إزاحة X/Y، نوع الوسط، مع لقطة منها داخل كل مهمة لإعادة الطباعة بالنتيجة نفسها.
- **المعايرة:** تلقائية بأمر `xa`، ويدوية بملصق اختبار عليه مسطرة مم ومربعات إزاحة يصحح المستخدم بناءً عليها.
- **الأخطاء:** انقطاع، رفع الرأس، نفاد الورق أو الشريط (عبر Serial متى أمكن)، ومهلة زمنية، مع رسائل عربية واضحة.
- **المعاينة:** هي الصورة النقطية نفسها التي ستُطبع (1-bit بدقة 203dpi)، وليست رسماً تقريبياً.

## 8. خطة Windows وAndroid
- **Windows:** اكتشاف الطابعات عبر `EnumPrinters`، والطباعة RAW وGDI، ومنافذ COM، وTCP. حزمة تثبيت عبر MSIX أو Inno Setup، وبناء عبر GitHub Actions.
- **Android:** اكتشاف أجهزة USB بمعرف Zebra، وطلب الصلاحية، والكتابة Bulk، وUSB-Serial، وTCP. الحد الأدنى Android 8. واجهة لمسية بعناصر تحكم أكبر.
- **مشترك:** واجهة متجاوبة (لوحة جانبية على الشاشات العريضة، وأوراق سفلية على الهاتف)، وRTL/LTR، والوضع الداكن والفاتح.

## 9. خطة التكامل المستقبلي مع Fatoora
- Fatoora مشروع Flutter، ويعتمد على SQLite محلية. **لن نفترض أي أسماء جداول أو نماذج** قبل مرحلة التكامل.
- نجهّز الآن عقداً محايداً فقط: `ProductDto` (sku, name_ar, name_en, price, currency, unit, barcodes[], external_id) و`InvoiceLabelDto`.
- **مسارات تبادل اختيارية:** (أ) ملف JSON/CSV موقّع بالبصمة يصدّره Fatoora ويستورده النظام، (ب) Deep link / Intent على Android، (ج) لاحقاً حزمة Dart مشتركة `sls_integration` يستوردها Fatoora.
- لا منطق أعمال مكرر: النظام يعرض ويطبع بيانات Fatoora ولا يحسب أسعاراً أو ضرائب.
- لا يُعدّل أي ملف في Fatoora إلا بعد خطة تكامل مكتوبة تعتمدها.

## 10. المخاطر التقنية والحلول
| الخطر | الأثر | الحل |
|---|---|---|
| الطابعة EPL2 وليست ZPL | فشل كامل إذا افترضنا ZPL | EPL2 أولاً، وZPL محوّل منفصل |
| ذاكرة 256KB | رفض الملصقات الطويلة كصور | الطباعة الهجينة وحساب الحمولة مسبقاً |
| لا دعم عربي داخلي | حروف مقطعة أو معكوسة | تصيير Flutter ثم GW |
| USB 1.1 لا يرجع حالة موثوقة | أخطاء صامتة | Serial للحالة، ومهلة زمنية، وتأكيد من المستخدم |
| Android بلا OTG | لا طباعة | فحص مبكر وتنبيه، وخيار الشبكة |
| طابعة متوقفة الدعم | تعريفات قديمة | RAW لا يحتاج تحويل التعريف، واختبار على Windows 10/11 |
| تفاوت المعايرة بين أنواع الورق | انزياح | ملفات وسائط لكل نوع، ومعايرة يدوية بالمسطرة |
| دقة الباركود بعد التحويل | قراءة فاشلة | باركود أصلي متى أمكن، ومحاذاة العرض على نقاط كاملة، واختبار بقارئ حقيقي |
| ذكاء سحابي وخصوصية | تسريب بيانات | محلل عربي محلي أولاً، والسحابة بموافقة لكل طلب |

## 11. خطة الاختبارات
- **وحدات (Dart خالص):** الوحدات والتحويل، والمخطط، والمُرمِّز بلقطات Golden للأوامر، والتنقيط، والاستيراد، والمحلل العربي.
- **واجهات:** Widget tests وGolden للمحرر بالعربية والإنجليزية.
- **تكامل:** حفظ واستعادة، ونسخ احتياطي، ودمج 1000 سجل.
- **طباعة فعلية (إلزامية):** مصفوفة اختبار على طابعتك: كل منفذ × كل مسار × (عربي، باركود 1D، QR، صورة، أحجام 3) مع قراءة الباركود بماسح حقيقي وتوثيق بالصور. المحاكاة لا تُعدّ نجاحاً.

## 12. خارطة الطريق
| المرحلة | المخرجات | بوابة الانتقال |
|---|---|---|
| 1. النواة | Monorepo، قاعدة البيانات، نموذج التصميم، المحرر الأساسي، القوالب، الحفظ والاستعادة | اختبارات خضراء + تصميم يُحفظ ويُستعاد بلا فقد |
| 2. الطباعة | المُرمِّز EPL2، Raster، Planner، Windows RAW، Android USB، المعايرة، الاختبار | ملصق عربي + باركود مقروء مطبوع فعلياً على TLP 2844 من المنصتين |
| 3. الذكاء | المساعد العربي، البيانات المتغيرة، الاستيراد، الدفعات | 100 ملصق من Excel بطلب عربي، ومعاينة قبل التنفيذ |
| 4. التكامل | فحص Fatoora الفعلي، خطة تكامل، تبادل منتجات تجريبي | اعتمادك للخطة قبل أي تعديل في Fatoora |
| 5. الجودة والإطلاق | الأداء، الأخطاء، حزم التثبيت، الاختبار الشامل | مصفوفة الطباعة كاملة ناجحة |

## 13. ما يلزم للاعتماد
1. المنفذ الذي تتصل به طابعتك (USB، تسلسلي، شبكة)، والطراز المكتوب على الملصق الخلفي (TLP 2844 أم 2844-Z).
2. مقاسات الملصقات الأكثر استخداماً.
3. جهاز Android المستهدف ودعمه لـ OTG.
4. الموافقة على إنشاء مستودع GitHub مستقل باسم `smart-label-system`.
