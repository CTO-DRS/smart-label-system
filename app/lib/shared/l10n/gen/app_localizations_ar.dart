// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'نظام الملصقات الذكي';

  @override
  String get home => 'الرئيسية';

  @override
  String get templates => 'القوالب';

  @override
  String get settings => 'الإعدادات';

  @override
  String get greeting => 'مرحباً، ماذا نطبع اليوم؟';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get newBlankLabel => 'ملصق فارغ';

  @override
  String get fromTemplate => 'من قالب';

  @override
  String get importSlabel => 'استيراد ملف .slabel';

  @override
  String get backupNow => 'نسخة احتياطية';

  @override
  String get recentDesigns => 'التصاميم الأخيرة';

  @override
  String get noDesignsYet => 'لا توجد تصاميم بعد. ابدأ بملصق فارغ أو من قالب.';

  @override
  String get featuredTemplates => 'قوالب مقترحة';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get open => 'فتح';

  @override
  String get delete => 'حذف';

  @override
  String get rename => 'إعادة تسمية';

  @override
  String get cancel => 'إلغاء';

  @override
  String get ok => 'موافق';

  @override
  String get save => 'حفظ';

  @override
  String get create => 'إنشاء';

  @override
  String get undo => 'تراجع';

  @override
  String get redo => 'إعادة';

  @override
  String get deletedDesign => 'تم حذف التصميم';

  @override
  String get newLabelTitle => 'ملصق جديد';

  @override
  String get labelName => 'اسم الملصق';

  @override
  String get widthMm => 'العرض (مم)';

  @override
  String get heightMm => 'الارتفاع (مم)';

  @override
  String get invalidSize => 'المقاس غير صالح (1–104 مم للعرض)';

  @override
  String get untitled => 'ملصق بدون اسم';

  @override
  String get allCategories => 'الكل';

  @override
  String get useTemplate => 'استخدام القالب';

  @override
  String get editor => 'المحرر';

  @override
  String get addText => 'نص';

  @override
  String get addBarcode => 'باركود';

  @override
  String get addQr => 'QR';

  @override
  String get addRect => 'مستطيل';

  @override
  String get addEllipse => 'دائرة';

  @override
  String get addLine => 'خط';

  @override
  String get newText => 'نص جديد';

  @override
  String get layers => 'الطبقات';

  @override
  String get inspector => 'الخصائص';

  @override
  String get grid => 'الشبكة';

  @override
  String get snap => 'المحاذاة الذكية';

  @override
  String get zoomIn => 'تكبير';

  @override
  String get zoomOut => 'تصغير';

  @override
  String get zoomFit => 'ملاءمة';

  @override
  String get alignLeft => 'محاذاة لليسار';

  @override
  String get alignCenterH => 'توسيط أفقي';

  @override
  String get alignRight => 'محاذاة لليمين';

  @override
  String get alignTop => 'محاذاة للأعلى';

  @override
  String get alignCenterV => 'توسيط عمودي';

  @override
  String get alignBottom => 'محاذاة للأسفل';

  @override
  String get distributeH => 'توزيع أفقي';

  @override
  String get distributeV => 'توزيع عمودي';

  @override
  String get bringToFront => 'إلى الأمام';

  @override
  String get sendToBack => 'إلى الخلف';

  @override
  String get bringForward => 'تقديم خطوة';

  @override
  String get sendBackward => 'تأخير خطوة';

  @override
  String get group => 'تجميع';

  @override
  String get ungroup => 'فك التجميع';

  @override
  String get lock => 'قفل';

  @override
  String get unlock => 'فتح القفل';

  @override
  String get duplicate => 'تكرار';

  @override
  String get copy => 'نسخ';

  @override
  String get paste => 'لصق';

  @override
  String get noSelection => 'اختر عنصراً لعرض خصائصه';

  @override
  String multiSelection(int count) {
    return '$count عناصر محددة';
  }

  @override
  String get labelSettings => 'إعدادات الملصق';

  @override
  String get positionSize => 'الموضع والحجم (مم)';

  @override
  String get rotation => 'الدوران (°)';

  @override
  String get text => 'النص';

  @override
  String get fontSize => 'حجم الخط (pt)';

  @override
  String get bold => 'عريض';

  @override
  String get italic => 'مائل';

  @override
  String get textAlign => 'المحاذاة';

  @override
  String get barcodeType => 'نوع الباركود';

  @override
  String get barcodeData => 'بيانات الباركود';

  @override
  String get showText => 'إظهار النص';

  @override
  String get qrData => 'محتوى QR';

  @override
  String get strokeWidth => 'سمك الخط (مم)';

  @override
  String get fill => 'تعبئة';

  @override
  String get cornerRadius => 'نصف قطر الزاوية (مم)';

  @override
  String get dataBinding => 'ربط البيانات';

  @override
  String get fieldName => 'اسم الحقل';

  @override
  String get format => 'التنسيق';

  @override
  String get invalidValue => 'قيمة غير صالحة';

  @override
  String get invalidBarcode => 'بيانات غير صالحة لهذا النوع';

  @override
  String get invalidFormat => 'صيغة تنسيق غير معروفة';

  @override
  String get saving => 'جارٍ الحفظ…';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get unsaved => 'تغييرات غير محفوظة';

  @override
  String get saveError => 'تعذر الحفظ';

  @override
  String get exportSlabel => 'تصدير .slabel';

  @override
  String exportedTo(String path) {
    return 'تم الحفظ في: $path';
  }

  @override
  String get barcodePreviewNote => 'معاينة تقريبية — الرسم الفعلي للباركود في المرحلة 2';

  @override
  String get designNotFound => 'التصميم غير موجود أو تالف';

  @override
  String get appearance => 'المظهر';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get language => 'اللغة';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get backupRestore => 'النسخ الاحتياطي والاستعادة';

  @override
  String get exportBackup => 'تصدير نسخة احتياطية';

  @override
  String get restoreBackup => 'استعادة نسخة احتياطية';

  @override
  String get noBackups => 'لا توجد نسخ احتياطية في مجلد التطبيق';

  @override
  String restoreConfirm(int designs) {
    return 'ستُستبدل كل البيانات الحالية بمحتوى النسخة ($designs تصميم). هل تريد المتابعة؟';
  }

  @override
  String get restoreDone => 'تمت الاستعادة بنجاح';

  @override
  String operationFailed(String error) {
    return 'فشلت العملية: $error';
  }

  @override
  String backupFolder(String path) {
    return 'مجلد الملفات: $path';
  }

  @override
  String get about => 'حول';

  @override
  String get aboutBody =>
      'الإصدار 0.5.0 (تجريبي): تصميم الملصقات وطباعتها دون إنترنت على أي طابعة. لم تُجرَّب الطباعة على طابعات حقيقية بعد.';

  @override
  String get chooseFile => 'اختر ملفاً';

  @override
  String noSlabelFiles(String path) {
    return 'لا توجد ملفات .slabel في مجلد الاستيراد: $path';
  }

  @override
  String get importedDesign => 'تم استيراد التصميم';

  @override
  String elementsCount(int count) {
    return '$count عنصر';
  }

  @override
  String get lockedElement => 'العنصر مقفل';

  @override
  String get visible => 'ظاهر';

  @override
  String get deleteElement => 'حذف العنصر';

  @override
  String get printers => 'الطابعات';

  @override
  String get printJobs => 'سجل الطباعة';

  @override
  String get addPrinter => 'إضافة طابعة';

  @override
  String get editPrinter => 'إعدادات الطابعة';

  @override
  String get noPrinters => 'لا توجد طابعات بعد. أضف طابعة Zebra TLP 2844 لبدء الطباعة.';

  @override
  String get printerName => 'الاسم';

  @override
  String get printerModel => 'الطراز';

  @override
  String get printerLanguage => 'لغة الأوامر';

  @override
  String get languageRaster => 'EPL2 صورة كاملة';

  @override
  String get connection => 'طريقة الاتصال';

  @override
  String get transportWinspool => 'طابعة ويندوز (RAW)';

  @override
  String get transportUsb => 'USB (أندرويد)';

  @override
  String get transportTcp => 'شبكة (TCP 9100)';

  @override
  String get transportSerial => 'منفذ تسلسلي (COM)';

  @override
  String get windowsPrinter => 'اسم الطابعة في ويندوز';

  @override
  String get findPrinters => 'البحث عن الطابعات';

  @override
  String get noneFound => 'لم يُعثر على شيء';

  @override
  String get host => 'عنوان IP أو اسم المضيف';

  @override
  String get port => 'المنفذ';

  @override
  String get comPort => 'المنفذ التسلسلي';

  @override
  String get baudRate => 'سرعة المنفذ (Baud)';

  @override
  String get usbDevice => 'جهاز USB';

  @override
  String get dpi => 'الدقة (dpi)';

  @override
  String get maxWidthDots => 'عرض رأس الطباعة (نقطة)';

  @override
  String get memoryKb => 'ذاكرة الصورة (KB)';

  @override
  String get mediaProfile => 'خامة الملصق';

  @override
  String get labelWidthMm => 'عرض الملصق (مم)';

  @override
  String get labelHeightMm => 'طول الملصق (مم)';

  @override
  String get gapMm => 'الفجوة / العلامة (مم)';

  @override
  String get mediaType => 'نوع الخامة';

  @override
  String get mediaGap => 'فجوة';

  @override
  String get mediaBlackMark => 'علامة سوداء';

  @override
  String get mediaContinuous => 'مستمر';

  @override
  String get speed => 'السرعة';

  @override
  String get density => 'درجة الغمق (0–15)';

  @override
  String get direction => 'الاتجاه';

  @override
  String get directionTop => 'من الأعلى (ZT)';

  @override
  String get directionBottom => 'من الأسفل (ZB)';

  @override
  String get offsetX => 'إزاحة أفقية (نقطة)';

  @override
  String get offsetY => 'إزاحة رأسية (نقطة)';

  @override
  String get setDefault => 'الطابعة الافتراضية';

  @override
  String get testPrint => 'طباعة اختبار';

  @override
  String get calibrate => 'معايرة (AutoSense)';

  @override
  String get configLabel => 'طباعة الإعدادات';

  @override
  String get print => 'طباعة';

  @override
  String get printPreview => 'معاينة الطباعة';

  @override
  String get copies => 'عدد النسخ';

  @override
  String get printMode => 'الوضع';

  @override
  String get modeAuto => 'هجين (موصى به)';

  @override
  String get modeFullRaster => 'صورة كاملة';

  @override
  String get previewNote =>
      'النقاط السوداء هي ما يُرسل كصورة تماماً. العناصر المعلَّمة «أصلي» ترسمها الطابعة بخطوطها ومولّد الباركود الخاص بها وقد تختلف قليلاً.';

  @override
  String get hardwareWarning => 'لم تُختبر الطباعة على طابعة حقيقية بعد. افحص أول الملصقات بعناية.';

  @override
  String get noPrinterSelected => 'أضف طابعة أولاً';

  @override
  String get reprint => 'إعادة الطباعة';

  @override
  String get noJobs => 'لا توجد مهام طباعة بعد.';

  @override
  String get statusDone => 'أُرسلت';

  @override
  String get statusFailed => 'فشلت';

  @override
  String get statusSending => 'قيد الإرسال';

  @override
  String get deletePrinter => 'حذف الطابعة';

  @override
  String get required => 'مطلوب';

  @override
  String get invalidNumber => 'رقم غير صالح';

  @override
  String get native => 'أصلي';

  @override
  String get bitmap => 'صورة';

  @override
  String sentBytes(String bytes) {
    return 'أُرسل $bytes بايت. تحقّق من الملصق على الطابعة.';
  }

  @override
  String printFailed(String error) {
    return 'فشلت الطباعة: $error';
  }

  @override
  String planError(String message) {
    return 'تعذّرت الطباعة: $message';
  }

  @override
  String pathLabel(String path) {
    return 'المسار: $path';
  }

  @override
  String payloadInfo(String gw, String buf, String mem) {
    return 'بيانات الصور $gw بايت · ذاكرة الملصق $buf من $mem بايت';
  }

  @override
  String get data => 'البيانات';

  @override
  String get createWhat => 'ماذا نصنع الآن؟';

  @override
  String get assistant => 'المساعد';

  @override
  String get askAssistant => 'اطلب بالعربية';

  @override
  String get heroTitle => 'ماذا نطبع اليوم؟';

  @override
  String get heroSubtitle => 'صمّم، اربط بياناتك، واطبع على طابعتك الحرارية في دقائق.';

  @override
  String get searchHint => 'ابحث في التصاميم والقوالب…';

  @override
  String get lastDesign => 'آخر تصميم';

  @override
  String get noLastDesign => 'ملصقك الأول بانتظارك';

  @override
  String get printLast => 'اطبع الأخير';

  @override
  String get importData => 'استيراد بيانات';

  @override
  String get importDataSub => 'Excel · CSV · JSON';

  @override
  String get newLabelSub => 'مقاس مخصص بالمليمتر';

  @override
  String templatesCount(int count) {
    return '$count قالباً جاهزاً';
  }

  @override
  String printersCount(int count) {
    return '$count طابعة مُعدّة';
  }

  @override
  String get printersNone => 'لا توجد طابعة بعد';

  @override
  String get printerUnverified => 'لم يُختبر الاتصال';

  @override
  String noResults(String query) {
    return 'لا نتائج لـ «$query»';
  }

  @override
  String get dataSources => 'مصادر البيانات';

  @override
  String get importFile => 'استيراد ملف';

  @override
  String get pasteData => 'لصق بيانات';

  @override
  String get pasteHint => 'الصق جدولاً منسوخاً من Excel أو نص CSV';

  @override
  String get noDataSources => 'لا توجد بيانات بعد. استورد ملف Excel أو CSV أو الصق جدولاً.';

  @override
  String importFolderHint(String path) {
    return 'ضع ملفات ‎.xlsx‎ أو ‎.csv‎ أو ‎.json‎ في المجلد: $path';
  }

  @override
  String get noImportFiles => 'لا توجد ملفات في مجلد الاستيراد';

  @override
  String rowsCount(int count) {
    return '$count سجل';
  }

  @override
  String columnsCount(int count) {
    return '$count عمود';
  }

  @override
  String invalidRows(int count) {
    return '$count سجل به مشكلة';
  }

  @override
  String get sourceName => 'اسم المصدر';

  @override
  String get deleteSource => 'حذف المصدر';

  @override
  String importedRows(int count) {
    return 'تم استيراد $count سجل';
  }

  @override
  String get batchPrint => 'طباعة دفعة';

  @override
  String get dataSource => 'مصدر البيانات';

  @override
  String get chooseDataSource => 'اختر مصدر بيانات';

  @override
  String get fieldMapping => 'ربط الحقول بالأعمدة';

  @override
  String get unmapped => 'غير مربوط';

  @override
  String get copiesPerRecord => 'النسخ لكل سجل';

  @override
  String get copiesFromColumn => 'عدد النسخ من عمود';

  @override
  String get none => 'لا شيء';

  @override
  String get rangeFrom => 'من سجل';

  @override
  String get rangeTo => 'إلى سجل';

  @override
  String recordOf(int n, int total) {
    return 'سجل $n من $total';
  }

  @override
  String batchSummary(int records, int labels) {
    return '$records سجل ← $labels ملصق';
  }

  @override
  String get statusOk => 'صالحة';

  @override
  String get statusInvalid => 'بها مشاكل';

  @override
  String get statusSkipped => 'متخطاة';

  @override
  String get statusBlocked => 'مرفوضة';

  @override
  String printLabels(int count) {
    return 'اطبع $count ملصق';
  }

  @override
  String jobsProgress(int n, int total) {
    return 'المهمة $n من $total';
  }

  @override
  String batchDone(int count) {
    return 'اكتملت الطباعة: $count ملصق';
  }

  @override
  String get nextRecord => 'السجل التالي';

  @override
  String get prevRecord => 'السجل السابق';

  @override
  String get sampleData => 'بيانات تجريبية';

  @override
  String get assistantTitle => 'المساعد الذكي';

  @override
  String get assistantHint =>
      'مثال: اطبع 100 ملصق من ملف الإكسل بمقاس 50×25 فيه الاسم والسعر والباركود';

  @override
  String get assistantOffline => 'يعمل دون إنترنت — لا يغادر طلبك جهازك';

  @override
  String get understood => 'فهمت طلبك هكذا';

  @override
  String get notUnderstood => 'لم أفهم الطلب بعد';

  @override
  String get runPlan => 'نفّذ الخطة';

  @override
  String get previewBeforePrint => 'لن تُطبع أي ملصقات قبل معاينتك وتأكيدك';

  @override
  String get reviewDesign => 'فحص التصميم';

  @override
  String get suggestions => 'ملاحظات المساعد';

  @override
  String get noSuggestions => 'لا ملاحظات — التصميم جاهز للطباعة';

  @override
  String get applyFix => 'إصلاح';

  @override
  String get applyAllFixes => 'إصلاح الكل';

  @override
  String get insertField => 'إدراج حقل';

  @override
  String get systemFields => 'حقول النظام';

  @override
  String get formatPresets => 'تنسيقات جاهزة';

  @override
  String get previewValue => 'المعاينة';

  @override
  String get rulers => 'المساطر';

  @override
  String get tools => 'الأدوات';

  @override
  String get properties => 'الخصائص';

  @override
  String get emptyTemplatesSearch => 'لا قوالب مطابقة';

  @override
  String get createBlankSub => 'ابدأ من الصفر';

  @override
  String get mm => 'مم';

  @override
  String labelsCount(int count) {
    return '$count ملصق';
  }

  @override
  String confidence(int pct) {
    return 'الفهم $pct٪';
  }

  @override
  String get assistantSend => 'إرسال';

  @override
  String get assistantCreate => 'أنشئ التصميم وافتحه';

  @override
  String get assistantExample1 =>
      'اطبع 100 ملصق من ملف الإكسل بمقاس 50×25 فيه الاسم والسعر والباركود';

  @override
  String get assistantExample2 => 'صمم ملصق 40 في 30 مم مع QR وتاريخ انتهاء هجري';

  @override
  String get assistantExample3 => 'ملصق رف 58×40 فيه الاسم والسعر ورقم تسلسلي';

  @override
  String get unbind => 'فك الربط';

  @override
  String get review => 'المراجعة';

  @override
  String reviewCount(int count) {
    return '$count ملاحظة';
  }

  @override
  String get slabelFiles => 'ملفات التصميم (.slabel)';

  @override
  String get backupFiles => 'النسخ الاحتياطية (.slbackup)';

  @override
  String get dataFiles => 'ملفات البيانات (Excel / CSV / JSON)';

  @override
  String get imageFiles => 'الصور (PNG / JPG)';

  @override
  String get addImage => 'إدراج صورة';

  @override
  String get insert => 'إدراج';

  @override
  String get imageOriginal => 'الأصل';

  @override
  String get imagePrinted => 'كما ستُطبع (203 نقطة/بوصة)';

  @override
  String get imageUnsupported => 'صيغة غير مدعومة: اختر صورة PNG أو JPG';

  @override
  String get imageTooLarge => 'الصورة أكبر من 20 ميغابايت';

  @override
  String get editText => 'تحرير النص';

  @override
  String get dragToReorder => 'اسحب لإعادة الترتيب';

  @override
  String get transportSystem => 'نظام الطباعة في الجهاز';

  @override
  String get langTspl => 'TSPL / TSPL2 (TSC)';

  @override
  String get langEscpos => 'ESC/POS (نقطية)';

  @override
  String get langCpcl => 'CPCL (نقطية)';

  @override
  String get langSystemDriver => 'تعريف النظام (لأي طابعة)';

  @override
  String get systemDriverNote =>
      'يرسل صورة الملصق عبر تعريف الطابعة المثبّت في النظام. أبطأ قليلاً لكنه يعمل مع أي طابعة لها تعريف.';

  @override
  String get scanTitle => 'البحث عن الطابعات';

  @override
  String get scanHint =>
      'نفحص طابعات ويندوز المثبتة وأجهزة USB ونقترح لغة الأوامر لكل طابعة. يمكنك تغيير الاقتراح دائماً.';

  @override
  String get rescan => 'إعادة الفحص';

  @override
  String get scanNoneFound =>
      'لم نجد طابعات. أضف طابعة شبكة بعنوان IP، أو أعد الفحص بعد توصيل الطابعة.';

  @override
  String get sourceWindows => 'طابعة ويندوز';

  @override
  String get sourceUsb => 'USB';

  @override
  String get sourceNetwork => 'شبكة';

  @override
  String suggestedLanguage(String lang) {
    return 'مقترح: $lang';
  }

  @override
  String get confidenceHigh => 'ثقة عالية';

  @override
  String get confidenceMedium => 'ثقة متوسطة';

  @override
  String get confidenceLow => 'ثقة منخفضة';

  @override
  String get manualIpTitle => 'طابعة شبكة (IP)';

  @override
  String get manualIpHint => 'مثال: 192.168.1.50';

  @override
  String get continueAction => 'متابعة';

  @override
  String get configureTitle => 'اضبط الطابعة';

  @override
  String get modelPreset => 'طراز جاهز';

  @override
  String get stockPreset => 'مقاس الملصق';

  @override
  String get customValue => 'مخصص';

  @override
  String get saveStock => 'حفظ المقاس في مكتبتي';

  @override
  String get deleteStock => 'حذف المقاس';

  @override
  String get stockSaved => 'حُفظ المقاس';

  @override
  String get testAndConfirm => 'اختبار وتأكيد';

  @override
  String get saveWithoutTest => 'حفظ بدون اختبار';

  @override
  String get didItPrint => 'هل طُبع ملصق الاختبار بشكل صحيح؟';

  @override
  String get didItPrintHint =>
      'تحقّق: الإطار كامل داخل الملصق، مسطرة المليمتر صحيحة، النص العربي واضح، والباركود والـQR مقروءان.';

  @override
  String get printedYes => 'نعم، اعتمد الإعداد';

  @override
  String get printedNo => 'لا';

  @override
  String get notPrintedTips =>
      'جرّب لغة أخرى، أو «تعريف النظام» الذي يعمل مع أي طابعة لها تعريف، أو غيّر الدقة أو المقاس ثم اختبر مجدداً.';

  @override
  String get printerVerified => 'مُعتمدة';

  @override
  String get testLabelSent => 'أُرسل ملصق الاختبار';

  @override
  String get manualSetup => 'إعداد يدوي متقدم';

  @override
  String get smartCreate => 'إنشاء ذكي';

  @override
  String get smartCreateHint => 'أجب عن أسئلة قصيرة ونصمّم لك';

  @override
  String get wizardNext => 'التالي';

  @override
  String get wizardBack => 'رجوع';

  @override
  String get wizardSkip => 'تخطَّ';

  @override
  String get wizardFinish => 'اعرض التصميمات';

  @override
  String wizardStep(int n, int total) {
    return 'سؤال $n من $total';
  }

  @override
  String get wizardPreview => 'معاينة مباشرة';

  @override
  String get wizardPickVariant => 'اختر التصميم المناسب';

  @override
  String wizardScore(int score) {
    return 'الملاءمة $score٪';
  }

  @override
  String get wizardBest => 'الأفضل';

  @override
  String get openInEditor => 'افتح في المحرر';

  @override
  String get printNow => 'اطبع الآن';

  @override
  String get saveAsTemplate => 'احفظ كقالب';

  @override
  String get templateSaved => 'حُفظ في «قوالبي»';

  @override
  String get myTemplates => 'قوالبي';

  @override
  String get myTemplatesEmpty => 'لا توجد قوالب بعد. احفظ أي تصميم كقالب من «إنشاء ذكي».';

  @override
  String get textAnswerHint => 'اكتب هنا';

  @override
  String get priceAmount => 'المبلغ';

  @override
  String get barcodeValue => 'رقم الباركود';

  @override
  String get generateStoreCode => 'ولّد رقماً للمتجر';

  @override
  String barcodeFixTo(String code) {
    return 'صحّح إلى $code';
  }

  @override
  String get barcodeLooksGood => 'الرقم صحيح';

  @override
  String get dateValue => 'التاريخ (سنة-شهر-يوم)';

  @override
  String get calendarGregorian => 'ميلادي';

  @override
  String get calendarHijri => 'هجري';

  @override
  String get sizeWidthMm => 'العرض (مم)';

  @override
  String get sizeHeightMm => 'الارتفاع (مم)';

  @override
  String get nextStepTitle => 'الخطوة التالية';

  @override
  String get checklistTitle => 'أول ملصق في 3 خطوات';

  @override
  String checklistProgress(int done) {
    return '$done من 3';
  }

  @override
  String get tourDone => 'فهمت';

  @override
  String get dismissTip => 'إخفاء';

  @override
  String get coachShowMe => 'أرني';

  @override
  String get coachDoIt => 'نفّذها عني';

  @override
  String get coachNext => 'التالي';

  @override
  String get help => 'مساعدة';

  @override
  String get helpCenter => 'مركز المساعدة';

  @override
  String get helpSearchHint => 'ابحث في المساعدة…';

  @override
  String get helpNoResults => 'لا توجد نتائج. جرّب كلمة أخرى.';

  @override
  String get guidanceSection => 'الإرشاد';

  @override
  String get modeBeginner => 'مبتدئ';

  @override
  String get modeExpert => 'خبير';

  @override
  String get modeHint => 'الخبير يخفي التلميحات التعليمية ويبقي التحذيرات المهمة.';

  @override
  String get resetTips => 'إعادة ضبط التلميحات';

  @override
  String get tipsResetDone => 'ستظهر التلميحات من جديد';

  @override
  String get noPrinterForPrint => 'أضف طابعة أولاً للطباعة';

  @override
  String get paletteTitle => 'بحث الأوامر';

  @override
  String get paletteHint => 'اكتب أمراً أو صفحة أو اسم ملف… (Ctrl+K)';

  @override
  String get paletteEmpty => 'لا نتائج. جرّب كلمة أخرى.';

  @override
  String get paletteActions => 'أوامر';

  @override
  String get paletteGoTo => 'اذهب إلى';

  @override
  String get paletteRecentFile => 'ملف حديث';

  @override
  String get paletteDesign => 'تصميم';

  @override
  String get newLabel => 'ملصق جديد';

  @override
  String get openFile => 'افتح ملفاً';

  @override
  String get printLastNone => 'لم تطبع أي ملصق بعد.';

  @override
  String get productLibrary => 'مكتبة المنتجات';

  @override
  String get addPrinterAction => 'أضف طابعة';

  @override
  String get importDataAction => 'استورد بيانات';

  @override
  String get savedNow => 'حُفظ';

  @override
  String get recentFiles => 'ملفات حديثة';

  @override
  String recentFileMissing(String name) {
    return 'الملف لم يعد موجوداً: $name';
  }

  @override
  String get dropHere => 'أفلت الملف هنا';

  @override
  String dropUnsupported(String name) {
    return 'نوع الملف غير مدعوم: $name';
  }

  @override
  String get dropImageNeedsEditor => 'افتح تصميماً ثم أفلت الصورة عليه.';

  @override
  String dataImportedNamed(String name) {
    return 'استُورد «$name»';
  }

  @override
  String get imageAdded => 'أضيفت الصورة';

  @override
  String get deletedLayer => 'حُذف العنصر';

  @override
  String deletedLayers(int n) {
    return 'حُذفت $n عناصر';
  }

  @override
  String deletedPrinter(String name) {
    return 'حُذفت الطابعة «$name»';
  }

  @override
  String deletedProduct(String name) {
    return 'حُذف المنتج «$name»';
  }

  @override
  String deletedProducts(int n) {
    return 'حُذف $n منتجات';
  }

  @override
  String get recoveryTitle => 'استعادة آخر تعديل غير محفوظ؟';

  @override
  String recoveryBody(String name, String time) {
    return 'أُغلق التطبيق قبل حفظ تعديلاتك على «$name» ($time).';
  }

  @override
  String get recoveryRestore => 'استعد التعديل';

  @override
  String get recoveryDiscard => 'تجاهل';

  @override
  String get recoveryDone => 'استُعيد آخر تعديل';

  @override
  String get units => 'وحدة القياس';

  @override
  String get unitsMm => 'مليمتر';

  @override
  String get unitsInch => 'إنش';

  @override
  String get scanSection => 'الماسح والمنتجات';

  @override
  String get offLookup => 'ابحث عن اسم المنتج في Open Food Facts';

  @override
  String get offPrivacy =>
      'عند التفعيل يُرسل رقم الباركود فقط (دون أي بيانات أخرى) إلى خادم Open Food Facts العام عبر الإنترنت لجلب اسم المنتج. معطّل افتراضياً، والتطبيق يعمل كاملاً دونه.';

  @override
  String offFound(String name) {
    return 'من Open Food Facts: $name';
  }

  @override
  String get offNotFound => 'لم يُعثر على المنتج في Open Food Facts';

  @override
  String get offFailed => 'تعذّر الاتصال بـ Open Food Facts';

  @override
  String get scanBarcode => 'امسح الباركود بالكاميرا';

  @override
  String get scanManual => 'أدخل الرقم يدوياً';

  @override
  String get scanTorch => 'الإضاءة';

  @override
  String get scanNoCamera => 'لا توجد كاميرا أو لم يُسمح بها. أدخل الرقم يدوياً.';

  @override
  String scanFoundInLibrary(String name) {
    return 'وُجد في المكتبة: $name';
  }

  @override
  String get libraryEmpty => 'لا توجد منتجات بعد. أضف منتجاً أو استورد ملف Excel/CSV.';

  @override
  String get librarySearch => 'ابحث بالاسم أو الباركود أو الرمز';

  @override
  String get addProduct => 'أضف منتجاً';

  @override
  String get editProduct => 'عدّل المنتج';

  @override
  String get importProducts => 'استورد منتجات';

  @override
  String get exportProducts => 'صدّر CSV';

  @override
  String productsImported(int n) {
    return 'أُضيف $n منتجاً';
  }

  @override
  String productsImportedSkipped(int n, int bad) {
    return 'أُضيف $n منتجاً، وتُرك $bad صفاً به أخطاء';
  }

  @override
  String productsExported(String path) {
    return 'صُدّرت المنتجات إلى $path';
  }

  @override
  String selectedCount(int n) {
    return '$n محدد';
  }

  @override
  String get batchFromProducts => 'اطبع المحدد';

  @override
  String get pickDesignForBatch => 'اختر تصميم الملصق للطباعة';

  @override
  String get pickProduct => 'اختر من المكتبة';

  @override
  String get fillFromProduct => 'املأ من منتج';

  @override
  String filledFromProduct(String name) {
    return 'مُلئ من «$name»';
  }

  @override
  String get nothingToFill => 'لا توجد حقول تطابق المنتج (اسم، سعر، باركود…)';

  @override
  String get productName => 'اسم المنتج';

  @override
  String get productSku => 'الرمز (SKU)';

  @override
  String get productBarcode => 'الباركود';

  @override
  String get productPrice => 'السعر';

  @override
  String get productCurrency => 'العملة';

  @override
  String get productUnit => 'الوحدة';

  @override
  String get productExpiryDays => 'الصلاحية (بالأيام)';

  @override
  String get productNotes => 'ملاحظات';

  @override
  String get productImage => 'صورة';

  @override
  String productDuplicateBarcode(String name) {
    return 'هذا الباركود مستخدم لمنتج آخر: $name';
  }

  @override
  String get vRequired => 'هذا الحقل مطلوب';

  @override
  String get vNumber => 'اكتب رقماً صحيحاً، مثل 12.50';

  @override
  String get vPositive => 'يجب أن يكون الرقم أكبر من صفر';

  @override
  String get vWholeDays => 'اكتب عدد أيام صحيحاً بين 0 و 3650';

  @override
  String get vCurrency => 'العملة ثلاثة أحرف إنجليزية، مثل SAR';

  @override
  String get vBarcodeDigits => 'الباركود يحتوي رموزاً غير مسموحة';

  @override
  String get vBarcodeCheck => 'رقم التحقق الأخير غير صحيح — راجع الرقم';

  @override
  String get vTooLong => 'النص أطول من المسموح';

  @override
  String vRange(String min, String max) {
    return 'القيمة بين $min و $max';
  }

  @override
  String get vIp => 'اكتب عنوان IP صحيحاً، مثل 192.168.1.50';

  @override
  String get requiredField => 'حقل مطلوب';

  @override
  String get requiredFieldHint => 'لن تُطبع الملصقات وهذا الحقل فارغ';

  @override
  String requiredEmptyBlock(String names) {
    return 'أكمل الحقول المطلوبة قبل الطباعة: $names';
  }

  @override
  String requiredEmptyBatch(int n, String names) {
    return '$n سجلات ينقصها حقل مطلوب ($names). أكملها ثم اطبع.';
  }

  @override
  String get shortcutsHelp => 'اختصارات لوحة المفاتيح';

  @override
  String get camScanTitle => 'وجّه الكاميرا نحو الباركود';

  @override
  String get camScanHint => 'ضع الباركود داخل الإطار، يُقرأ تلقائياً';

  @override
  String get printLastLabel => 'اطبع آخر ملصق';

  @override
  String get librarySub => 'أسعار وباركود جاهزة';

  @override
  String get paletteSub => 'Ctrl+K — ابحث عن أي أمر';

  @override
  String get lastPrinted => 'آخر ما طُبع';

  @override
  String get lanPrintViaPc => 'اطبع عبر الحاسوب';

  @override
  String get lanConnectTitle => 'الاتصال بالحاسوب';

  @override
  String get lanConnectHint =>
      'على الحاسوب افتح الإعدادات ← مضيف طباعة وشغّله، ثم امسح الرمز أو اكتب العنوان والرمز السري. يجب أن يكون الجهازان على نفس الشبكة.';

  @override
  String get lanScanQr => 'امسح رمز QR من الحاسوب';

  @override
  String get lanHostAddress => 'عنوان الحاسوب (IP)';

  @override
  String get lanPort => 'المنفذ';

  @override
  String get lanPin => 'الرمز السري (٦ أرقام)';

  @override
  String get lanConnect => 'اتصل';

  @override
  String get lanBadAddress => 'اكتب عنوان شبكة محلية صحيحاً (مثل 192.168.1.20) ورمزاً من ٦ أرقام.';

  @override
  String lanConnectedTo(String name) {
    return 'متصل بـ $name';
  }

  @override
  String get lanDisconnect => 'قطع الاتصال';

  @override
  String get lanChoosePrinter => 'اختر طابعة من طابعات الحاسوب';

  @override
  String get lanNoPrinters => 'لا توجد طابعات على الحاسوب. أضف طابعة هناك أولاً.';

  @override
  String get lanSend => 'اطبع على الحاسوب';

  @override
  String lanSent(String copies, String printer) {
    return 'أُرسلت $copies نسخة إلى $printer';
  }

  @override
  String get lanBadQr => 'هذا الرمز ليس رمز مضيف طباعة.';

  @override
  String get lanErrBadPin => 'الرمز السري غير صحيح.';

  @override
  String get lanErrLocked => 'محاولات خاطئة كثيرة. انتظر ٥ دقائق ثم حاول.';

  @override
  String get lanErrRateLimited => 'طلبات كثيرة. انتظر دقيقة.';

  @override
  String get lanErrUnreachable =>
      'تعذّر الوصول إلى الحاسوب. تأكد أن الجهازين على نفس الشبكة وأن مضيف الطباعة مفعّل.';

  @override
  String get lanErrUnauthorized =>
      'أُلغيت الثقة بهذا الهاتف أو انتهى الاقتران. أدخل الرمز السري من جديد.';

  @override
  String get lanErrTooWide => 'الملصق أعرض من رأس هذه الطابعة.';

  @override
  String lanErrPrint(String detail) {
    return 'فشلت الطباعة على الحاسوب: $detail';
  }

  @override
  String lanErrOther(String code) {
    return 'خطأ في الاتصال ($code)';
  }

  @override
  String get lanHostSection => 'مضيف طباعة';

  @override
  String get lanHostSwitch => 'شارك طابعات هذا الحاسوب مع الهواتف على نفس الشبكة';

  @override
  String get lanHostOffNote =>
      'متوقف افتراضياً. يعمل على الشبكة المحلية فقط، ويحتاج الهاتف الرمز السري.';

  @override
  String get lanFirewallNote =>
      'عند التشغيل الأول قد يسأل جدار حماية Windows: اسمح للشبكات الخاصة فقط، لا العامة.';

  @override
  String get lanHostPin => 'الرمز السري';

  @override
  String get lanNewPin => 'رمز جديد';

  @override
  String get lanScanFromPhone => 'من الهاتف: الطباعة ← اطبع عبر الحاسوب ← امسح الرمز.';

  @override
  String lanPaired(String count) {
    return 'هواتف موثوقة: $count';
  }

  @override
  String get lanJobLog => 'سجل طلبات الطباعة';

  @override
  String get lanNoJobs => 'لا طلبات بعد.';

  @override
  String lanHostError(String error) {
    return 'تعذّر تشغيل المضيف: $error';
  }

  @override
  String get lanNoNetwork => 'الحاسوب غير متصل بشبكة محلية.';

  @override
  String get lanApply => 'تطبيق';

  @override
  String get ocrTitle => 'ملصق من صورة';

  @override
  String get ocrLatinOnly =>
      'محرك «لاتيني سريع» (Google ML Kit) يقرأ الحروف اللاتينية والأرقام والباركود فقط، وقراءة النص العربي غير مدعومة فيه. لقراءة العربية نزّل حزمة العربية أدناه، أو أضف النص العربي بنفسك في المحرر.';

  @override
  String get ocrLabelSize => 'مقاس الملصق الجديد';

  @override
  String get ocrTakePhoto => 'التقط صورة';

  @override
  String get ocrPickPhoto => 'من المعرض';

  @override
  String get ocrNothing => 'لم يُعثر على نص لاتيني أو باركود في الصورة. جرّب صورة أوضح وأقرب.';

  @override
  String ocrFound(String texts, String codes) {
    return 'وُجد $texts نص و$codes رمز';
  }

  @override
  String get ocrOpenEditor => 'افتح في المحرر للمراجعة';

  @override
  String get ocrReviewNote => 'راجع كل نص قبل الطباعة: القراءة الآلية قد تخطئ.';

  @override
  String get ocrDesignName => 'ملصق من صورة';

  @override
  String get fromPhoto => 'من صورة';

  @override
  String get fromPhotoSub => 'صوّر ملصقاً قديماً وحوّله إلى تصميم';

  @override
  String get transportBluetooth => 'بلوتوث (أندرويد)';

  @override
  String get btAddress => 'عنوان البلوتوث (MAC)';

  @override
  String get sourceBluetooth => 'بلوتوث';

  @override
  String get btSectionTitle => 'طابعات البلوتوث';

  @override
  String get btSectionHint =>
      'اقرن الطابعة أولاً من إعدادات البلوتوث في الهاتف (الرمز غالباً 0000 أو 1234). ندعم البلوتوث الكلاسيكي (SPP) فقط، لا طابعات BLE. الاقتراح من اسم الجهاز فقط، فأكّده بملصق الاختبار.';

  @override
  String get btNonePaired => 'لا توجد أجهزة بلوتوث مقترنة.';

  @override
  String get btNearbyTitle => 'أجهزة قريبة (غير مقترنة)';

  @override
  String get btNoneNearby => 'لم نجد أجهزة بلوتوث قريبة.';

  @override
  String get btSearchNearby => 'ابحث عن أجهزة قريبة';

  @override
  String get btSearching => 'جارٍ البحث…';

  @override
  String get btProblemUnsupported => 'هذا الجهاز لا يدعم البلوتوث.';

  @override
  String get btProblemOff => 'البلوتوث مغلق. شغّله من إعدادات الهاتف ثم أعد الفحص.';

  @override
  String get btProblemDenied =>
      'لم يُسمح للتطبيق باستخدام الأجهزة القريبة. اسمح به من إعدادات التطبيق ثم أعد الفحص.';

  @override
  String btProblemFailed(String detail) {
    return 'تعذّر فحص البلوتوث: $detail';
  }

  @override
  String btBleSkipped(int count) {
    return 'أُخفي $count جهاز BLE فقط (غير مدعوم).';
  }

  @override
  String get ocrTesseractNote =>
      'يقرأ العربية والإنجليزية والأرقام على الجهاز دون إنترنت (Tesseract). القراءة أبطأ من «لاتيني سريع» وقد تخطئ في الخطوط المزخرفة والصور المائلة، والنصوص غير المؤكدة تُعلَّم «راجع».';

  @override
  String get ocrEngineTitle => 'محرك القراءة';

  @override
  String get ocrEngineAuto => 'تلقائي';

  @override
  String get ocrEngineLatin => 'لاتيني سريع';

  @override
  String get ocrEngineArabic => 'عربي + إنجليزي';

  @override
  String get ocrArabicPack => 'حزمة اللغة العربية';

  @override
  String ocrPackNotInstalled(String size) {
    return 'غير مثبتة. تُنزَّل مرة واحدة فقط إذا طلبت ($size)، ثم تعمل القراءة دون إنترنت. المصدر: بيانات Tesseract الرسمية (رخصة Apache-2.0)، ويُتحقَّق من بصمة كل ملف.';
  }

  @override
  String ocrPackInstalled(String size) {
    return 'مثبتة ($size) وتعمل دون إنترنت. «تلقائي» يستعملها الآن.';
  }

  @override
  String ocrPackDownload(String size) {
    return 'نزّل الحزمة ($size)';
  }

  @override
  String ocrPackDownloading(String done, String total) {
    return 'جارٍ التنزيل… $done من $total';
  }

  @override
  String get ocrPackCancel => 'إلغاء التنزيل';

  @override
  String get ocrPackRemove => 'احذف الحزمة';

  @override
  String ocrPackFailed(String error) {
    return 'تعذّر تنزيل الحزمة ($error). تأكد من الاتصال بالإنترنت وحاول مرة أخرى.';
  }

  @override
  String get ocrPackChecksum =>
      'الملف الذي وصل لا يطابق البصمة المتوقعة فحُذف ولم يُستعمل. حاول مرة أخرى.';

  @override
  String get ocrLowConfidence => 'ثقة منخفضة — راجع';

  @override
  String ocrLowCount(String n) {
    return '$n من النصوص بثقة منخفضة، راجعها في المحرر قبل الطباعة.';
  }

  @override
  String get thermalPreview => 'معاينة حرارية';

  @override
  String get thermalPreviewHint =>
      'كل مربع نقطة واحدة يسخّنها رأس الطباعة. كبّر بإصبعين أو بعجلة الفأرة لرؤية النقاط.';

  @override
  String get thermalLegendBitmap => 'صورة نقطية';

  @override
  String get thermalLegendNative => 'أمر الطابعة';

  @override
  String get thermalLegendText => 'نص بخط الطابعة (تقريبي)';

  @override
  String thermalSize(String size, String dpi) {
    return '$size نقطة · $dpi نقطة/بوصة';
  }

  @override
  String get thermalNoClip => 'لا شيء خارج منطقة الطباعة.';

  @override
  String thermalClipped(String name, String dots, String edge) {
    return '«$name» يُقصّ منه $dots نقطة عند $edge.';
  }

  @override
  String thermalClippedHead(String name, String dots) {
    return '«$name» يتجاوز عرض رأس الطباعة بـ $dots نقطة ولن يُطبع هذا الجزء.';
  }

  @override
  String get edgeLeft => 'الحافة اليسرى';

  @override
  String get edgeRight => 'الحافة اليمنى';

  @override
  String get edgeTop => 'الحافة العليا';

  @override
  String get edgeBottom => 'الحافة السفلى';

  @override
  String get sizeSuggestTitle => 'مقاس أنسب';

  @override
  String sizeApply(String pct) {
    return 'طبّق المقاس (تحجيم $pct٪)';
  }

  @override
  String get sizeApplied => 'تم تغيير مقاس الملصق وتحجيم التصميم. يمكنك التراجع.';

  @override
  String sizeSkippedWide(String n) {
    return 'استُبعد $n من المقاسات لأنها أعرض من رأس الطباعة.';
  }

  @override
  String get queueTitle => 'طابور الطباعة';

  @override
  String get queueEmpty => 'لا توجد مهام في الطابور. أرسل طباعة دفعة من شاشة «طباعة دفعة».';

  @override
  String get queueStatePending => 'بانتظار الطابعة';

  @override
  String get queueStatePrinting => 'يطبع الآن';

  @override
  String get queueStatePaused => 'متوقف مؤقتاً';

  @override
  String get queueStateDone => 'اكتمل';

  @override
  String get queueStateFailed => 'تعذّر الإكمال';

  @override
  String get queueStateCancelled => 'أُلغي';

  @override
  String queueProgress(String sent, String total, String labels) {
    return '$sent من $total صفاً · $labels ملصقاً';
  }

  @override
  String queueEta(String time) {
    return 'الوقت المتبقي (تقدير): $time';
  }

  @override
  String queueEtaMinutes(String n) {
    return 'نحو $n دقيقة';
  }

  @override
  String get queueEtaUnderMinute => 'أقل من دقيقة';

  @override
  String get queuePause => 'إيقاف مؤقت';

  @override
  String get queueResume => 'متابعة';

  @override
  String get queueCancel => 'إلغاء المهمة';

  @override
  String queueRetryFrom(String row) {
    return 'أكمل من الصف $row';
  }

  @override
  String get queuePausing => 'سيتوقف بعد الدفعة الحالية…';

  @override
  String get queueCancelling => 'سيُلغى بعد الدفعة الحالية…';

  @override
  String queueSkipped(String n) {
    return 'تخطّى $n صفاً (بيانات ناقصة أو كمية صفر).';
  }

  @override
  String get queueUncertainTitle => 'هل طُبعت هذه الملصقات؟';

  @override
  String queueUncertainBody(String from, String to, String labels) {
    return 'انقطع الإرسال إلى الطابعة أثناء الصفوف من $from إلى $to ($labels ملصقاً)، ولا نعرف كم منها طُبع. انظر إلى الطابعة ثم اختر، حتى لا يُطبع ملصق مرتين.';
  }

  @override
  String get queueNonePrinted => 'لم يُطبع منها شيء — أعد إرسالها';

  @override
  String get queueAllPrinted => 'طُبعت كلها — تابع بعدها';

  @override
  String get queueSomePrinted => 'طُبع بعضها — أكمل من صف…';

  @override
  String get queueFromRowTitle => 'من أي صف نكمل؟';

  @override
  String queueFromRowHint(String from, String to) {
    return 'رقم صف بين $from و$to';
  }

  @override
  String get queueClearFinished => 'امسح المنتهية';

  @override
  String get queueSend => 'إلى الطابور';

  @override
  String queueConfirm(String rows, String printer) {
    return 'سيُرسَل $rows صفاً إلى طابور «$printer» على دفعات. يمكنك الإيقاف المؤقت أو الإلغاء من شاشة الطابور، ويُكمل الطابور بعد إعادة فتح التطبيق.';
  }

  @override
  String get queueAdded => 'أُضيفت المهمة إلى طابور الطباعة.';

  @override
  String queueLastError(String error) {
    return 'آخر خطأ: $error';
  }

  @override
  String get queueAppStopped => 'توقّف التطبيق أثناء الإرسال.';

  @override
  String get lanTrustedTitle => 'الأجهزة الموثوقة';

  @override
  String get lanTrustedNone =>
      'لا توجد هواتف موثوقة بعد. يصبح الهاتف موثوقاً بعد إدخال الرمز السري مرة واحدة.';

  @override
  String get lanTrustedNote =>
      'الهاتف الموثوق يطبع دون رمز سري حتى بعد إعادة تشغيل الحاسوب أو تغيير الرمز. ألغِ الثقة بأي هاتف لا تعرفه أو لم تعد تستخدمه.';

  @override
  String lanTrustedSince(String date) {
    return 'موثوق منذ $date';
  }

  @override
  String lanLastSeen(String date) {
    return 'آخر طلب $date';
  }

  @override
  String get lanRevoke => 'إلغاء الثقة';

  @override
  String get lanRevokeAll => 'إلغاء الثقة بالكل';

  @override
  String lanRevokeConfirm(String name) {
    return 'سيحتاج «$name» إلى الرمز السري من جديد ليطبع على هذا الحاسوب.';
  }

  @override
  String get lanErrOldClient =>
      'هذا الهاتف يستخدم إصداراً أقدم من التطبيق. حدّث التطبيق على الهاتف ثم أدخل الرمز السري من جديد.';

  @override
  String get lanSecurityNote =>
      'كل طلب موقَّع بمفتاح خاص بالهاتف (HMAC) ولا يُقبل طلب مكرر أو معدَّل، لكن الاتصال نفسه غير مشفّر: استخدمه على شبكة المحل الخاصة فقط.';

  @override
  String get updateSection => 'التحديثات';

  @override
  String get updateSwitch => 'تحقّق من وجود إصدار جديد';

  @override
  String get updateSwitchNote =>
      'متوقف افتراضياً. عند التفعيل يسأل GitHub مرة واحدة يومياً على الأكثر عند فتح التطبيق، ولا يُرسل شيئاً عنك. لا يُنزَّل أي تحديث ولا يُثبَّت تلقائياً.';

  @override
  String get updateCheckNow => 'تحقّق الآن';

  @override
  String get updateChecking => 'جارٍ التحقق…';

  @override
  String updateCurrent(String version) {
    return 'الإصدار الحالي: $version';
  }

  @override
  String get updateUpToDate => 'لديك أحدث إصدار.';

  @override
  String get updateFailed => 'تعذّر التحقق الآن (لا اتصال بالإنترنت؟). سيحاول مرة أخرى غداً.';

  @override
  String updateAvailable(String version) {
    return 'إصدار جديد: $version';
  }

  @override
  String get updatePrerelease => 'تجريبي';

  @override
  String get updateNotes => 'ما الجديد';

  @override
  String updateDownload(String file) {
    return 'تنزيل $file';
  }

  @override
  String updateDownloadSize(String mb) {
    return 'الحجم: $mb ميغابايت';
  }

  @override
  String get updateReleasePage => 'صفحة الإصدار';

  @override
  String get updateNoAsset => 'لا يوجد ملف مناسب لهذا الجهاز في هذا الإصدار؛ افتح صفحة الإصدار.';

  @override
  String get updateInstallNote =>
      'بعد التنزيل افتح الملف بنفسك لتثبيته. قارن بصمته مع SHA256SUMS.txt في صفحة الإصدار.';

  @override
  String updateLastCheck(String date) {
    return 'آخر تحقق: $date';
  }

  @override
  String get matrixQr => 'QR';

  @override
  String get matrixGs1Dm => 'GS1 DataMatrix';

  @override
  String get matrixGs1Note =>
      'اكتب البيانات بصيغة GS1 بين أقواس، مثل (01)رقم GTIN ثم (17)تاريخ الانتهاء YYMMDD و(10)رقم التشغيلة. الرمز مربّع فقط.';

  @override
  String get gs1Data => 'بيانات GS1';

  @override
  String get expiryTitle => 'تواريخ الانتهاء';

  @override
  String get expiryCheckNow => 'افحص الآن';

  @override
  String get expiryAddBatch => 'إضافة دفعة';

  @override
  String get expiryLead => 'التنبيه قبل الانتهاء بـ';

  @override
  String expiryLeadDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يوماً',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم واحد',
      zero: 'يوم الانتهاء فقط',
    );
    return '$_temp0';
  }

  @override
  String get expiryNoteAndroid =>
      'يفحص التطبيق الدفعات عند فتحه وعند الضغط على «افحص الآن»، ويعرض إشعاراً لكل دفعة مرة واحدة. لا يوجد فحص في الخلفية والتطبيق مغلق.';

  @override
  String get expiryNoteInApp =>
      'على هذا الجهاز تظهر التنبيهات في هذه القائمة فقط (لا إشعارات نظام). يفحص التطبيق عند فتحه وعند الضغط على «افحص الآن»، ولا يوجد فحص في الخلفية.';

  @override
  String get expiryEmpty => 'لا توجد دفعات منتهية أو قريبة الانتهاء';

  @override
  String expiryExpired(int count) {
    return 'منتهية ($count)';
  }

  @override
  String expirySoon(int count) {
    return 'تنتهي قريباً ($count)';
  }

  @override
  String expiryOkCount(int count) {
    return '$count دفعة أخرى صالحة بعد مدة التنبيه';
  }

  @override
  String expiryDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'بعد $days يوم',
      many: 'بعد $days يوماً',
      few: 'بعد $days أيام',
      two: 'بعد يومين',
      one: 'بعد يوم',
    );
    return '$_temp0';
  }

  @override
  String expiryDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'منذ $days يوم',
      many: 'منذ $days يوماً',
      few: 'منذ $days أيام',
      two: 'منذ يومين',
      one: 'منذ يوم',
    );
    return '$_temp0';
  }

  @override
  String get expiryToday => 'تنتهي اليوم';

  @override
  String get expiryBatchNo => 'التشغيلة';

  @override
  String expiryQty(int qty) {
    return 'الكمية $qty';
  }

  @override
  String get expiryQtyLabel => 'الكمية (اختياري)';

  @override
  String get expiryDateLabel => 'تاريخ الانتهاء (سنة-شهر-يوم)';

  @override
  String get expiryChooseProduct => 'اختر المنتج من المكتبة';

  @override
  String get expiryNeedProduct => 'اختر المنتج أولاً';

  @override
  String get expiryBadDate => 'اكتب التاريخ بصيغة 2027-03-31';

  @override
  String expiryNoticeExpired(String name) {
    return 'انتهت صلاحية: $name';
  }

  @override
  String expiryNoticeSoon(String name) {
    return 'قارب على الانتهاء: $name';
  }

  @override
  String get expiryPermissionDenied =>
      'الإشعارات غير مسموح بها. فعّلها من إعدادات أندرويد، والقائمة هنا تعمل دائماً.';

  @override
  String expiryNotified(int count) {
    return 'تم إرسال $count إشعار';
  }

  @override
  String expiryDueInApp(int count) {
    return '$count تنبيه في القائمة';
  }

  @override
  String get expiryNothingNew => 'لا جديد: كل التنبيهات ظهرت من قبل';

  @override
  String get galleryTitle => 'معرض القوالب';

  @override
  String get galleryPickTitle => 'اختر قالباً';

  @override
  String get galleryWizard => 'ساعدني أختار';

  @override
  String get gallerySearch => 'ابحث: سعر، صلاحية، ميزان، دواء، 50×30…';

  @override
  String get galleryAllSizes => 'كل المقاسات';

  @override
  String galleryCount(int count) {
    return '$count قالب';
  }

  @override
  String get galleryEmpty => 'لا توجد قوالب تطابق البحث';

  @override
  String get galleryOpen => 'معرض القوالب';

  @override
  String get printWithTemplate => 'اطبع بالقالب';

  @override
  String get printWithTemplateDone => 'جُهّز الملصق من القالب ببيانات المنتج';

  @override
  String get productTemplate => 'القالب عند الطباعة';

  @override
  String get productTemplateNone => 'بدون';

  @override
  String get productTemplatePick => 'اختر';

  @override
  String get libraryGs1 => 'منشئ باركود GS1';

  @override
  String get libraryScale => 'ملصق الميزان';

  @override
  String get gs1Title => 'منشئ باركود GS1';

  @override
  String get gs1FromLibrary => 'املأ من منتج في المكتبة';

  @override
  String get gs1Gtin => 'GTIN (01) — رقم الباركود';

  @override
  String get gs1Expiry => 'تاريخ الانتهاء (17) — سنة-شهر-يوم';

  @override
  String get gs1Batch => 'التشغيلة (10)';

  @override
  String get gs1Serial => 'الرقم التسلسلي (21)';

  @override
  String get gs1Linear => 'GS1-128';

  @override
  String get gs1Note =>
      'تُبنى البيانات وفق مواصفات GS1 العامة: GTIN بـ14 رقماً والتاريخ YYMMDD. امسح الملصق المطبوع بقارئ يدعم GS1 قبل اعتماده.';

  @override
  String get gs1Copy => 'نسخ';

  @override
  String get gs1Copied => 'نُسخت بيانات GS1';

  @override
  String get gs1Create => 'أنشئ ملصقاً';

  @override
  String get gs1ErrGtin => 'رقم GTIN غير صحيح: تأكد من الأرقام ومن رقم التحقق الأخير';

  @override
  String get gs1ErrBracket => 'لا يمكن استخدام الأقواس ( ) داخل القيم';

  @override
  String get gs1ErrEmpty => 'أدخل GTIN أو حقلاً واحداً على الأقل';

  @override
  String gs1ErrLength(String ai) {
    return 'طول القيمة في $ai غير مسموح';
  }

  @override
  String gs1ErrCharset(String ai) {
    return 'حرف غير مسموح في $ai: استخدم الحروف اللاتينية والأرقام وبعض الرموز';
  }

  @override
  String get gs1ErrDate => 'تاريخ غير صالح: اكتبه مثل 2027-12-31';

  @override
  String gs1ErrDuplicate(String ai) {
    return '$ai مكرر';
  }

  @override
  String get gs1ErrSyntax => 'صيغة GS1 غير صحيحة';

  @override
  String get scaleTitle => 'ملصق الميزان';

  @override
  String get scaleNote =>
      'تخطيط باركود الميزان (البادئة 20–29) يختلف من متجر لآخر ومن مورّد ميزان لآخر، ولا تفرض GS1 تقسيماً واحداً. أدخل التخطيط الذي يستخدمه نظام نقاط البيع لديك كما يعطيك إياه المورّد؛ التطبيق لا يفترض أي تخطيط.';

  @override
  String get scalePrefix => 'البادئة (20–29)';

  @override
  String get scaleItemDigits => 'أرقام الصنف';

  @override
  String get scaleValueDigits => 'أرقام الوزن/السعر';

  @override
  String get scaleDecimals => 'المنازل العشرية';

  @override
  String get scaleKindWeight => 'وزن';

  @override
  String get scaleKindPrice => 'سعر';

  @override
  String get scalePcd => 'رقم تحقق للوزن/السعر';

  @override
  String get scaleLayoutOk => 'التخطيط مكتمل: 12 رقماً ثم رقم التحقق';

  @override
  String get scaleErrPrefix => 'البادئة رقمان من 20 إلى 29';

  @override
  String get scaleErrPcd => 'مع رقم التحقق تكون أرقام القيمة 4 أو 5';

  @override
  String get scaleErrDecimals => 'المنازل العشرية من 0 إلى 5';

  @override
  String scaleErrDigits(int count) {
    return 'مجموع الأرقام $count من 12 (البادئة + الصنف + التحقق + القيمة)';
  }

  @override
  String get scaleSave => 'احفظ التخطيط';

  @override
  String get scaleSaved => 'حُفظ التخطيط';

  @override
  String get scaleTry => 'جرّب التخطيط';

  @override
  String get scaleItemCode => 'رقم الصنف';

  @override
  String get scaleWeightKg => 'الوزن (كجم)';

  @override
  String get scalePriceSar => 'السعر (ر.س)';

  @override
  String get scaleUnitPrice => 'سعر الكيلو (ر.س)';

  @override
  String scaleErrValue(int item, int value) {
    return 'رقم الصنف $item أرقام والقيمة حتى $value أرقام';
  }

  @override
  String scaleTotal(String total) {
    return 'المبلغ: $total';
  }

  @override
  String get scaleCreate => 'أنشئ ملصق ميزان';

  @override
  String get approvalApprove => 'وافق';

  @override
  String get approvalApprover => 'المشرف أو المدير';

  @override
  String get approvalMaxHelp => 'اتركه فارغاً لعدم وضع حد';

  @override
  String get approvalMaxLabels => 'الحد الأقصى للملصقات دون موافقة';

  @override
  String get approvalNoDesigns => 'لا توجد تصاميم محفوظة بعد.';

  @override
  String get approvalPolicyHelp =>
      'مهام المشغّل الكبيرة أو على تصاميم مختارة تحتاج رمز مشرف أو مدير.';

  @override
  String get approvalPolicySwitch => 'اطلب موافقة على طباعة المشغّل';

  @override
  String get approvalPolicyTitle => 'موافقة الطباعة';

  @override
  String get approvalReasonTemplate => 'هذا التصميم يحتاج موافقة قبل الطباعة.';

  @override
  String approvalReasonTooMany(String max) {
    return 'المهمة أكثر من $max ملصق وتحتاج موافقة.';
  }

  @override
  String get approvalReject => 'ارفض';

  @override
  String get approvalSameDeviceNote =>
      'الموافقة تتم على هذا الجهاز برمز المشرف أو المدير. المهام المُرسلة إلى الطابور تنتظر حتى يوافق أحدهم من شاشة الطابور.';

  @override
  String get approvalTemplates => 'تصاميم تحتاج موافقة دائماً';

  @override
  String get approvalTitle => 'موافقة المشرف';

  @override
  String get auditAll => 'كل الأحداث';

  @override
  String get auditEmpty => 'لا توجد أحداث بعد.';

  @override
  String get auditExport => 'تصدير CSV';

  @override
  String get auditLanJob => 'طباعة من هاتف';

  @override
  String get auditPrintApproved => 'وافق على طباعة';

  @override
  String get auditPrintDone => 'طباعة مكتملة';

  @override
  String get auditPrintFailed => 'طباعة تعذّرت';

  @override
  String get auditPrintsOnly => 'الطباعة فقط';

  @override
  String get auditSignIn => 'دخول';

  @override
  String get auditSignInFailed => 'رمز خاطئ';

  @override
  String get auditSingleUser => 'المستخدم المحلي';

  @override
  String get auditSync => 'مزامنة';

  @override
  String get auditTitle => 'سجل التدقيق';

  @override
  String get queueAddedAwaiting => 'أُضيفت إلى الطابور بانتظار موافقة المشرف.';

  @override
  String queueRequestedApproved(String who, String by) {
    return 'طلبها $who · وافق $by';
  }

  @override
  String queueRequestedBy(String who) {
    return 'طلبها $who';
  }

  @override
  String get queueStateAwaiting => 'بانتظار الموافقة';

  @override
  String get syncAllowLan => 'اسمح بالمزامنة من الأجهزة الموثوقة';

  @override
  String get syncAllowLanHelp =>
      'الهواتف المقترنة بهذا الحاسوب تزامن المكتبة والقوالب والإعدادات العامة معه.';

  @override
  String syncBadFile(String code) {
    return 'ملف المزامنة غير صالح ($code).';
  }

  @override
  String syncDone(String applied, String conflicts, String failed) {
    return 'طُبّق $applied تغيير · $conflicts تعارض حُلّ بآخر تعديل · $failed تعذّر';
  }

  @override
  String get syncExport => 'صدّر ملف مزامنة';

  @override
  String get syncFiles => 'ملفات المزامنة';

  @override
  String syncFolderFiles(String count) {
    return 'قُرئ $count ملف من أجهزة أخرى.';
  }

  @override
  String get syncFolderHelp =>
      'اختر مجلداً مشتركاً (شبكة أو ذاكرة USB). كل جهاز يكتب ملفه فيه ويقرأ ملفات الأجهزة الأخرى.';

  @override
  String get syncFolderTitle => 'مزامنة عبر مجلد أو USB';

  @override
  String get syncImport => 'استورد ملف مزامنة';

  @override
  String get syncIntro =>
      'تُزامَن مكتبة المنتجات والتشغيلات والتصاميم والإعدادات العامة. إذا عُدّل السجل نفسه على جهازين يُعتمد آخر تعديل، والحذف ينتقل أيضاً.';

  @override
  String syncLanDone(String name) {
    return 'تمت المزامنة مع $name.';
  }

  @override
  String get syncLanHelp => 'يزامن مع الحاسوب الذي اقترن به هذا الهاتف في «اطبع عبر الحاسوب».';

  @override
  String get syncLanNotPaired => 'اقترن بالحاسوب أولاً من «اطبع عبر الحاسوب».';

  @override
  String get syncLanNow => 'زامن مع الحاسوب';

  @override
  String get syncLanOff => 'المزامنة غير مسموحة على الحاسوب. فعّلها من الإعدادات ← المزامنة.';

  @override
  String get syncLanTitle => 'المزامنة عبر الشبكة المحلية';

  @override
  String get syncNothingNew => 'لا جديد للمزامنة.';

  @override
  String get syncNow => 'زامن الآن';

  @override
  String get syncPickFolder => 'اختر المجلد';

  @override
  String get syncSecurityNote =>
      'لا تُزامَن أبداً: المستخدمون ورموز PIN ورمز الاسترداد وأسرار ربط الأجهزة والطابعات وصور المنتجات. الاتصال عبر الشبكة غير مشفّر (بلا TLS) لكنه موقّع لكل طلب، فاستخدمه على شبكة المحل الخاصة فقط. ملف المزامنة غير موقّع: استورد ملفات أجهزتك فقط.';

  @override
  String syncSkippedFiles(String files) {
    return 'تُجوهلت ملفات غير صالحة: $files';
  }

  @override
  String get syncTitle => 'المزامنة بين الأجهزة';

  @override
  String get teamAddUser => 'أضف مستخدماً';

  @override
  String get teamChangePin => 'غيّر الرمز';

  @override
  String get teamDisable => 'أوقف الأدوار';

  @override
  String get teamDisableConfirm =>
      'سيُحذف كل المستخدمين ورموزهم ويعود التطبيق لمستخدم واحد بلا رمز. سجل التدقيق يبقى.';

  @override
  String get teamEnable => 'فعّل الأدوار';

  @override
  String get teamEnableTitle => 'أنشئ حساب المدير الأول';

  @override
  String get teamForbidden => 'ليست لديك صلاحية لهذا.';

  @override
  String get teamForgotAdmin => 'نسيت رمز المدير؟';

  @override
  String get teamIntro =>
      'الأدوار اختيارية ومتوقفة افتراضياً. المدير يدير كل شيء، والمشرف يعدّل ويطبع ويوافق، والمشغّل يطبع فقط. لا تُحفظ الرموز نفسها، بل تجزئة مملّحة لها على هذا الجهاز فقط.';

  @override
  String get teamLastAdmin => 'يجب أن يبقى مدير واحد على الأقل.';

  @override
  String get teamLock => 'قفل';

  @override
  String teamLocked(String minutes) {
    return 'محاولات كثيرة. حاول بعد $minutes دقيقة.';
  }

  @override
  String teamMakeRole(String role) {
    return 'اجعله $role';
  }

  @override
  String get teamName => 'الاسم';

  @override
  String get teamNameRequired => 'اكتب الاسم.';

  @override
  String get teamNameTaken => 'الاسم مستخدم أو غير صالح.';

  @override
  String teamNeedPermission(String permission) {
    return 'هذه الصفحة تحتاج صلاحية «$permission». ادخل بمستخدم لديه الصلاحية.';
  }

  @override
  String get teamNewPin => 'الرمز الجديد';

  @override
  String get teamPin => 'الرمز (PIN)';

  @override
  String get teamPinAgain => 'أعد كتابة الرمز';

  @override
  String get teamPinMismatch => 'الرمزان غير متطابقين.';

  @override
  String get teamPinRule => 'من 4 إلى 8 أرقام.';

  @override
  String get teamPinTrivial => 'رمز سهل التخمين (مثل 0000 أو 1234). اختر غيره.';

  @override
  String get teamRecoverHelp =>
      'اكتب رمز الاسترداد الذي ظهر عند تفعيل الأدوار، ثم رمزاً جديداً للمدير. يعمل الرمز مرة واحدة ويظهر لك رمز جديد.';

  @override
  String get teamRecoverReset => 'أعد تعيين رمز المدير';

  @override
  String get teamRecoveryBody =>
      'اكتب هذا الرمز واحفظه في مكان آمن خارج الجهاز. يُستخدم مرة واحدة إذا نسي المدير رمزه، ولن يظهر مرة أخرى. لا يوجد باب خلفي آخر: من دونه يلزم حذف بيانات التطبيق.';

  @override
  String get teamRecoveryExplain => 'رمز استرداد جديد يلغي القديم.';

  @override
  String get teamRecoverySaved => 'حفظته';

  @override
  String get teamRecoveryTitle => 'رمز الاسترداد';

  @override
  String get teamRenewCode => 'رمز استرداد جديد';

  @override
  String get teamSettingsHelp =>
      'أدوار اختيارية برموز PIN، سجل من طبع ماذا ومتى، ومزامنة المكتبة والقوالب بين الأجهزة.';

  @override
  String get teamSettingsSection => 'المستخدمون والمزامنة';

  @override
  String get teamSignIn => 'دخول';

  @override
  String teamSignedInAs(String name, String role) {
    return '$name · $role';
  }

  @override
  String get teamSwitchTitle => 'تبديل المستخدم';

  @override
  String get teamUnknownUser => 'المستخدم غير موجود.';

  @override
  String get teamUsers => 'المستخدمون';

  @override
  String get teamUsersTitle => 'المستخدمون والصلاحيات';

  @override
  String get teamWhoIsUsing => 'من يستخدم التطبيق؟';

  @override
  String teamWrongPin(String left) {
    return 'رمز خاطئ. باقي $left محاولات.';
  }

  @override
  String get teamYou => 'أنت';

  @override
  String get fileErrTooLarge => 'الملف أكبر من الحجم المسموح.';

  @override
  String get fileErrDamaged => 'الملف تالف أو غير مكتمل. جرّب نسخة أخرى منه.';

  @override
  String get fileErrUnsupported => 'صيغة الملف غير مدعومة.';

  @override
  String get fileErrNoData => 'لم نجد بيانات في الملف.';

  @override
  String get fileErrTooManyColumns => 'عدد الأعمدة أكبر من المسموح (200).';

  @override
  String get fileErrNewer => 'الملف من إصدار أحدث من التطبيق. حدّث التطبيق أولاً.';

  @override
  String get fileErrChecksum => 'فشل التحقق من الملف: ربما تغيّر أو تلف أثناء النسخ.';

  @override
  String get crashTitle => 'تقارير الأعطال';

  @override
  String get crashIntro =>
      'عند حدوث خطأ غير متوقع يحفظ التطبيق تقريراً على هذا الجهاز فقط (آخر 20 تقريراً)، بعد حذف محتوى الملصقات والمسارات وعناوين IP. لا يُرسل شيء عبر الإنترنت؛ يمكنك حفظ تقرير في ملف أو نسخه لإرساله للدعم إن أردت.';

  @override
  String get crashNone => 'لا توجد تقارير أعطال.';

  @override
  String get crashSave => 'حفظ في ملف';

  @override
  String get crashCopy => 'نسخ للمشاركة';

  @override
  String get crashCopied => 'نُسخ التقرير. الصقه في رسالة للدعم.';

  @override
  String get crashClear => 'حذف كل التقارير';

  @override
  String get crashClearConfirm => 'حذف كل تقارير الأعطال من هذا الجهاز؟';

  @override
  String get crashEnabled => 'حفظ تقارير الأعطال محلياً';

  @override
  String get crashEnabledHelp => 'بلا إنترنت وبلا بيانات شخصية. أوقفه إن لم ترغب بذلك.';

  @override
  String crashOpen(String count) {
    return 'عرض التقارير ($count)';
  }

  @override
  String get diagnosticsSection => 'التشخيص';

  @override
  String get a11ySection => 'إمكانية الوصول';

  @override
  String get a11yHighContrast => 'تباين عالٍ';

  @override
  String get a11yHighContrastHelp => 'ألوان أقوى وحدود أوضح وخط أعرض.';

  @override
  String get a11yTextSize => 'حجم النص';

  @override
  String get a11yTextSystem => 'النظام';

  @override
  String get a11yTextHelp => '«النظام» يتبع حجم خط الجهاز حتى ‎200%‎.';

  @override
  String get a11yReaderHelp =>
      'الأزرار وعناصر الملصق وطابور الطباعة لها أسماء عربية لقارئ الشاشة (TalkBack وNarrator).';

  @override
  String get a11yPreview => 'معاينة: ملصق سعر 58×40';

  @override
  String semCanvas(String count) {
    return 'لوحة الملصق، $count عناصر';
  }

  @override
  String semElement(String kind, String content) {
    return '$kind: $content';
  }

  @override
  String get semElementSelected => 'محدد';

  @override
  String semQueueJob(String title, String status, String done, String total) {
    return 'مهمة طباعة $title، $status، $done من $total';
  }

  @override
  String get semElemText => 'نص';

  @override
  String get semElemBarcode => 'باركود';

  @override
  String get semElemQr => 'رمز QR';

  @override
  String get semElemImage => 'صورة';

  @override
  String get semElemShape => 'شكل';

  @override
  String get semElemLine => 'خط';

  @override
  String get semElemOther => 'عنصر';

  @override
  String get semCopiesLess => 'نسخة أقل';

  @override
  String get semCopiesMore => 'نسخة أكثر';
}
