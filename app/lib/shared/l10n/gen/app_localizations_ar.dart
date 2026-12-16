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
      'المرحلة 1 (النواة): المحرر والقوالب والحفظ. الطباعة الفعلية تأتي في المرحلة 2.';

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
}
