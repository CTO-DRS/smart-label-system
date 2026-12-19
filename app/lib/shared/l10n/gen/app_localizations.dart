import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar'), Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'نظام الملصقات الذكي'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get home;

  /// No description provided for @templates.
  ///
  /// In ar, this message translates to:
  /// **'القوالب'**
  String get templates;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @greeting.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً، ماذا نطبع اليوم؟'**
  String get greeting;

  /// No description provided for @quickActions.
  ///
  /// In ar, this message translates to:
  /// **'إجراءات سريعة'**
  String get quickActions;

  /// No description provided for @newBlankLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملصق فارغ'**
  String get newBlankLabel;

  /// No description provided for @fromTemplate.
  ///
  /// In ar, this message translates to:
  /// **'من قالب'**
  String get fromTemplate;

  /// No description provided for @importSlabel.
  ///
  /// In ar, this message translates to:
  /// **'استيراد ملف .slabel'**
  String get importSlabel;

  /// No description provided for @backupNow.
  ///
  /// In ar, this message translates to:
  /// **'نسخة احتياطية'**
  String get backupNow;

  /// No description provided for @recentDesigns.
  ///
  /// In ar, this message translates to:
  /// **'التصاميم الأخيرة'**
  String get recentDesigns;

  /// No description provided for @noDesignsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تصاميم بعد. ابدأ بملصق فارغ أو من قالب.'**
  String get noDesignsYet;

  /// No description provided for @featuredTemplates.
  ///
  /// In ar, this message translates to:
  /// **'قوالب مقترحة'**
  String get featuredTemplates;

  /// No description provided for @seeAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get seeAll;

  /// No description provided for @open.
  ///
  /// In ar, this message translates to:
  /// **'فتح'**
  String get open;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @rename.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تسمية'**
  String get rename;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In ar, this message translates to:
  /// **'موافق'**
  String get ok;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @create.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء'**
  String get create;

  /// No description provided for @undo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In ar, this message translates to:
  /// **'إعادة'**
  String get redo;

  /// No description provided for @deletedDesign.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف التصميم'**
  String get deletedDesign;

  /// No description provided for @newLabelTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملصق جديد'**
  String get newLabelTitle;

  /// No description provided for @labelName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الملصق'**
  String get labelName;

  /// No description provided for @widthMm.
  ///
  /// In ar, this message translates to:
  /// **'العرض (مم)'**
  String get widthMm;

  /// No description provided for @heightMm.
  ///
  /// In ar, this message translates to:
  /// **'الارتفاع (مم)'**
  String get heightMm;

  /// No description provided for @invalidSize.
  ///
  /// In ar, this message translates to:
  /// **'المقاس غير صالح (1–104 مم للعرض)'**
  String get invalidSize;

  /// No description provided for @untitled.
  ///
  /// In ar, this message translates to:
  /// **'ملصق بدون اسم'**
  String get untitled;

  /// No description provided for @allCategories.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allCategories;

  /// No description provided for @useTemplate.
  ///
  /// In ar, this message translates to:
  /// **'استخدام القالب'**
  String get useTemplate;

  /// No description provided for @editor.
  ///
  /// In ar, this message translates to:
  /// **'المحرر'**
  String get editor;

  /// No description provided for @addText.
  ///
  /// In ar, this message translates to:
  /// **'نص'**
  String get addText;

  /// No description provided for @addBarcode.
  ///
  /// In ar, this message translates to:
  /// **'باركود'**
  String get addBarcode;

  /// No description provided for @addQr.
  ///
  /// In ar, this message translates to:
  /// **'QR'**
  String get addQr;

  /// No description provided for @addRect.
  ///
  /// In ar, this message translates to:
  /// **'مستطيل'**
  String get addRect;

  /// No description provided for @addEllipse.
  ///
  /// In ar, this message translates to:
  /// **'دائرة'**
  String get addEllipse;

  /// No description provided for @addLine.
  ///
  /// In ar, this message translates to:
  /// **'خط'**
  String get addLine;

  /// No description provided for @newText.
  ///
  /// In ar, this message translates to:
  /// **'نص جديد'**
  String get newText;

  /// No description provided for @layers.
  ///
  /// In ar, this message translates to:
  /// **'الطبقات'**
  String get layers;

  /// No description provided for @inspector.
  ///
  /// In ar, this message translates to:
  /// **'الخصائص'**
  String get inspector;

  /// No description provided for @grid.
  ///
  /// In ar, this message translates to:
  /// **'الشبكة'**
  String get grid;

  /// No description provided for @snap.
  ///
  /// In ar, this message translates to:
  /// **'المحاذاة الذكية'**
  String get snap;

  /// No description provided for @zoomIn.
  ///
  /// In ar, this message translates to:
  /// **'تكبير'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In ar, this message translates to:
  /// **'تصغير'**
  String get zoomOut;

  /// No description provided for @zoomFit.
  ///
  /// In ar, this message translates to:
  /// **'ملاءمة'**
  String get zoomFit;

  /// No description provided for @alignLeft.
  ///
  /// In ar, this message translates to:
  /// **'محاذاة لليسار'**
  String get alignLeft;

  /// No description provided for @alignCenterH.
  ///
  /// In ar, this message translates to:
  /// **'توسيط أفقي'**
  String get alignCenterH;

  /// No description provided for @alignRight.
  ///
  /// In ar, this message translates to:
  /// **'محاذاة لليمين'**
  String get alignRight;

  /// No description provided for @alignTop.
  ///
  /// In ar, this message translates to:
  /// **'محاذاة للأعلى'**
  String get alignTop;

  /// No description provided for @alignCenterV.
  ///
  /// In ar, this message translates to:
  /// **'توسيط عمودي'**
  String get alignCenterV;

  /// No description provided for @alignBottom.
  ///
  /// In ar, this message translates to:
  /// **'محاذاة للأسفل'**
  String get alignBottom;

  /// No description provided for @distributeH.
  ///
  /// In ar, this message translates to:
  /// **'توزيع أفقي'**
  String get distributeH;

  /// No description provided for @distributeV.
  ///
  /// In ar, this message translates to:
  /// **'توزيع عمودي'**
  String get distributeV;

  /// No description provided for @bringToFront.
  ///
  /// In ar, this message translates to:
  /// **'إلى الأمام'**
  String get bringToFront;

  /// No description provided for @sendToBack.
  ///
  /// In ar, this message translates to:
  /// **'إلى الخلف'**
  String get sendToBack;

  /// No description provided for @bringForward.
  ///
  /// In ar, this message translates to:
  /// **'تقديم خطوة'**
  String get bringForward;

  /// No description provided for @sendBackward.
  ///
  /// In ar, this message translates to:
  /// **'تأخير خطوة'**
  String get sendBackward;

  /// No description provided for @group.
  ///
  /// In ar, this message translates to:
  /// **'تجميع'**
  String get group;

  /// No description provided for @ungroup.
  ///
  /// In ar, this message translates to:
  /// **'فك التجميع'**
  String get ungroup;

  /// No description provided for @lock.
  ///
  /// In ar, this message translates to:
  /// **'قفل'**
  String get lock;

  /// No description provided for @unlock.
  ///
  /// In ar, this message translates to:
  /// **'فتح القفل'**
  String get unlock;

  /// No description provided for @duplicate.
  ///
  /// In ar, this message translates to:
  /// **'تكرار'**
  String get duplicate;

  /// No description provided for @copy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get copy;

  /// No description provided for @paste.
  ///
  /// In ar, this message translates to:
  /// **'لصق'**
  String get paste;

  /// No description provided for @noSelection.
  ///
  /// In ar, this message translates to:
  /// **'اختر عنصراً لعرض خصائصه'**
  String get noSelection;

  /// No description provided for @multiSelection.
  ///
  /// In ar, this message translates to:
  /// **'{count} عناصر محددة'**
  String multiSelection(int count);

  /// No description provided for @labelSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الملصق'**
  String get labelSettings;

  /// No description provided for @positionSize.
  ///
  /// In ar, this message translates to:
  /// **'الموضع والحجم (مم)'**
  String get positionSize;

  /// No description provided for @rotation.
  ///
  /// In ar, this message translates to:
  /// **'الدوران (°)'**
  String get rotation;

  /// No description provided for @text.
  ///
  /// In ar, this message translates to:
  /// **'النص'**
  String get text;

  /// No description provided for @fontSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط (pt)'**
  String get fontSize;

  /// No description provided for @bold.
  ///
  /// In ar, this message translates to:
  /// **'عريض'**
  String get bold;

  /// No description provided for @italic.
  ///
  /// In ar, this message translates to:
  /// **'مائل'**
  String get italic;

  /// No description provided for @textAlign.
  ///
  /// In ar, this message translates to:
  /// **'المحاذاة'**
  String get textAlign;

  /// No description provided for @barcodeType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الباركود'**
  String get barcodeType;

  /// No description provided for @barcodeData.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الباركود'**
  String get barcodeData;

  /// No description provided for @showText.
  ///
  /// In ar, this message translates to:
  /// **'إظهار النص'**
  String get showText;

  /// No description provided for @qrData.
  ///
  /// In ar, this message translates to:
  /// **'محتوى QR'**
  String get qrData;

  /// No description provided for @strokeWidth.
  ///
  /// In ar, this message translates to:
  /// **'سمك الخط (مم)'**
  String get strokeWidth;

  /// No description provided for @fill.
  ///
  /// In ar, this message translates to:
  /// **'تعبئة'**
  String get fill;

  /// No description provided for @cornerRadius.
  ///
  /// In ar, this message translates to:
  /// **'نصف قطر الزاوية (مم)'**
  String get cornerRadius;

  /// No description provided for @dataBinding.
  ///
  /// In ar, this message translates to:
  /// **'ربط البيانات'**
  String get dataBinding;

  /// No description provided for @fieldName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الحقل'**
  String get fieldName;

  /// No description provided for @format.
  ///
  /// In ar, this message translates to:
  /// **'التنسيق'**
  String get format;

  /// No description provided for @invalidValue.
  ///
  /// In ar, this message translates to:
  /// **'قيمة غير صالحة'**
  String get invalidValue;

  /// No description provided for @invalidBarcode.
  ///
  /// In ar, this message translates to:
  /// **'بيانات غير صالحة لهذا النوع'**
  String get invalidBarcode;

  /// No description provided for @invalidFormat.
  ///
  /// In ar, this message translates to:
  /// **'صيغة تنسيق غير معروفة'**
  String get invalidFormat;

  /// No description provided for @saving.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الحفظ…'**
  String get saving;

  /// No description provided for @saved.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ'**
  String get saved;

  /// No description provided for @unsaved.
  ///
  /// In ar, this message translates to:
  /// **'تغييرات غير محفوظة'**
  String get unsaved;

  /// No description provided for @saveError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الحفظ'**
  String get saveError;

  /// No description provided for @exportSlabel.
  ///
  /// In ar, this message translates to:
  /// **'تصدير .slabel'**
  String get exportSlabel;

  /// No description provided for @exportedTo.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ في: {path}'**
  String exportedTo(String path);

  /// No description provided for @barcodePreviewNote.
  ///
  /// In ar, this message translates to:
  /// **'معاينة تقريبية — الرسم الفعلي للباركود في المرحلة 2'**
  String get barcodePreviewNote;

  /// No description provided for @designNotFound.
  ///
  /// In ar, this message translates to:
  /// **'التصميم غير موجود أو تالف'**
  String get designNotFound;

  /// No description provided for @appearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب النظام'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @backupRestore.
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطي والاستعادة'**
  String get backupRestore;

  /// No description provided for @exportBackup.
  ///
  /// In ar, this message translates to:
  /// **'تصدير نسخة احتياطية'**
  String get exportBackup;

  /// No description provided for @restoreBackup.
  ///
  /// In ar, this message translates to:
  /// **'استعادة نسخة احتياطية'**
  String get restoreBackup;

  /// No description provided for @noBackups.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نسخ احتياطية في مجلد التطبيق'**
  String get noBackups;

  /// No description provided for @restoreConfirm.
  ///
  /// In ar, this message translates to:
  /// **'ستُستبدل كل البيانات الحالية بمحتوى النسخة ({designs} تصميم). هل تريد المتابعة؟'**
  String restoreConfirm(int designs);

  /// No description provided for @restoreDone.
  ///
  /// In ar, this message translates to:
  /// **'تمت الاستعادة بنجاح'**
  String get restoreDone;

  /// No description provided for @operationFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشلت العملية: {error}'**
  String operationFailed(String error);

  /// No description provided for @backupFolder.
  ///
  /// In ar, this message translates to:
  /// **'مجلد الملفات: {path}'**
  String backupFolder(String path);

  /// No description provided for @about.
  ///
  /// In ar, this message translates to:
  /// **'حول'**
  String get about;

  /// No description provided for @aboutBody.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار 0.5.0 (تجريبي): تصميم الملصقات وطباعتها دون إنترنت على أي طابعة. لم تُجرَّب الطباعة على طابعات حقيقية بعد.'**
  String get aboutBody;

  /// No description provided for @chooseFile.
  ///
  /// In ar, this message translates to:
  /// **'اختر ملفاً'**
  String get chooseFile;

  /// No description provided for @noSlabelFiles.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ملفات .slabel في مجلد الاستيراد: {path}'**
  String noSlabelFiles(String path);

  /// No description provided for @importedDesign.
  ///
  /// In ar, this message translates to:
  /// **'تم استيراد التصميم'**
  String get importedDesign;

  /// No description provided for @elementsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} عنصر'**
  String elementsCount(int count);

  /// No description provided for @lockedElement.
  ///
  /// In ar, this message translates to:
  /// **'العنصر مقفل'**
  String get lockedElement;

  /// No description provided for @visible.
  ///
  /// In ar, this message translates to:
  /// **'ظاهر'**
  String get visible;

  /// No description provided for @deleteElement.
  ///
  /// In ar, this message translates to:
  /// **'حذف العنصر'**
  String get deleteElement;

  /// No description provided for @printers.
  ///
  /// In ar, this message translates to:
  /// **'الطابعات'**
  String get printers;

  /// No description provided for @printJobs.
  ///
  /// In ar, this message translates to:
  /// **'سجل الطباعة'**
  String get printJobs;

  /// No description provided for @addPrinter.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طابعة'**
  String get addPrinter;

  /// No description provided for @editPrinter.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الطابعة'**
  String get editPrinter;

  /// No description provided for @noPrinters.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طابعات بعد. أضف طابعة Zebra TLP 2844 لبدء الطباعة.'**
  String get noPrinters;

  /// No description provided for @printerName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get printerName;

  /// No description provided for @printerModel.
  ///
  /// In ar, this message translates to:
  /// **'الطراز'**
  String get printerModel;

  /// No description provided for @printerLanguage.
  ///
  /// In ar, this message translates to:
  /// **'لغة الأوامر'**
  String get printerLanguage;

  /// No description provided for @languageRaster.
  ///
  /// In ar, this message translates to:
  /// **'EPL2 صورة كاملة'**
  String get languageRaster;

  /// No description provided for @connection.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الاتصال'**
  String get connection;

  /// No description provided for @transportWinspool.
  ///
  /// In ar, this message translates to:
  /// **'طابعة ويندوز (RAW)'**
  String get transportWinspool;

  /// No description provided for @transportUsb.
  ///
  /// In ar, this message translates to:
  /// **'USB (أندرويد)'**
  String get transportUsb;

  /// No description provided for @transportTcp.
  ///
  /// In ar, this message translates to:
  /// **'شبكة (TCP 9100)'**
  String get transportTcp;

  /// No description provided for @transportSerial.
  ///
  /// In ar, this message translates to:
  /// **'منفذ تسلسلي (COM)'**
  String get transportSerial;

  /// No description provided for @windowsPrinter.
  ///
  /// In ar, this message translates to:
  /// **'اسم الطابعة في ويندوز'**
  String get windowsPrinter;

  /// No description provided for @findPrinters.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن الطابعات'**
  String get findPrinters;

  /// No description provided for @noneFound.
  ///
  /// In ar, this message translates to:
  /// **'لم يُعثر على شيء'**
  String get noneFound;

  /// No description provided for @host.
  ///
  /// In ar, this message translates to:
  /// **'عنوان IP أو اسم المضيف'**
  String get host;

  /// No description provided for @port.
  ///
  /// In ar, this message translates to:
  /// **'المنفذ'**
  String get port;

  /// No description provided for @comPort.
  ///
  /// In ar, this message translates to:
  /// **'المنفذ التسلسلي'**
  String get comPort;

  /// No description provided for @baudRate.
  ///
  /// In ar, this message translates to:
  /// **'سرعة المنفذ (Baud)'**
  String get baudRate;

  /// No description provided for @usbDevice.
  ///
  /// In ar, this message translates to:
  /// **'جهاز USB'**
  String get usbDevice;

  /// No description provided for @dpi.
  ///
  /// In ar, this message translates to:
  /// **'الدقة (dpi)'**
  String get dpi;

  /// No description provided for @maxWidthDots.
  ///
  /// In ar, this message translates to:
  /// **'عرض رأس الطباعة (نقطة)'**
  String get maxWidthDots;

  /// No description provided for @memoryKb.
  ///
  /// In ar, this message translates to:
  /// **'ذاكرة الصورة (KB)'**
  String get memoryKb;

  /// No description provided for @mediaProfile.
  ///
  /// In ar, this message translates to:
  /// **'خامة الملصق'**
  String get mediaProfile;

  /// No description provided for @labelWidthMm.
  ///
  /// In ar, this message translates to:
  /// **'عرض الملصق (مم)'**
  String get labelWidthMm;

  /// No description provided for @labelHeightMm.
  ///
  /// In ar, this message translates to:
  /// **'طول الملصق (مم)'**
  String get labelHeightMm;

  /// No description provided for @gapMm.
  ///
  /// In ar, this message translates to:
  /// **'الفجوة / العلامة (مم)'**
  String get gapMm;

  /// No description provided for @mediaType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الخامة'**
  String get mediaType;

  /// No description provided for @mediaGap.
  ///
  /// In ar, this message translates to:
  /// **'فجوة'**
  String get mediaGap;

  /// No description provided for @mediaBlackMark.
  ///
  /// In ar, this message translates to:
  /// **'علامة سوداء'**
  String get mediaBlackMark;

  /// No description provided for @mediaContinuous.
  ///
  /// In ar, this message translates to:
  /// **'مستمر'**
  String get mediaContinuous;

  /// No description provided for @speed.
  ///
  /// In ar, this message translates to:
  /// **'السرعة'**
  String get speed;

  /// No description provided for @density.
  ///
  /// In ar, this message translates to:
  /// **'درجة الغمق (0–15)'**
  String get density;

  /// No description provided for @direction.
  ///
  /// In ar, this message translates to:
  /// **'الاتجاه'**
  String get direction;

  /// No description provided for @directionTop.
  ///
  /// In ar, this message translates to:
  /// **'من الأعلى (ZT)'**
  String get directionTop;

  /// No description provided for @directionBottom.
  ///
  /// In ar, this message translates to:
  /// **'من الأسفل (ZB)'**
  String get directionBottom;

  /// No description provided for @offsetX.
  ///
  /// In ar, this message translates to:
  /// **'إزاحة أفقية (نقطة)'**
  String get offsetX;

  /// No description provided for @offsetY.
  ///
  /// In ar, this message translates to:
  /// **'إزاحة رأسية (نقطة)'**
  String get offsetY;

  /// No description provided for @setDefault.
  ///
  /// In ar, this message translates to:
  /// **'الطابعة الافتراضية'**
  String get setDefault;

  /// No description provided for @testPrint.
  ///
  /// In ar, this message translates to:
  /// **'طباعة اختبار'**
  String get testPrint;

  /// No description provided for @calibrate.
  ///
  /// In ar, this message translates to:
  /// **'معايرة (AutoSense)'**
  String get calibrate;

  /// No description provided for @configLabel.
  ///
  /// In ar, this message translates to:
  /// **'طباعة الإعدادات'**
  String get configLabel;

  /// No description provided for @print.
  ///
  /// In ar, this message translates to:
  /// **'طباعة'**
  String get print;

  /// No description provided for @printPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة الطباعة'**
  String get printPreview;

  /// No description provided for @copies.
  ///
  /// In ar, this message translates to:
  /// **'عدد النسخ'**
  String get copies;

  /// No description provided for @printMode.
  ///
  /// In ar, this message translates to:
  /// **'الوضع'**
  String get printMode;

  /// No description provided for @modeAuto.
  ///
  /// In ar, this message translates to:
  /// **'هجين (موصى به)'**
  String get modeAuto;

  /// No description provided for @modeFullRaster.
  ///
  /// In ar, this message translates to:
  /// **'صورة كاملة'**
  String get modeFullRaster;

  /// No description provided for @previewNote.
  ///
  /// In ar, this message translates to:
  /// **'النقاط السوداء هي ما يُرسل كصورة تماماً. العناصر المعلَّمة «أصلي» ترسمها الطابعة بخطوطها ومولّد الباركود الخاص بها وقد تختلف قليلاً.'**
  String get previewNote;

  /// No description provided for @hardwareWarning.
  ///
  /// In ar, this message translates to:
  /// **'لم تُختبر الطباعة على طابعة حقيقية بعد. افحص أول الملصقات بعناية.'**
  String get hardwareWarning;

  /// No description provided for @noPrinterSelected.
  ///
  /// In ar, this message translates to:
  /// **'أضف طابعة أولاً'**
  String get noPrinterSelected;

  /// No description provided for @reprint.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الطباعة'**
  String get reprint;

  /// No description provided for @noJobs.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام طباعة بعد.'**
  String get noJobs;

  /// No description provided for @statusDone.
  ///
  /// In ar, this message translates to:
  /// **'أُرسلت'**
  String get statusDone;

  /// No description provided for @statusFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشلت'**
  String get statusFailed;

  /// No description provided for @statusSending.
  ///
  /// In ar, this message translates to:
  /// **'قيد الإرسال'**
  String get statusSending;

  /// No description provided for @deletePrinter.
  ///
  /// In ar, this message translates to:
  /// **'حذف الطابعة'**
  String get deletePrinter;

  /// No description provided for @required.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get required;

  /// No description provided for @invalidNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم غير صالح'**
  String get invalidNumber;

  /// No description provided for @native.
  ///
  /// In ar, this message translates to:
  /// **'أصلي'**
  String get native;

  /// No description provided for @bitmap.
  ///
  /// In ar, this message translates to:
  /// **'صورة'**
  String get bitmap;

  /// No description provided for @sentBytes.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل {bytes} بايت. تحقّق من الملصق على الطابعة.'**
  String sentBytes(String bytes);

  /// No description provided for @printFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشلت الطباعة: {error}'**
  String printFailed(String error);

  /// No description provided for @planError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت الطباعة: {message}'**
  String planError(String message);

  /// No description provided for @pathLabel.
  ///
  /// In ar, this message translates to:
  /// **'المسار: {path}'**
  String pathLabel(String path);

  /// No description provided for @payloadInfo.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الصور {gw} بايت · ذاكرة الملصق {buf} من {mem} بايت'**
  String payloadInfo(String gw, String buf, String mem);

  /// No description provided for @data.
  ///
  /// In ar, this message translates to:
  /// **'البيانات'**
  String get data;

  /// No description provided for @createWhat.
  ///
  /// In ar, this message translates to:
  /// **'ماذا نصنع الآن؟'**
  String get createWhat;

  /// No description provided for @assistant.
  ///
  /// In ar, this message translates to:
  /// **'المساعد'**
  String get assistant;

  /// No description provided for @askAssistant.
  ///
  /// In ar, this message translates to:
  /// **'اطلب بالعربية'**
  String get askAssistant;

  /// No description provided for @heroTitle.
  ///
  /// In ar, this message translates to:
  /// **'ماذا نطبع اليوم؟'**
  String get heroTitle;

  /// No description provided for @heroSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'صمّم، اربط بياناتك، واطبع على طابعتك الحرارية في دقائق.'**
  String get heroSubtitle;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في التصاميم والقوالب…'**
  String get searchHint;

  /// No description provided for @lastDesign.
  ///
  /// In ar, this message translates to:
  /// **'آخر تصميم'**
  String get lastDesign;

  /// No description provided for @noLastDesign.
  ///
  /// In ar, this message translates to:
  /// **'ملصقك الأول بانتظارك'**
  String get noLastDesign;

  /// No description provided for @printLast.
  ///
  /// In ar, this message translates to:
  /// **'اطبع الأخير'**
  String get printLast;

  /// No description provided for @importData.
  ///
  /// In ar, this message translates to:
  /// **'استيراد بيانات'**
  String get importData;

  /// No description provided for @importDataSub.
  ///
  /// In ar, this message translates to:
  /// **'Excel · CSV · JSON'**
  String get importDataSub;

  /// No description provided for @newLabelSub.
  ///
  /// In ar, this message translates to:
  /// **'مقاس مخصص بالمليمتر'**
  String get newLabelSub;

  /// No description provided for @templatesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} قالباً جاهزاً'**
  String templatesCount(int count);

  /// No description provided for @printersCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} طابعة مُعدّة'**
  String printersCount(int count);

  /// No description provided for @printersNone.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طابعة بعد'**
  String get printersNone;

  /// No description provided for @printerUnverified.
  ///
  /// In ar, this message translates to:
  /// **'لم يُختبر الاتصال'**
  String get printerUnverified;

  /// No description provided for @noResults.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج لـ «{query}»'**
  String noResults(String query);

  /// No description provided for @dataSources.
  ///
  /// In ar, this message translates to:
  /// **'مصادر البيانات'**
  String get dataSources;

  /// No description provided for @importFile.
  ///
  /// In ar, this message translates to:
  /// **'استيراد ملف'**
  String get importFile;

  /// No description provided for @pasteData.
  ///
  /// In ar, this message translates to:
  /// **'لصق بيانات'**
  String get pasteData;

  /// No description provided for @pasteHint.
  ///
  /// In ar, this message translates to:
  /// **'الصق جدولاً منسوخاً من Excel أو نص CSV'**
  String get pasteHint;

  /// No description provided for @noDataSources.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات بعد. استورد ملف Excel أو CSV أو الصق جدولاً.'**
  String get noDataSources;

  /// No description provided for @importFolderHint.
  ///
  /// In ar, this message translates to:
  /// **'ضع ملفات ‎.xlsx‎ أو ‎.csv‎ أو ‎.json‎ في المجلد: {path}'**
  String importFolderHint(String path);

  /// No description provided for @noImportFiles.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ملفات في مجلد الاستيراد'**
  String get noImportFiles;

  /// No description provided for @rowsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} سجل'**
  String rowsCount(int count);

  /// No description provided for @columnsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} عمود'**
  String columnsCount(int count);

  /// No description provided for @invalidRows.
  ///
  /// In ar, this message translates to:
  /// **'{count} سجل به مشكلة'**
  String invalidRows(int count);

  /// No description provided for @sourceName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المصدر'**
  String get sourceName;

  /// No description provided for @deleteSource.
  ///
  /// In ar, this message translates to:
  /// **'حذف المصدر'**
  String get deleteSource;

  /// No description provided for @importedRows.
  ///
  /// In ar, this message translates to:
  /// **'تم استيراد {count} سجل'**
  String importedRows(int count);

  /// No description provided for @batchPrint.
  ///
  /// In ar, this message translates to:
  /// **'طباعة دفعة'**
  String get batchPrint;

  /// No description provided for @dataSource.
  ///
  /// In ar, this message translates to:
  /// **'مصدر البيانات'**
  String get dataSource;

  /// No description provided for @chooseDataSource.
  ///
  /// In ar, this message translates to:
  /// **'اختر مصدر بيانات'**
  String get chooseDataSource;

  /// No description provided for @fieldMapping.
  ///
  /// In ar, this message translates to:
  /// **'ربط الحقول بالأعمدة'**
  String get fieldMapping;

  /// No description provided for @unmapped.
  ///
  /// In ar, this message translates to:
  /// **'غير مربوط'**
  String get unmapped;

  /// No description provided for @copiesPerRecord.
  ///
  /// In ar, this message translates to:
  /// **'النسخ لكل سجل'**
  String get copiesPerRecord;

  /// No description provided for @copiesFromColumn.
  ///
  /// In ar, this message translates to:
  /// **'عدد النسخ من عمود'**
  String get copiesFromColumn;

  /// No description provided for @none.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء'**
  String get none;

  /// No description provided for @rangeFrom.
  ///
  /// In ar, this message translates to:
  /// **'من سجل'**
  String get rangeFrom;

  /// No description provided for @rangeTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى سجل'**
  String get rangeTo;

  /// No description provided for @recordOf.
  ///
  /// In ar, this message translates to:
  /// **'سجل {n} من {total}'**
  String recordOf(int n, int total);

  /// No description provided for @batchSummary.
  ///
  /// In ar, this message translates to:
  /// **'{records} سجل ← {labels} ملصق'**
  String batchSummary(int records, int labels);

  /// No description provided for @statusOk.
  ///
  /// In ar, this message translates to:
  /// **'صالحة'**
  String get statusOk;

  /// No description provided for @statusInvalid.
  ///
  /// In ar, this message translates to:
  /// **'بها مشاكل'**
  String get statusInvalid;

  /// No description provided for @statusSkipped.
  ///
  /// In ar, this message translates to:
  /// **'متخطاة'**
  String get statusSkipped;

  /// No description provided for @statusBlocked.
  ///
  /// In ar, this message translates to:
  /// **'مرفوضة'**
  String get statusBlocked;

  /// No description provided for @printLabels.
  ///
  /// In ar, this message translates to:
  /// **'اطبع {count} ملصق'**
  String printLabels(int count);

  /// No description provided for @jobsProgress.
  ///
  /// In ar, this message translates to:
  /// **'المهمة {n} من {total}'**
  String jobsProgress(int n, int total);

  /// No description provided for @batchDone.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت الطباعة: {count} ملصق'**
  String batchDone(int count);

  /// No description provided for @nextRecord.
  ///
  /// In ar, this message translates to:
  /// **'السجل التالي'**
  String get nextRecord;

  /// No description provided for @prevRecord.
  ///
  /// In ar, this message translates to:
  /// **'السجل السابق'**
  String get prevRecord;

  /// No description provided for @sampleData.
  ///
  /// In ar, this message translates to:
  /// **'بيانات تجريبية'**
  String get sampleData;

  /// No description provided for @assistantTitle.
  ///
  /// In ar, this message translates to:
  /// **'المساعد الذكي'**
  String get assistantTitle;

  /// No description provided for @assistantHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: اطبع 100 ملصق من ملف الإكسل بمقاس 50×25 فيه الاسم والسعر والباركود'**
  String get assistantHint;

  /// No description provided for @assistantOffline.
  ///
  /// In ar, this message translates to:
  /// **'يعمل دون إنترنت — لا يغادر طلبك جهازك'**
  String get assistantOffline;

  /// No description provided for @understood.
  ///
  /// In ar, this message translates to:
  /// **'فهمت طلبك هكذا'**
  String get understood;

  /// No description provided for @notUnderstood.
  ///
  /// In ar, this message translates to:
  /// **'لم أفهم الطلب بعد'**
  String get notUnderstood;

  /// No description provided for @runPlan.
  ///
  /// In ar, this message translates to:
  /// **'نفّذ الخطة'**
  String get runPlan;

  /// No description provided for @previewBeforePrint.
  ///
  /// In ar, this message translates to:
  /// **'لن تُطبع أي ملصقات قبل معاينتك وتأكيدك'**
  String get previewBeforePrint;

  /// No description provided for @reviewDesign.
  ///
  /// In ar, this message translates to:
  /// **'فحص التصميم'**
  String get reviewDesign;

  /// No description provided for @suggestions.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات المساعد'**
  String get suggestions;

  /// No description provided for @noSuggestions.
  ///
  /// In ar, this message translates to:
  /// **'لا ملاحظات — التصميم جاهز للطباعة'**
  String get noSuggestions;

  /// No description provided for @applyFix.
  ///
  /// In ar, this message translates to:
  /// **'إصلاح'**
  String get applyFix;

  /// No description provided for @applyAllFixes.
  ///
  /// In ar, this message translates to:
  /// **'إصلاح الكل'**
  String get applyAllFixes;

  /// No description provided for @insertField.
  ///
  /// In ar, this message translates to:
  /// **'إدراج حقل'**
  String get insertField;

  /// No description provided for @systemFields.
  ///
  /// In ar, this message translates to:
  /// **'حقول النظام'**
  String get systemFields;

  /// No description provided for @formatPresets.
  ///
  /// In ar, this message translates to:
  /// **'تنسيقات جاهزة'**
  String get formatPresets;

  /// No description provided for @previewValue.
  ///
  /// In ar, this message translates to:
  /// **'المعاينة'**
  String get previewValue;

  /// No description provided for @rulers.
  ///
  /// In ar, this message translates to:
  /// **'المساطر'**
  String get rulers;

  /// No description provided for @tools.
  ///
  /// In ar, this message translates to:
  /// **'الأدوات'**
  String get tools;

  /// No description provided for @properties.
  ///
  /// In ar, this message translates to:
  /// **'الخصائص'**
  String get properties;

  /// No description provided for @emptyTemplatesSearch.
  ///
  /// In ar, this message translates to:
  /// **'لا قوالب مطابقة'**
  String get emptyTemplatesSearch;

  /// No description provided for @createBlankSub.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من الصفر'**
  String get createBlankSub;

  /// No description provided for @mm.
  ///
  /// In ar, this message translates to:
  /// **'مم'**
  String get mm;

  /// No description provided for @labelsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} ملصق'**
  String labelsCount(int count);

  /// No description provided for @confidence.
  ///
  /// In ar, this message translates to:
  /// **'الفهم {pct}٪'**
  String confidence(int pct);

  /// No description provided for @assistantSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get assistantSend;

  /// No description provided for @assistantCreate.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ التصميم وافتحه'**
  String get assistantCreate;

  /// No description provided for @assistantExample1.
  ///
  /// In ar, this message translates to:
  /// **'اطبع 100 ملصق من ملف الإكسل بمقاس 50×25 فيه الاسم والسعر والباركود'**
  String get assistantExample1;

  /// No description provided for @assistantExample2.
  ///
  /// In ar, this message translates to:
  /// **'صمم ملصق 40 في 30 مم مع QR وتاريخ انتهاء هجري'**
  String get assistantExample2;

  /// No description provided for @assistantExample3.
  ///
  /// In ar, this message translates to:
  /// **'ملصق رف 58×40 فيه الاسم والسعر ورقم تسلسلي'**
  String get assistantExample3;

  /// No description provided for @unbind.
  ///
  /// In ar, this message translates to:
  /// **'فك الربط'**
  String get unbind;

  /// No description provided for @review.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة'**
  String get review;

  /// No description provided for @reviewCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} ملاحظة'**
  String reviewCount(int count);

  /// No description provided for @slabelFiles.
  ///
  /// In ar, this message translates to:
  /// **'ملفات التصميم (.slabel)'**
  String get slabelFiles;

  /// No description provided for @backupFiles.
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطية (.slbackup)'**
  String get backupFiles;

  /// No description provided for @dataFiles.
  ///
  /// In ar, this message translates to:
  /// **'ملفات البيانات (Excel / CSV / JSON)'**
  String get dataFiles;

  /// No description provided for @imageFiles.
  ///
  /// In ar, this message translates to:
  /// **'الصور (PNG / JPG)'**
  String get imageFiles;

  /// No description provided for @addImage.
  ///
  /// In ar, this message translates to:
  /// **'إدراج صورة'**
  String get addImage;

  /// No description provided for @insert.
  ///
  /// In ar, this message translates to:
  /// **'إدراج'**
  String get insert;

  /// No description provided for @imageOriginal.
  ///
  /// In ar, this message translates to:
  /// **'الأصل'**
  String get imageOriginal;

  /// No description provided for @imagePrinted.
  ///
  /// In ar, this message translates to:
  /// **'كما ستُطبع (203 نقطة/بوصة)'**
  String get imagePrinted;

  /// No description provided for @imageUnsupported.
  ///
  /// In ar, this message translates to:
  /// **'صيغة غير مدعومة: اختر صورة PNG أو JPG'**
  String get imageUnsupported;

  /// No description provided for @imageTooLarge.
  ///
  /// In ar, this message translates to:
  /// **'الصورة أكبر من 20 ميغابايت'**
  String get imageTooLarge;

  /// No description provided for @editText.
  ///
  /// In ar, this message translates to:
  /// **'تحرير النص'**
  String get editText;

  /// No description provided for @dragToReorder.
  ///
  /// In ar, this message translates to:
  /// **'اسحب لإعادة الترتيب'**
  String get dragToReorder;

  /// No description provided for @transportSystem.
  ///
  /// In ar, this message translates to:
  /// **'نظام الطباعة في الجهاز'**
  String get transportSystem;

  /// No description provided for @langTspl.
  ///
  /// In ar, this message translates to:
  /// **'TSPL / TSPL2 (TSC)'**
  String get langTspl;

  /// No description provided for @langEscpos.
  ///
  /// In ar, this message translates to:
  /// **'ESC/POS (نقطية)'**
  String get langEscpos;

  /// No description provided for @langCpcl.
  ///
  /// In ar, this message translates to:
  /// **'CPCL (نقطية)'**
  String get langCpcl;

  /// No description provided for @langSystemDriver.
  ///
  /// In ar, this message translates to:
  /// **'تعريف النظام (لأي طابعة)'**
  String get langSystemDriver;

  /// No description provided for @systemDriverNote.
  ///
  /// In ar, this message translates to:
  /// **'يرسل صورة الملصق عبر تعريف الطابعة المثبّت في النظام. أبطأ قليلاً لكنه يعمل مع أي طابعة لها تعريف.'**
  String get systemDriverNote;

  /// No description provided for @scanTitle.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن الطابعات'**
  String get scanTitle;

  /// No description provided for @scanHint.
  ///
  /// In ar, this message translates to:
  /// **'نفحص طابعات ويندوز المثبتة وأجهزة USB ونقترح لغة الأوامر لكل طابعة. يمكنك تغيير الاقتراح دائماً.'**
  String get scanHint;

  /// No description provided for @rescan.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الفحص'**
  String get rescan;

  /// No description provided for @scanNoneFound.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد طابعات. أضف طابعة شبكة بعنوان IP، أو أعد الفحص بعد توصيل الطابعة.'**
  String get scanNoneFound;

  /// No description provided for @sourceWindows.
  ///
  /// In ar, this message translates to:
  /// **'طابعة ويندوز'**
  String get sourceWindows;

  /// No description provided for @sourceUsb.
  ///
  /// In ar, this message translates to:
  /// **'USB'**
  String get sourceUsb;

  /// No description provided for @sourceNetwork.
  ///
  /// In ar, this message translates to:
  /// **'شبكة'**
  String get sourceNetwork;

  /// No description provided for @suggestedLanguage.
  ///
  /// In ar, this message translates to:
  /// **'مقترح: {lang}'**
  String suggestedLanguage(String lang);

  /// No description provided for @confidenceHigh.
  ///
  /// In ar, this message translates to:
  /// **'ثقة عالية'**
  String get confidenceHigh;

  /// No description provided for @confidenceMedium.
  ///
  /// In ar, this message translates to:
  /// **'ثقة متوسطة'**
  String get confidenceMedium;

  /// No description provided for @confidenceLow.
  ///
  /// In ar, this message translates to:
  /// **'ثقة منخفضة'**
  String get confidenceLow;

  /// No description provided for @manualIpTitle.
  ///
  /// In ar, this message translates to:
  /// **'طابعة شبكة (IP)'**
  String get manualIpTitle;

  /// No description provided for @manualIpHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 192.168.1.50'**
  String get manualIpHint;

  /// No description provided for @continueAction.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueAction;

  /// No description provided for @configureTitle.
  ///
  /// In ar, this message translates to:
  /// **'اضبط الطابعة'**
  String get configureTitle;

  /// No description provided for @modelPreset.
  ///
  /// In ar, this message translates to:
  /// **'طراز جاهز'**
  String get modelPreset;

  /// No description provided for @stockPreset.
  ///
  /// In ar, this message translates to:
  /// **'مقاس الملصق'**
  String get stockPreset;

  /// No description provided for @customValue.
  ///
  /// In ar, this message translates to:
  /// **'مخصص'**
  String get customValue;

  /// No description provided for @saveStock.
  ///
  /// In ar, this message translates to:
  /// **'حفظ المقاس في مكتبتي'**
  String get saveStock;

  /// No description provided for @deleteStock.
  ///
  /// In ar, this message translates to:
  /// **'حذف المقاس'**
  String get deleteStock;

  /// No description provided for @stockSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ المقاس'**
  String get stockSaved;

  /// No description provided for @testAndConfirm.
  ///
  /// In ar, this message translates to:
  /// **'اختبار وتأكيد'**
  String get testAndConfirm;

  /// No description provided for @saveWithoutTest.
  ///
  /// In ar, this message translates to:
  /// **'حفظ بدون اختبار'**
  String get saveWithoutTest;

  /// No description provided for @didItPrint.
  ///
  /// In ar, this message translates to:
  /// **'هل طُبع ملصق الاختبار بشكل صحيح؟'**
  String get didItPrint;

  /// No description provided for @didItPrintHint.
  ///
  /// In ar, this message translates to:
  /// **'تحقّق: الإطار كامل داخل الملصق، مسطرة المليمتر صحيحة، النص العربي واضح، والباركود والـQR مقروءان.'**
  String get didItPrintHint;

  /// No description provided for @printedYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، اعتمد الإعداد'**
  String get printedYes;

  /// No description provided for @printedNo.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get printedNo;

  /// No description provided for @notPrintedTips.
  ///
  /// In ar, this message translates to:
  /// **'جرّب لغة أخرى، أو «تعريف النظام» الذي يعمل مع أي طابعة لها تعريف، أو غيّر الدقة أو المقاس ثم اختبر مجدداً.'**
  String get notPrintedTips;

  /// No description provided for @printerVerified.
  ///
  /// In ar, this message translates to:
  /// **'مُعتمدة'**
  String get printerVerified;

  /// No description provided for @testLabelSent.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل ملصق الاختبار'**
  String get testLabelSent;

  /// No description provided for @manualSetup.
  ///
  /// In ar, this message translates to:
  /// **'إعداد يدوي متقدم'**
  String get manualSetup;

  /// No description provided for @smartCreate.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء ذكي'**
  String get smartCreate;

  /// No description provided for @smartCreateHint.
  ///
  /// In ar, this message translates to:
  /// **'أجب عن أسئلة قصيرة ونصمّم لك'**
  String get smartCreateHint;

  /// No description provided for @wizardNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get wizardNext;

  /// No description provided for @wizardBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get wizardBack;

  /// No description provided for @wizardSkip.
  ///
  /// In ar, this message translates to:
  /// **'تخطَّ'**
  String get wizardSkip;

  /// No description provided for @wizardFinish.
  ///
  /// In ar, this message translates to:
  /// **'اعرض التصميمات'**
  String get wizardFinish;

  /// No description provided for @wizardStep.
  ///
  /// In ar, this message translates to:
  /// **'سؤال {n} من {total}'**
  String wizardStep(int n, int total);

  /// No description provided for @wizardPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة مباشرة'**
  String get wizardPreview;

  /// No description provided for @wizardPickVariant.
  ///
  /// In ar, this message translates to:
  /// **'اختر التصميم المناسب'**
  String get wizardPickVariant;

  /// No description provided for @wizardScore.
  ///
  /// In ar, this message translates to:
  /// **'الملاءمة {score}٪'**
  String wizardScore(int score);

  /// No description provided for @wizardBest.
  ///
  /// In ar, this message translates to:
  /// **'الأفضل'**
  String get wizardBest;

  /// No description provided for @openInEditor.
  ///
  /// In ar, this message translates to:
  /// **'افتح في المحرر'**
  String get openInEditor;

  /// No description provided for @printNow.
  ///
  /// In ar, this message translates to:
  /// **'اطبع الآن'**
  String get printNow;

  /// No description provided for @saveAsTemplate.
  ///
  /// In ar, this message translates to:
  /// **'احفظ كقالب'**
  String get saveAsTemplate;

  /// No description provided for @templateSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ في «قوالبي»'**
  String get templateSaved;

  /// No description provided for @myTemplates.
  ///
  /// In ar, this message translates to:
  /// **'قوالبي'**
  String get myTemplates;

  /// No description provided for @myTemplatesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قوالب بعد. احفظ أي تصميم كقالب من «إنشاء ذكي».'**
  String get myTemplatesEmpty;

  /// No description provided for @textAnswerHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب هنا'**
  String get textAnswerHint;

  /// No description provided for @priceAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get priceAmount;

  /// No description provided for @barcodeValue.
  ///
  /// In ar, this message translates to:
  /// **'رقم الباركود'**
  String get barcodeValue;

  /// No description provided for @generateStoreCode.
  ///
  /// In ar, this message translates to:
  /// **'ولّد رقماً للمتجر'**
  String get generateStoreCode;

  /// No description provided for @barcodeFixTo.
  ///
  /// In ar, this message translates to:
  /// **'صحّح إلى {code}'**
  String barcodeFixTo(String code);

  /// No description provided for @barcodeLooksGood.
  ///
  /// In ar, this message translates to:
  /// **'الرقم صحيح'**
  String get barcodeLooksGood;

  /// No description provided for @dateValue.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ (سنة-شهر-يوم)'**
  String get dateValue;

  /// No description provided for @calendarGregorian.
  ///
  /// In ar, this message translates to:
  /// **'ميلادي'**
  String get calendarGregorian;

  /// No description provided for @calendarHijri.
  ///
  /// In ar, this message translates to:
  /// **'هجري'**
  String get calendarHijri;

  /// No description provided for @sizeWidthMm.
  ///
  /// In ar, this message translates to:
  /// **'العرض (مم)'**
  String get sizeWidthMm;

  /// No description provided for @sizeHeightMm.
  ///
  /// In ar, this message translates to:
  /// **'الارتفاع (مم)'**
  String get sizeHeightMm;

  /// No description provided for @nextStepTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة التالية'**
  String get nextStepTitle;

  /// No description provided for @checklistTitle.
  ///
  /// In ar, this message translates to:
  /// **'أول ملصق في 3 خطوات'**
  String get checklistTitle;

  /// No description provided for @checklistProgress.
  ///
  /// In ar, this message translates to:
  /// **'{done} من 3'**
  String checklistProgress(int done);

  /// No description provided for @tourDone.
  ///
  /// In ar, this message translates to:
  /// **'فهمت'**
  String get tourDone;

  /// No description provided for @dismissTip.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء'**
  String get dismissTip;

  /// No description provided for @coachShowMe.
  ///
  /// In ar, this message translates to:
  /// **'أرني'**
  String get coachShowMe;

  /// No description provided for @coachDoIt.
  ///
  /// In ar, this message translates to:
  /// **'نفّذها عني'**
  String get coachDoIt;

  /// No description provided for @coachNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get coachNext;

  /// No description provided for @help.
  ///
  /// In ar, this message translates to:
  /// **'مساعدة'**
  String get help;

  /// No description provided for @helpCenter.
  ///
  /// In ar, this message translates to:
  /// **'مركز المساعدة'**
  String get helpCenter;

  /// No description provided for @helpSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في المساعدة…'**
  String get helpSearchHint;

  /// No description provided for @helpNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج. جرّب كلمة أخرى.'**
  String get helpNoResults;

  /// No description provided for @guidanceSection.
  ///
  /// In ar, this message translates to:
  /// **'الإرشاد'**
  String get guidanceSection;

  /// No description provided for @modeBeginner.
  ///
  /// In ar, this message translates to:
  /// **'مبتدئ'**
  String get modeBeginner;

  /// No description provided for @modeExpert.
  ///
  /// In ar, this message translates to:
  /// **'خبير'**
  String get modeExpert;

  /// No description provided for @modeHint.
  ///
  /// In ar, this message translates to:
  /// **'الخبير يخفي التلميحات التعليمية ويبقي التحذيرات المهمة.'**
  String get modeHint;

  /// No description provided for @resetTips.
  ///
  /// In ar, this message translates to:
  /// **'إعادة ضبط التلميحات'**
  String get resetTips;

  /// No description provided for @tipsResetDone.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر التلميحات من جديد'**
  String get tipsResetDone;

  /// No description provided for @noPrinterForPrint.
  ///
  /// In ar, this message translates to:
  /// **'أضف طابعة أولاً للطباعة'**
  String get noPrinterForPrint;

  /// No description provided for @paletteTitle.
  ///
  /// In ar, this message translates to:
  /// **'بحث الأوامر'**
  String get paletteTitle;

  /// No description provided for @paletteHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب أمراً أو صفحة أو اسم ملف… (Ctrl+K)'**
  String get paletteHint;

  /// No description provided for @paletteEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج. جرّب كلمة أخرى.'**
  String get paletteEmpty;

  /// No description provided for @paletteActions.
  ///
  /// In ar, this message translates to:
  /// **'أوامر'**
  String get paletteActions;

  /// No description provided for @paletteGoTo.
  ///
  /// In ar, this message translates to:
  /// **'اذهب إلى'**
  String get paletteGoTo;

  /// No description provided for @paletteRecentFile.
  ///
  /// In ar, this message translates to:
  /// **'ملف حديث'**
  String get paletteRecentFile;

  /// No description provided for @paletteDesign.
  ///
  /// In ar, this message translates to:
  /// **'تصميم'**
  String get paletteDesign;

  /// No description provided for @newLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملصق جديد'**
  String get newLabel;

  /// No description provided for @openFile.
  ///
  /// In ar, this message translates to:
  /// **'افتح ملفاً'**
  String get openFile;

  /// No description provided for @printLastNone.
  ///
  /// In ar, this message translates to:
  /// **'لم تطبع أي ملصق بعد.'**
  String get printLastNone;

  /// No description provided for @productLibrary.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة المنتجات'**
  String get productLibrary;

  /// No description provided for @addPrinterAction.
  ///
  /// In ar, this message translates to:
  /// **'أضف طابعة'**
  String get addPrinterAction;

  /// No description provided for @importDataAction.
  ///
  /// In ar, this message translates to:
  /// **'استورد بيانات'**
  String get importDataAction;

  /// No description provided for @savedNow.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ'**
  String get savedNow;

  /// No description provided for @recentFiles.
  ///
  /// In ar, this message translates to:
  /// **'ملفات حديثة'**
  String get recentFiles;

  /// No description provided for @recentFileMissing.
  ///
  /// In ar, this message translates to:
  /// **'الملف لم يعد موجوداً: {name}'**
  String recentFileMissing(String name);

  /// No description provided for @dropHere.
  ///
  /// In ar, this message translates to:
  /// **'أفلت الملف هنا'**
  String get dropHere;

  /// No description provided for @dropUnsupported.
  ///
  /// In ar, this message translates to:
  /// **'نوع الملف غير مدعوم: {name}'**
  String dropUnsupported(String name);

  /// No description provided for @dropImageNeedsEditor.
  ///
  /// In ar, this message translates to:
  /// **'افتح تصميماً ثم أفلت الصورة عليه.'**
  String get dropImageNeedsEditor;

  /// No description provided for @dataImportedNamed.
  ///
  /// In ar, this message translates to:
  /// **'استُورد «{name}»'**
  String dataImportedNamed(String name);

  /// No description provided for @imageAdded.
  ///
  /// In ar, this message translates to:
  /// **'أضيفت الصورة'**
  String get imageAdded;

  /// No description provided for @deletedLayer.
  ///
  /// In ar, this message translates to:
  /// **'حُذف العنصر'**
  String get deletedLayer;

  /// No description provided for @deletedLayers.
  ///
  /// In ar, this message translates to:
  /// **'حُذفت {n} عناصر'**
  String deletedLayers(int n);

  /// No description provided for @deletedPrinter.
  ///
  /// In ar, this message translates to:
  /// **'حُذفت الطابعة «{name}»'**
  String deletedPrinter(String name);

  /// No description provided for @deletedProduct.
  ///
  /// In ar, this message translates to:
  /// **'حُذف المنتج «{name}»'**
  String deletedProduct(String name);

  /// No description provided for @deletedProducts.
  ///
  /// In ar, this message translates to:
  /// **'حُذف {n} منتجات'**
  String deletedProducts(int n);

  /// No description provided for @recoveryTitle.
  ///
  /// In ar, this message translates to:
  /// **'استعادة آخر تعديل غير محفوظ؟'**
  String get recoveryTitle;

  /// No description provided for @recoveryBody.
  ///
  /// In ar, this message translates to:
  /// **'أُغلق التطبيق قبل حفظ تعديلاتك على «{name}» ({time}).'**
  String recoveryBody(String name, String time);

  /// No description provided for @recoveryRestore.
  ///
  /// In ar, this message translates to:
  /// **'استعد التعديل'**
  String get recoveryRestore;

  /// No description provided for @recoveryDiscard.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل'**
  String get recoveryDiscard;

  /// No description provided for @recoveryDone.
  ///
  /// In ar, this message translates to:
  /// **'استُعيد آخر تعديل'**
  String get recoveryDone;

  /// No description provided for @units.
  ///
  /// In ar, this message translates to:
  /// **'وحدة القياس'**
  String get units;

  /// No description provided for @unitsMm.
  ///
  /// In ar, this message translates to:
  /// **'مليمتر'**
  String get unitsMm;

  /// No description provided for @unitsInch.
  ///
  /// In ar, this message translates to:
  /// **'إنش'**
  String get unitsInch;

  /// No description provided for @scanSection.
  ///
  /// In ar, this message translates to:
  /// **'الماسح والمنتجات'**
  String get scanSection;

  /// No description provided for @offLookup.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن اسم المنتج في Open Food Facts'**
  String get offLookup;

  /// No description provided for @offPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'عند التفعيل يُرسل رقم الباركود فقط (دون أي بيانات أخرى) إلى خادم Open Food Facts العام عبر الإنترنت لجلب اسم المنتج. معطّل افتراضياً، والتطبيق يعمل كاملاً دونه.'**
  String get offPrivacy;

  /// No description provided for @offFound.
  ///
  /// In ar, this message translates to:
  /// **'من Open Food Facts: {name}'**
  String offFound(String name);

  /// No description provided for @offNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم يُعثر على المنتج في Open Food Facts'**
  String get offNotFound;

  /// No description provided for @offFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بـ Open Food Facts'**
  String get offFailed;

  /// No description provided for @scanBarcode.
  ///
  /// In ar, this message translates to:
  /// **'امسح الباركود بالكاميرا'**
  String get scanBarcode;

  /// No description provided for @scanManual.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرقم يدوياً'**
  String get scanManual;

  /// No description provided for @scanTorch.
  ///
  /// In ar, this message translates to:
  /// **'الإضاءة'**
  String get scanTorch;

  /// No description provided for @scanNoCamera.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد كاميرا أو لم يُسمح بها. أدخل الرقم يدوياً.'**
  String get scanNoCamera;

  /// No description provided for @scanFoundInLibrary.
  ///
  /// In ar, this message translates to:
  /// **'وُجد في المكتبة: {name}'**
  String scanFoundInLibrary(String name);

  /// No description provided for @libraryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد منتجات بعد. أضف منتجاً أو استورد ملف Excel/CSV.'**
  String get libraryEmpty;

  /// No description provided for @librarySearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الباركود أو الرمز'**
  String get librarySearch;

  /// No description provided for @addProduct.
  ///
  /// In ar, this message translates to:
  /// **'أضف منتجاً'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In ar, this message translates to:
  /// **'عدّل المنتج'**
  String get editProduct;

  /// No description provided for @importProducts.
  ///
  /// In ar, this message translates to:
  /// **'استورد منتجات'**
  String get importProducts;

  /// No description provided for @exportProducts.
  ///
  /// In ar, this message translates to:
  /// **'صدّر CSV'**
  String get exportProducts;

  /// No description provided for @productsImported.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف {n} منتجاً'**
  String productsImported(int n);

  /// No description provided for @productsImportedSkipped.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف {n} منتجاً، وتُرك {bad} صفاً به أخطاء'**
  String productsImportedSkipped(int n, int bad);

  /// No description provided for @productsExported.
  ///
  /// In ar, this message translates to:
  /// **'صُدّرت المنتجات إلى {path}'**
  String productsExported(String path);

  /// No description provided for @selectedCount.
  ///
  /// In ar, this message translates to:
  /// **'{n} محدد'**
  String selectedCount(int n);

  /// No description provided for @batchFromProducts.
  ///
  /// In ar, this message translates to:
  /// **'اطبع المحدد'**
  String get batchFromProducts;

  /// No description provided for @pickDesignForBatch.
  ///
  /// In ar, this message translates to:
  /// **'اختر تصميم الملصق للطباعة'**
  String get pickDesignForBatch;

  /// No description provided for @pickProduct.
  ///
  /// In ar, this message translates to:
  /// **'اختر من المكتبة'**
  String get pickProduct;

  /// No description provided for @fillFromProduct.
  ///
  /// In ar, this message translates to:
  /// **'املأ من منتج'**
  String get fillFromProduct;

  /// No description provided for @filledFromProduct.
  ///
  /// In ar, this message translates to:
  /// **'مُلئ من «{name}»'**
  String filledFromProduct(String name);

  /// No description provided for @nothingToFill.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حقول تطابق المنتج (اسم، سعر، باركود…)'**
  String get nothingToFill;

  /// No description provided for @productName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المنتج'**
  String get productName;

  /// No description provided for @productSku.
  ///
  /// In ar, this message translates to:
  /// **'الرمز (SKU)'**
  String get productSku;

  /// No description provided for @productBarcode.
  ///
  /// In ar, this message translates to:
  /// **'الباركود'**
  String get productBarcode;

  /// No description provided for @productPrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get productPrice;

  /// No description provided for @productCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get productCurrency;

  /// No description provided for @productUnit.
  ///
  /// In ar, this message translates to:
  /// **'الوحدة'**
  String get productUnit;

  /// No description provided for @productExpiryDays.
  ///
  /// In ar, this message translates to:
  /// **'الصلاحية (بالأيام)'**
  String get productExpiryDays;

  /// No description provided for @productNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get productNotes;

  /// No description provided for @productImage.
  ///
  /// In ar, this message translates to:
  /// **'صورة'**
  String get productImage;

  /// No description provided for @productDuplicateBarcode.
  ///
  /// In ar, this message translates to:
  /// **'هذا الباركود مستخدم لمنتج آخر: {name}'**
  String productDuplicateBarcode(String name);

  /// No description provided for @vRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get vRequired;

  /// No description provided for @vNumber.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقماً صحيحاً، مثل 12.50'**
  String get vNumber;

  /// No description provided for @vPositive.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون الرقم أكبر من صفر'**
  String get vPositive;

  /// No description provided for @vWholeDays.
  ///
  /// In ar, this message translates to:
  /// **'اكتب عدد أيام صحيحاً بين 0 و 3650'**
  String get vWholeDays;

  /// No description provided for @vCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة ثلاثة أحرف إنجليزية، مثل SAR'**
  String get vCurrency;

  /// No description provided for @vBarcodeDigits.
  ///
  /// In ar, this message translates to:
  /// **'الباركود يحتوي رموزاً غير مسموحة'**
  String get vBarcodeDigits;

  /// No description provided for @vBarcodeCheck.
  ///
  /// In ar, this message translates to:
  /// **'رقم التحقق الأخير غير صحيح — راجع الرقم'**
  String get vBarcodeCheck;

  /// No description provided for @vTooLong.
  ///
  /// In ar, this message translates to:
  /// **'النص أطول من المسموح'**
  String get vTooLong;

  /// No description provided for @vRange.
  ///
  /// In ar, this message translates to:
  /// **'القيمة بين {min} و {max}'**
  String vRange(String min, String max);

  /// No description provided for @vIp.
  ///
  /// In ar, this message translates to:
  /// **'اكتب عنوان IP صحيحاً، مثل 192.168.1.50'**
  String get vIp;

  /// No description provided for @requiredField.
  ///
  /// In ar, this message translates to:
  /// **'حقل مطلوب'**
  String get requiredField;

  /// No description provided for @requiredFieldHint.
  ///
  /// In ar, this message translates to:
  /// **'لن تُطبع الملصقات وهذا الحقل فارغ'**
  String get requiredFieldHint;

  /// No description provided for @requiredEmptyBlock.
  ///
  /// In ar, this message translates to:
  /// **'أكمل الحقول المطلوبة قبل الطباعة: {names}'**
  String requiredEmptyBlock(String names);

  /// No description provided for @requiredEmptyBatch.
  ///
  /// In ar, this message translates to:
  /// **'{n} سجلات ينقصها حقل مطلوب ({names}). أكملها ثم اطبع.'**
  String requiredEmptyBatch(int n, String names);

  /// No description provided for @shortcutsHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختصارات لوحة المفاتيح'**
  String get shortcutsHelp;

  /// No description provided for @camScanTitle.
  ///
  /// In ar, this message translates to:
  /// **'وجّه الكاميرا نحو الباركود'**
  String get camScanTitle;

  /// No description provided for @camScanHint.
  ///
  /// In ar, this message translates to:
  /// **'ضع الباركود داخل الإطار، يُقرأ تلقائياً'**
  String get camScanHint;

  /// No description provided for @printLastLabel.
  ///
  /// In ar, this message translates to:
  /// **'اطبع آخر ملصق'**
  String get printLastLabel;

  /// No description provided for @librarySub.
  ///
  /// In ar, this message translates to:
  /// **'أسعار وباركود جاهزة'**
  String get librarySub;

  /// No description provided for @paletteSub.
  ///
  /// In ar, this message translates to:
  /// **'Ctrl+K — ابحث عن أي أمر'**
  String get paletteSub;

  /// No description provided for @lastPrinted.
  ///
  /// In ar, this message translates to:
  /// **'آخر ما طُبع'**
  String get lastPrinted;

  /// No description provided for @lanPrintViaPc.
  ///
  /// In ar, this message translates to:
  /// **'اطبع عبر الحاسوب'**
  String get lanPrintViaPc;

  /// No description provided for @lanConnectTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاتصال بالحاسوب'**
  String get lanConnectTitle;

  /// No description provided for @lanConnectHint.
  ///
  /// In ar, this message translates to:
  /// **'على الحاسوب افتح الإعدادات ← مضيف طباعة وشغّله، ثم امسح الرمز أو اكتب العنوان والرمز السري. يجب أن يكون الجهازان على نفس الشبكة.'**
  String get lanConnectHint;

  /// No description provided for @lanScanQr.
  ///
  /// In ar, this message translates to:
  /// **'امسح رمز QR من الحاسوب'**
  String get lanScanQr;

  /// No description provided for @lanHostAddress.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الحاسوب (IP)'**
  String get lanHostAddress;

  /// No description provided for @lanPort.
  ///
  /// In ar, this message translates to:
  /// **'المنفذ'**
  String get lanPort;

  /// No description provided for @lanPin.
  ///
  /// In ar, this message translates to:
  /// **'الرمز السري (٦ أرقام)'**
  String get lanPin;

  /// No description provided for @lanConnect.
  ///
  /// In ar, this message translates to:
  /// **'اتصل'**
  String get lanConnect;

  /// No description provided for @lanBadAddress.
  ///
  /// In ar, this message translates to:
  /// **'اكتب عنوان شبكة محلية صحيحاً (مثل 192.168.1.20) ورمزاً من ٦ أرقام.'**
  String get lanBadAddress;

  /// No description provided for @lanConnectedTo.
  ///
  /// In ar, this message translates to:
  /// **'متصل بـ {name}'**
  String lanConnectedTo(String name);

  /// No description provided for @lanDisconnect.
  ///
  /// In ar, this message translates to:
  /// **'قطع الاتصال'**
  String get lanDisconnect;

  /// No description provided for @lanChoosePrinter.
  ///
  /// In ar, this message translates to:
  /// **'اختر طابعة من طابعات الحاسوب'**
  String get lanChoosePrinter;

  /// No description provided for @lanNoPrinters.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طابعات على الحاسوب. أضف طابعة هناك أولاً.'**
  String get lanNoPrinters;

  /// No description provided for @lanSend.
  ///
  /// In ar, this message translates to:
  /// **'اطبع على الحاسوب'**
  String get lanSend;

  /// No description provided for @lanSent.
  ///
  /// In ar, this message translates to:
  /// **'أُرسلت {copies} نسخة إلى {printer}'**
  String lanSent(String copies, String printer);

  /// No description provided for @lanBadQr.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرمز ليس رمز مضيف طباعة.'**
  String get lanBadQr;

  /// No description provided for @lanErrBadPin.
  ///
  /// In ar, this message translates to:
  /// **'الرمز السري غير صحيح.'**
  String get lanErrBadPin;

  /// No description provided for @lanErrLocked.
  ///
  /// In ar, this message translates to:
  /// **'محاولات خاطئة كثيرة. انتظر ٥ دقائق ثم حاول.'**
  String get lanErrLocked;

  /// No description provided for @lanErrRateLimited.
  ///
  /// In ar, this message translates to:
  /// **'طلبات كثيرة. انتظر دقيقة.'**
  String get lanErrRateLimited;

  /// No description provided for @lanErrUnreachable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الوصول إلى الحاسوب. تأكد أن الجهازين على نفس الشبكة وأن مضيف الطباعة مفعّل.'**
  String get lanErrUnreachable;

  /// No description provided for @lanErrUnauthorized.
  ///
  /// In ar, this message translates to:
  /// **'أُلغيت الثقة بهذا الهاتف أو انتهى الاقتران. أدخل الرمز السري من جديد.'**
  String get lanErrUnauthorized;

  /// No description provided for @lanErrTooWide.
  ///
  /// In ar, this message translates to:
  /// **'الملصق أعرض من رأس هذه الطابعة.'**
  String get lanErrTooWide;

  /// No description provided for @lanErrPrint.
  ///
  /// In ar, this message translates to:
  /// **'فشلت الطباعة على الحاسوب: {detail}'**
  String lanErrPrint(String detail);

  /// No description provided for @lanErrOther.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في الاتصال ({code})'**
  String lanErrOther(String code);

  /// No description provided for @lanHostSection.
  ///
  /// In ar, this message translates to:
  /// **'مضيف طباعة'**
  String get lanHostSection;

  /// No description provided for @lanHostSwitch.
  ///
  /// In ar, this message translates to:
  /// **'شارك طابعات هذا الحاسوب مع الهواتف على نفس الشبكة'**
  String get lanHostSwitch;

  /// No description provided for @lanHostOffNote.
  ///
  /// In ar, this message translates to:
  /// **'متوقف افتراضياً. يعمل على الشبكة المحلية فقط، ويحتاج الهاتف الرمز السري.'**
  String get lanHostOffNote;

  /// No description provided for @lanFirewallNote.
  ///
  /// In ar, this message translates to:
  /// **'عند التشغيل الأول قد يسأل جدار حماية Windows: اسمح للشبكات الخاصة فقط، لا العامة.'**
  String get lanFirewallNote;

  /// No description provided for @lanHostPin.
  ///
  /// In ar, this message translates to:
  /// **'الرمز السري'**
  String get lanHostPin;

  /// No description provided for @lanNewPin.
  ///
  /// In ar, this message translates to:
  /// **'رمز جديد'**
  String get lanNewPin;

  /// No description provided for @lanScanFromPhone.
  ///
  /// In ar, this message translates to:
  /// **'من الهاتف: الطباعة ← اطبع عبر الحاسوب ← امسح الرمز.'**
  String get lanScanFromPhone;

  /// No description provided for @lanPaired.
  ///
  /// In ar, this message translates to:
  /// **'هواتف موثوقة: {count}'**
  String lanPaired(String count);

  /// No description provided for @lanJobLog.
  ///
  /// In ar, this message translates to:
  /// **'سجل طلبات الطباعة'**
  String get lanJobLog;

  /// No description provided for @lanNoJobs.
  ///
  /// In ar, this message translates to:
  /// **'لا طلبات بعد.'**
  String get lanNoJobs;

  /// No description provided for @lanHostError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تشغيل المضيف: {error}'**
  String lanHostError(String error);

  /// No description provided for @lanNoNetwork.
  ///
  /// In ar, this message translates to:
  /// **'الحاسوب غير متصل بشبكة محلية.'**
  String get lanNoNetwork;

  /// No description provided for @lanApply.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق'**
  String get lanApply;

  /// No description provided for @ocrTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملصق من صورة'**
  String get ocrTitle;

  /// No description provided for @ocrLatinOnly.
  ///
  /// In ar, this message translates to:
  /// **'محرك «لاتيني سريع» (Google ML Kit) يقرأ الحروف اللاتينية والأرقام والباركود فقط، وقراءة النص العربي غير مدعومة فيه. لقراءة العربية نزّل حزمة العربية أدناه، أو أضف النص العربي بنفسك في المحرر.'**
  String get ocrLatinOnly;

  /// No description provided for @ocrLabelSize.
  ///
  /// In ar, this message translates to:
  /// **'مقاس الملصق الجديد'**
  String get ocrLabelSize;

  /// No description provided for @ocrTakePhoto.
  ///
  /// In ar, this message translates to:
  /// **'التقط صورة'**
  String get ocrTakePhoto;

  /// No description provided for @ocrPickPhoto.
  ///
  /// In ar, this message translates to:
  /// **'من المعرض'**
  String get ocrPickPhoto;

  /// No description provided for @ocrNothing.
  ///
  /// In ar, this message translates to:
  /// **'لم يُعثر على نص لاتيني أو باركود في الصورة. جرّب صورة أوضح وأقرب.'**
  String get ocrNothing;

  /// No description provided for @ocrFound.
  ///
  /// In ar, this message translates to:
  /// **'وُجد {texts} نص و{codes} رمز'**
  String ocrFound(String texts, String codes);

  /// No description provided for @ocrOpenEditor.
  ///
  /// In ar, this message translates to:
  /// **'افتح في المحرر للمراجعة'**
  String get ocrOpenEditor;

  /// No description provided for @ocrReviewNote.
  ///
  /// In ar, this message translates to:
  /// **'راجع كل نص قبل الطباعة: القراءة الآلية قد تخطئ.'**
  String get ocrReviewNote;

  /// No description provided for @ocrDesignName.
  ///
  /// In ar, this message translates to:
  /// **'ملصق من صورة'**
  String get ocrDesignName;

  /// No description provided for @fromPhoto.
  ///
  /// In ar, this message translates to:
  /// **'من صورة'**
  String get fromPhoto;

  /// No description provided for @fromPhotoSub.
  ///
  /// In ar, this message translates to:
  /// **'صوّر ملصقاً قديماً وحوّله إلى تصميم'**
  String get fromPhotoSub;

  /// No description provided for @transportBluetooth.
  ///
  /// In ar, this message translates to:
  /// **'بلوتوث (أندرويد)'**
  String get transportBluetooth;

  /// No description provided for @btAddress.
  ///
  /// In ar, this message translates to:
  /// **'عنوان البلوتوث (MAC)'**
  String get btAddress;

  /// No description provided for @sourceBluetooth.
  ///
  /// In ar, this message translates to:
  /// **'بلوتوث'**
  String get sourceBluetooth;

  /// No description provided for @btSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'طابعات البلوتوث'**
  String get btSectionTitle;

  /// No description provided for @btSectionHint.
  ///
  /// In ar, this message translates to:
  /// **'اقرن الطابعة أولاً من إعدادات البلوتوث في الهاتف (الرمز غالباً 0000 أو 1234). ندعم البلوتوث الكلاسيكي (SPP) فقط، لا طابعات BLE. الاقتراح من اسم الجهاز فقط، فأكّده بملصق الاختبار.'**
  String get btSectionHint;

  /// No description provided for @btNonePaired.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أجهزة بلوتوث مقترنة.'**
  String get btNonePaired;

  /// No description provided for @btNearbyTitle.
  ///
  /// In ar, this message translates to:
  /// **'أجهزة قريبة (غير مقترنة)'**
  String get btNearbyTitle;

  /// No description provided for @btNoneNearby.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد أجهزة بلوتوث قريبة.'**
  String get btNoneNearby;

  /// No description provided for @btSearchNearby.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن أجهزة قريبة'**
  String get btSearchNearby;

  /// No description provided for @btSearching.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ البحث…'**
  String get btSearching;

  /// No description provided for @btProblemUnsupported.
  ///
  /// In ar, this message translates to:
  /// **'هذا الجهاز لا يدعم البلوتوث.'**
  String get btProblemUnsupported;

  /// No description provided for @btProblemOff.
  ///
  /// In ar, this message translates to:
  /// **'البلوتوث مغلق. شغّله من إعدادات الهاتف ثم أعد الفحص.'**
  String get btProblemOff;

  /// No description provided for @btProblemDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمح للتطبيق باستخدام الأجهزة القريبة. اسمح به من إعدادات التطبيق ثم أعد الفحص.'**
  String get btProblemDenied;

  /// No description provided for @btProblemFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فحص البلوتوث: {detail}'**
  String btProblemFailed(String detail);

  /// No description provided for @btBleSkipped.
  ///
  /// In ar, this message translates to:
  /// **'أُخفي {count} جهاز BLE فقط (غير مدعوم).'**
  String btBleSkipped(int count);

  /// No description provided for @ocrTesseractNote.
  ///
  /// In ar, this message translates to:
  /// **'يقرأ العربية والإنجليزية والأرقام على الجهاز دون إنترنت (Tesseract). القراءة أبطأ من «لاتيني سريع» وقد تخطئ في الخطوط المزخرفة والصور المائلة، والنصوص غير المؤكدة تُعلَّم «راجع».'**
  String get ocrTesseractNote;

  /// No description provided for @ocrEngineTitle.
  ///
  /// In ar, this message translates to:
  /// **'محرك القراءة'**
  String get ocrEngineTitle;

  /// No description provided for @ocrEngineAuto.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get ocrEngineAuto;

  /// No description provided for @ocrEngineLatin.
  ///
  /// In ar, this message translates to:
  /// **'لاتيني سريع'**
  String get ocrEngineLatin;

  /// No description provided for @ocrEngineArabic.
  ///
  /// In ar, this message translates to:
  /// **'عربي + إنجليزي'**
  String get ocrEngineArabic;

  /// No description provided for @ocrArabicPack.
  ///
  /// In ar, this message translates to:
  /// **'حزمة اللغة العربية'**
  String get ocrArabicPack;

  /// No description provided for @ocrPackNotInstalled.
  ///
  /// In ar, this message translates to:
  /// **'غير مثبتة. تُنزَّل مرة واحدة فقط إذا طلبت ({size})، ثم تعمل القراءة دون إنترنت. المصدر: بيانات Tesseract الرسمية (رخصة Apache-2.0)، ويُتحقَّق من بصمة كل ملف.'**
  String ocrPackNotInstalled(String size);

  /// No description provided for @ocrPackInstalled.
  ///
  /// In ar, this message translates to:
  /// **'مثبتة ({size}) وتعمل دون إنترنت. «تلقائي» يستعملها الآن.'**
  String ocrPackInstalled(String size);

  /// No description provided for @ocrPackDownload.
  ///
  /// In ar, this message translates to:
  /// **'نزّل الحزمة ({size})'**
  String ocrPackDownload(String size);

  /// No description provided for @ocrPackDownloading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التنزيل… {done} من {total}'**
  String ocrPackDownloading(String done, String total);

  /// No description provided for @ocrPackCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التنزيل'**
  String get ocrPackCancel;

  /// No description provided for @ocrPackRemove.
  ///
  /// In ar, this message translates to:
  /// **'احذف الحزمة'**
  String get ocrPackRemove;

  /// No description provided for @ocrPackFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تنزيل الحزمة ({error}). تأكد من الاتصال بالإنترنت وحاول مرة أخرى.'**
  String ocrPackFailed(String error);

  /// No description provided for @ocrPackChecksum.
  ///
  /// In ar, this message translates to:
  /// **'الملف الذي وصل لا يطابق البصمة المتوقعة فحُذف ولم يُستعمل. حاول مرة أخرى.'**
  String get ocrPackChecksum;

  /// No description provided for @ocrLowConfidence.
  ///
  /// In ar, this message translates to:
  /// **'ثقة منخفضة — راجع'**
  String get ocrLowConfidence;

  /// No description provided for @ocrLowCount.
  ///
  /// In ar, this message translates to:
  /// **'{n} من النصوص بثقة منخفضة، راجعها في المحرر قبل الطباعة.'**
  String ocrLowCount(String n);

  /// No description provided for @thermalPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة حرارية'**
  String get thermalPreview;

  /// No description provided for @thermalPreviewHint.
  ///
  /// In ar, this message translates to:
  /// **'كل مربع نقطة واحدة يسخّنها رأس الطباعة. كبّر بإصبعين أو بعجلة الفأرة لرؤية النقاط.'**
  String get thermalPreviewHint;

  /// No description provided for @thermalLegendBitmap.
  ///
  /// In ar, this message translates to:
  /// **'صورة نقطية'**
  String get thermalLegendBitmap;

  /// No description provided for @thermalLegendNative.
  ///
  /// In ar, this message translates to:
  /// **'أمر الطابعة'**
  String get thermalLegendNative;

  /// No description provided for @thermalLegendText.
  ///
  /// In ar, this message translates to:
  /// **'نص بخط الطابعة (تقريبي)'**
  String get thermalLegendText;

  /// No description provided for @thermalSize.
  ///
  /// In ar, this message translates to:
  /// **'{size} نقطة · {dpi} نقطة/بوصة'**
  String thermalSize(String size, String dpi);

  /// No description provided for @thermalNoClip.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء خارج منطقة الطباعة.'**
  String get thermalNoClip;

  /// No description provided for @thermalClipped.
  ///
  /// In ar, this message translates to:
  /// **'«{name}» يُقصّ منه {dots} نقطة عند {edge}.'**
  String thermalClipped(String name, String dots, String edge);

  /// No description provided for @thermalClippedHead.
  ///
  /// In ar, this message translates to:
  /// **'«{name}» يتجاوز عرض رأس الطباعة بـ {dots} نقطة ولن يُطبع هذا الجزء.'**
  String thermalClippedHead(String name, String dots);

  /// No description provided for @edgeLeft.
  ///
  /// In ar, this message translates to:
  /// **'الحافة اليسرى'**
  String get edgeLeft;

  /// No description provided for @edgeRight.
  ///
  /// In ar, this message translates to:
  /// **'الحافة اليمنى'**
  String get edgeRight;

  /// No description provided for @edgeTop.
  ///
  /// In ar, this message translates to:
  /// **'الحافة العليا'**
  String get edgeTop;

  /// No description provided for @edgeBottom.
  ///
  /// In ar, this message translates to:
  /// **'الحافة السفلى'**
  String get edgeBottom;

  /// No description provided for @sizeSuggestTitle.
  ///
  /// In ar, this message translates to:
  /// **'مقاس أنسب'**
  String get sizeSuggestTitle;

  /// No description provided for @sizeApply.
  ///
  /// In ar, this message translates to:
  /// **'طبّق المقاس (تحجيم {pct}٪)'**
  String sizeApply(String pct);

  /// No description provided for @sizeApplied.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير مقاس الملصق وتحجيم التصميم. يمكنك التراجع.'**
  String get sizeApplied;

  /// No description provided for @sizeSkippedWide.
  ///
  /// In ar, this message translates to:
  /// **'استُبعد {n} من المقاسات لأنها أعرض من رأس الطباعة.'**
  String sizeSkippedWide(String n);

  /// No description provided for @queueTitle.
  ///
  /// In ar, this message translates to:
  /// **'طابور الطباعة'**
  String get queueTitle;

  /// No description provided for @queueEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام في الطابور. أرسل طباعة دفعة من شاشة «طباعة دفعة».'**
  String get queueEmpty;

  /// No description provided for @queueStatePending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الطابعة'**
  String get queueStatePending;

  /// No description provided for @queueStatePrinting.
  ///
  /// In ar, this message translates to:
  /// **'يطبع الآن'**
  String get queueStatePrinting;

  /// No description provided for @queueStatePaused.
  ///
  /// In ar, this message translates to:
  /// **'متوقف مؤقتاً'**
  String get queueStatePaused;

  /// No description provided for @queueStateDone.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل'**
  String get queueStateDone;

  /// No description provided for @queueStateFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الإكمال'**
  String get queueStateFailed;

  /// No description provided for @queueStateCancelled.
  ///
  /// In ar, this message translates to:
  /// **'أُلغي'**
  String get queueStateCancelled;

  /// No description provided for @queueProgress.
  ///
  /// In ar, this message translates to:
  /// **'{sent} من {total} صفاً · {labels} ملصقاً'**
  String queueProgress(String sent, String total, String labels);

  /// No description provided for @queueEta.
  ///
  /// In ar, this message translates to:
  /// **'الوقت المتبقي (تقدير): {time}'**
  String queueEta(String time);

  /// No description provided for @queueEtaMinutes.
  ///
  /// In ar, this message translates to:
  /// **'نحو {n} دقيقة'**
  String queueEtaMinutes(String n);

  /// No description provided for @queueEtaUnderMinute.
  ///
  /// In ar, this message translates to:
  /// **'أقل من دقيقة'**
  String get queueEtaUnderMinute;

  /// No description provided for @queuePause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get queuePause;

  /// No description provided for @queueResume.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get queueResume;

  /// No description provided for @queueCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء المهمة'**
  String get queueCancel;

  /// No description provided for @queueRetryFrom.
  ///
  /// In ar, this message translates to:
  /// **'أكمل من الصف {row}'**
  String queueRetryFrom(String row);

  /// No description provided for @queuePausing.
  ///
  /// In ar, this message translates to:
  /// **'سيتوقف بعد الدفعة الحالية…'**
  String get queuePausing;

  /// No description provided for @queueCancelling.
  ///
  /// In ar, this message translates to:
  /// **'سيُلغى بعد الدفعة الحالية…'**
  String get queueCancelling;

  /// No description provided for @queueSkipped.
  ///
  /// In ar, this message translates to:
  /// **'تخطّى {n} صفاً (بيانات ناقصة أو كمية صفر).'**
  String queueSkipped(String n);

  /// No description provided for @queueUncertainTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل طُبعت هذه الملصقات؟'**
  String get queueUncertainTitle;

  /// No description provided for @queueUncertainBody.
  ///
  /// In ar, this message translates to:
  /// **'انقطع الإرسال إلى الطابعة أثناء الصفوف من {from} إلى {to} ({labels} ملصقاً)، ولا نعرف كم منها طُبع. انظر إلى الطابعة ثم اختر، حتى لا يُطبع ملصق مرتين.'**
  String queueUncertainBody(String from, String to, String labels);

  /// No description provided for @queueNonePrinted.
  ///
  /// In ar, this message translates to:
  /// **'لم يُطبع منها شيء — أعد إرسالها'**
  String get queueNonePrinted;

  /// No description provided for @queueAllPrinted.
  ///
  /// In ar, this message translates to:
  /// **'طُبعت كلها — تابع بعدها'**
  String get queueAllPrinted;

  /// No description provided for @queueSomePrinted.
  ///
  /// In ar, this message translates to:
  /// **'طُبع بعضها — أكمل من صف…'**
  String get queueSomePrinted;

  /// No description provided for @queueFromRowTitle.
  ///
  /// In ar, this message translates to:
  /// **'من أي صف نكمل؟'**
  String get queueFromRowTitle;

  /// No description provided for @queueFromRowHint.
  ///
  /// In ar, this message translates to:
  /// **'رقم صف بين {from} و{to}'**
  String queueFromRowHint(String from, String to);

  /// No description provided for @queueClearFinished.
  ///
  /// In ar, this message translates to:
  /// **'امسح المنتهية'**
  String get queueClearFinished;

  /// No description provided for @queueSend.
  ///
  /// In ar, this message translates to:
  /// **'إلى الطابور'**
  String get queueSend;

  /// No description provided for @queueConfirm.
  ///
  /// In ar, this message translates to:
  /// **'سيُرسَل {rows} صفاً إلى طابور «{printer}» على دفعات. يمكنك الإيقاف المؤقت أو الإلغاء من شاشة الطابور، ويُكمل الطابور بعد إعادة فتح التطبيق.'**
  String queueConfirm(String rows, String printer);

  /// No description provided for @queueAdded.
  ///
  /// In ar, this message translates to:
  /// **'أُضيفت المهمة إلى طابور الطباعة.'**
  String get queueAdded;

  /// No description provided for @queueLastError.
  ///
  /// In ar, this message translates to:
  /// **'آخر خطأ: {error}'**
  String queueLastError(String error);

  /// No description provided for @queueAppStopped.
  ///
  /// In ar, this message translates to:
  /// **'توقّف التطبيق أثناء الإرسال.'**
  String get queueAppStopped;

  /// No description provided for @lanTrustedTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأجهزة الموثوقة'**
  String get lanTrustedTitle;

  /// No description provided for @lanTrustedNone.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد هواتف موثوقة بعد. يصبح الهاتف موثوقاً بعد إدخال الرمز السري مرة واحدة.'**
  String get lanTrustedNone;

  /// No description provided for @lanTrustedNote.
  ///
  /// In ar, this message translates to:
  /// **'الهاتف الموثوق يطبع دون رمز سري حتى بعد إعادة تشغيل الحاسوب أو تغيير الرمز. ألغِ الثقة بأي هاتف لا تعرفه أو لم تعد تستخدمه.'**
  String get lanTrustedNote;

  /// No description provided for @lanTrustedSince.
  ///
  /// In ar, this message translates to:
  /// **'موثوق منذ {date}'**
  String lanTrustedSince(String date);

  /// No description provided for @lanLastSeen.
  ///
  /// In ar, this message translates to:
  /// **'آخر طلب {date}'**
  String lanLastSeen(String date);

  /// No description provided for @lanRevoke.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الثقة'**
  String get lanRevoke;

  /// No description provided for @lanRevokeAll.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الثقة بالكل'**
  String get lanRevokeAll;

  /// No description provided for @lanRevokeConfirm.
  ///
  /// In ar, this message translates to:
  /// **'سيحتاج «{name}» إلى الرمز السري من جديد ليطبع على هذا الحاسوب.'**
  String lanRevokeConfirm(String name);

  /// No description provided for @lanErrOldClient.
  ///
  /// In ar, this message translates to:
  /// **'هذا الهاتف يستخدم إصداراً أقدم من التطبيق. حدّث التطبيق على الهاتف ثم أدخل الرمز السري من جديد.'**
  String get lanErrOldClient;

  /// No description provided for @lanSecurityNote.
  ///
  /// In ar, this message translates to:
  /// **'كل طلب موقَّع بمفتاح خاص بالهاتف (HMAC) ولا يُقبل طلب مكرر أو معدَّل، لكن الاتصال نفسه غير مشفّر: استخدمه على شبكة المحل الخاصة فقط.'**
  String get lanSecurityNote;

  /// No description provided for @updateSection.
  ///
  /// In ar, this message translates to:
  /// **'التحديثات'**
  String get updateSection;

  /// No description provided for @updateSwitch.
  ///
  /// In ar, this message translates to:
  /// **'تحقّق من وجود إصدار جديد'**
  String get updateSwitch;

  /// No description provided for @updateSwitchNote.
  ///
  /// In ar, this message translates to:
  /// **'متوقف افتراضياً. عند التفعيل يسأل GitHub مرة واحدة يومياً على الأكثر عند فتح التطبيق، ولا يُرسل شيئاً عنك. لا يُنزَّل أي تحديث ولا يُثبَّت تلقائياً.'**
  String get updateSwitchNote;

  /// No description provided for @updateCheckNow.
  ///
  /// In ar, this message translates to:
  /// **'تحقّق الآن'**
  String get updateCheckNow;

  /// No description provided for @updateChecking.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق…'**
  String get updateChecking;

  /// No description provided for @updateCurrent.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار الحالي: {version}'**
  String updateCurrent(String version);

  /// No description provided for @updateUpToDate.
  ///
  /// In ar, this message translates to:
  /// **'لديك أحدث إصدار.'**
  String get updateUpToDate;

  /// No description provided for @updateFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحقق الآن (لا اتصال بالإنترنت؟). سيحاول مرة أخرى غداً.'**
  String get updateFailed;

  /// No description provided for @updateAvailable.
  ///
  /// In ar, this message translates to:
  /// **'إصدار جديد: {version}'**
  String updateAvailable(String version);

  /// No description provided for @updatePrerelease.
  ///
  /// In ar, this message translates to:
  /// **'تجريبي'**
  String get updatePrerelease;

  /// No description provided for @updateNotes.
  ///
  /// In ar, this message translates to:
  /// **'ما الجديد'**
  String get updateNotes;

  /// No description provided for @updateDownload.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل {file}'**
  String updateDownload(String file);

  /// No description provided for @updateDownloadSize.
  ///
  /// In ar, this message translates to:
  /// **'الحجم: {mb} ميغابايت'**
  String updateDownloadSize(String mb);

  /// No description provided for @updateReleasePage.
  ///
  /// In ar, this message translates to:
  /// **'صفحة الإصدار'**
  String get updateReleasePage;

  /// No description provided for @updateNoAsset.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد ملف مناسب لهذا الجهاز في هذا الإصدار؛ افتح صفحة الإصدار.'**
  String get updateNoAsset;

  /// No description provided for @updateInstallNote.
  ///
  /// In ar, this message translates to:
  /// **'بعد التنزيل افتح الملف بنفسك لتثبيته. قارن بصمته مع SHA256SUMS.txt في صفحة الإصدار.'**
  String get updateInstallNote;

  /// No description provided for @updateLastCheck.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحقق: {date}'**
  String updateLastCheck(String date);

  /// No description provided for @matrixQr.
  ///
  /// In ar, this message translates to:
  /// **'QR'**
  String get matrixQr;

  /// No description provided for @matrixGs1Dm.
  ///
  /// In ar, this message translates to:
  /// **'GS1 DataMatrix'**
  String get matrixGs1Dm;

  /// No description provided for @matrixGs1Note.
  ///
  /// In ar, this message translates to:
  /// **'اكتب البيانات بصيغة GS1 بين أقواس، مثل (01)رقم GTIN ثم (17)تاريخ الانتهاء YYMMDD و(10)رقم التشغيلة. الرمز مربّع فقط.'**
  String get matrixGs1Note;

  /// No description provided for @gs1Data.
  ///
  /// In ar, this message translates to:
  /// **'بيانات GS1'**
  String get gs1Data;

  /// No description provided for @expiryTitle.
  ///
  /// In ar, this message translates to:
  /// **'تواريخ الانتهاء'**
  String get expiryTitle;

  /// No description provided for @expiryCheckNow.
  ///
  /// In ar, this message translates to:
  /// **'افحص الآن'**
  String get expiryCheckNow;

  /// No description provided for @expiryAddBatch.
  ///
  /// In ar, this message translates to:
  /// **'إضافة دفعة'**
  String get expiryAddBatch;

  /// No description provided for @expiryLead.
  ///
  /// In ar, this message translates to:
  /// **'التنبيه قبل الانتهاء بـ'**
  String get expiryLead;

  /// No description provided for @expiryLeadDays.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =0{يوم الانتهاء فقط} =1{يوم واحد} =2{يومين} few{{days} أيام} many{{days} يوماً} other{{days} يوم}}'**
  String expiryLeadDays(int days);

  /// No description provided for @expiryNoteAndroid.
  ///
  /// In ar, this message translates to:
  /// **'يفحص التطبيق الدفعات عند فتحه وعند الضغط على «افحص الآن»، ويعرض إشعاراً لكل دفعة مرة واحدة. لا يوجد فحص في الخلفية والتطبيق مغلق.'**
  String get expiryNoteAndroid;

  /// No description provided for @expiryNoteInApp.
  ///
  /// In ar, this message translates to:
  /// **'على هذا الجهاز تظهر التنبيهات في هذه القائمة فقط (لا إشعارات نظام). يفحص التطبيق عند فتحه وعند الضغط على «افحص الآن»، ولا يوجد فحص في الخلفية.'**
  String get expiryNoteInApp;

  /// No description provided for @expiryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دفعات منتهية أو قريبة الانتهاء'**
  String get expiryEmpty;

  /// No description provided for @expiryExpired.
  ///
  /// In ar, this message translates to:
  /// **'منتهية ({count})'**
  String expiryExpired(int count);

  /// No description provided for @expirySoon.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي قريباً ({count})'**
  String expirySoon(int count);

  /// No description provided for @expiryOkCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} دفعة أخرى صالحة بعد مدة التنبيه'**
  String expiryOkCount(int count);

  /// No description provided for @expiryDaysLeft.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =1{بعد يوم} =2{بعد يومين} few{بعد {days} أيام} many{بعد {days} يوماً} other{بعد {days} يوم}}'**
  String expiryDaysLeft(int days);

  /// No description provided for @expiryDaysAgo.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =1{منذ يوم} =2{منذ يومين} few{منذ {days} أيام} many{منذ {days} يوماً} other{منذ {days} يوم}}'**
  String expiryDaysAgo(int days);

  /// No description provided for @expiryToday.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي اليوم'**
  String get expiryToday;

  /// No description provided for @expiryBatchNo.
  ///
  /// In ar, this message translates to:
  /// **'التشغيلة'**
  String get expiryBatchNo;

  /// No description provided for @expiryQty.
  ///
  /// In ar, this message translates to:
  /// **'الكمية {qty}'**
  String expiryQty(int qty);

  /// No description provided for @expiryQtyLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكمية (اختياري)'**
  String get expiryQtyLabel;

  /// No description provided for @expiryDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الانتهاء (سنة-شهر-يوم)'**
  String get expiryDateLabel;

  /// No description provided for @expiryChooseProduct.
  ///
  /// In ar, this message translates to:
  /// **'اختر المنتج من المكتبة'**
  String get expiryChooseProduct;

  /// No description provided for @expiryNeedProduct.
  ///
  /// In ar, this message translates to:
  /// **'اختر المنتج أولاً'**
  String get expiryNeedProduct;

  /// No description provided for @expiryBadDate.
  ///
  /// In ar, this message translates to:
  /// **'اكتب التاريخ بصيغة 2027-03-31'**
  String get expiryBadDate;

  /// No description provided for @expiryNoticeExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية: {name}'**
  String expiryNoticeExpired(String name);

  /// No description provided for @expiryNoticeSoon.
  ///
  /// In ar, this message translates to:
  /// **'قارب على الانتهاء: {name}'**
  String expiryNoticeSoon(String name);

  /// No description provided for @expiryPermissionDenied.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات غير مسموح بها. فعّلها من إعدادات أندرويد، والقائمة هنا تعمل دائماً.'**
  String get expiryPermissionDenied;

  /// No description provided for @expiryNotified.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال {count} إشعار'**
  String expiryNotified(int count);

  /// No description provided for @expiryDueInApp.
  ///
  /// In ar, this message translates to:
  /// **'{count} تنبيه في القائمة'**
  String expiryDueInApp(int count);

  /// No description provided for @expiryNothingNew.
  ///
  /// In ar, this message translates to:
  /// **'لا جديد: كل التنبيهات ظهرت من قبل'**
  String get expiryNothingNew;

  /// No description provided for @galleryTitle.
  ///
  /// In ar, this message translates to:
  /// **'معرض القوالب'**
  String get galleryTitle;

  /// No description provided for @galleryPickTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر قالباً'**
  String get galleryPickTitle;

  /// No description provided for @galleryWizard.
  ///
  /// In ar, this message translates to:
  /// **'ساعدني أختار'**
  String get galleryWizard;

  /// No description provided for @gallerySearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث: سعر، صلاحية، ميزان، دواء، 50×30…'**
  String get gallerySearch;

  /// No description provided for @galleryAllSizes.
  ///
  /// In ar, this message translates to:
  /// **'كل المقاسات'**
  String get galleryAllSizes;

  /// No description provided for @galleryCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} قالب'**
  String galleryCount(int count);

  /// No description provided for @galleryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قوالب تطابق البحث'**
  String get galleryEmpty;

  /// No description provided for @galleryOpen.
  ///
  /// In ar, this message translates to:
  /// **'معرض القوالب'**
  String get galleryOpen;

  /// No description provided for @printWithTemplate.
  ///
  /// In ar, this message translates to:
  /// **'اطبع بالقالب'**
  String get printWithTemplate;

  /// No description provided for @printWithTemplateDone.
  ///
  /// In ar, this message translates to:
  /// **'جُهّز الملصق من القالب ببيانات المنتج'**
  String get printWithTemplateDone;

  /// No description provided for @productTemplate.
  ///
  /// In ar, this message translates to:
  /// **'القالب عند الطباعة'**
  String get productTemplate;

  /// No description provided for @productTemplateNone.
  ///
  /// In ar, this message translates to:
  /// **'بدون'**
  String get productTemplateNone;

  /// No description provided for @productTemplatePick.
  ///
  /// In ar, this message translates to:
  /// **'اختر'**
  String get productTemplatePick;

  /// No description provided for @libraryGs1.
  ///
  /// In ar, this message translates to:
  /// **'منشئ باركود GS1'**
  String get libraryGs1;

  /// No description provided for @libraryScale.
  ///
  /// In ar, this message translates to:
  /// **'ملصق الميزان'**
  String get libraryScale;

  /// No description provided for @gs1Title.
  ///
  /// In ar, this message translates to:
  /// **'منشئ باركود GS1'**
  String get gs1Title;

  /// No description provided for @gs1FromLibrary.
  ///
  /// In ar, this message translates to:
  /// **'املأ من منتج في المكتبة'**
  String get gs1FromLibrary;

  /// No description provided for @gs1Gtin.
  ///
  /// In ar, this message translates to:
  /// **'GTIN (01) — رقم الباركود'**
  String get gs1Gtin;

  /// No description provided for @gs1Expiry.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الانتهاء (17) — سنة-شهر-يوم'**
  String get gs1Expiry;

  /// No description provided for @gs1Batch.
  ///
  /// In ar, this message translates to:
  /// **'التشغيلة (10)'**
  String get gs1Batch;

  /// No description provided for @gs1Serial.
  ///
  /// In ar, this message translates to:
  /// **'الرقم التسلسلي (21)'**
  String get gs1Serial;

  /// No description provided for @gs1Linear.
  ///
  /// In ar, this message translates to:
  /// **'GS1-128'**
  String get gs1Linear;

  /// No description provided for @gs1Note.
  ///
  /// In ar, this message translates to:
  /// **'تُبنى البيانات وفق مواصفات GS1 العامة: GTIN بـ14 رقماً والتاريخ YYMMDD. امسح الملصق المطبوع بقارئ يدعم GS1 قبل اعتماده.'**
  String get gs1Note;

  /// No description provided for @gs1Copy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get gs1Copy;

  /// No description provided for @gs1Copied.
  ///
  /// In ar, this message translates to:
  /// **'نُسخت بيانات GS1'**
  String get gs1Copied;

  /// No description provided for @gs1Create.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ ملصقاً'**
  String get gs1Create;

  /// No description provided for @gs1ErrGtin.
  ///
  /// In ar, this message translates to:
  /// **'رقم GTIN غير صحيح: تأكد من الأرقام ومن رقم التحقق الأخير'**
  String get gs1ErrGtin;

  /// No description provided for @gs1ErrBracket.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن استخدام الأقواس ( ) داخل القيم'**
  String get gs1ErrBracket;

  /// No description provided for @gs1ErrEmpty.
  ///
  /// In ar, this message translates to:
  /// **'أدخل GTIN أو حقلاً واحداً على الأقل'**
  String get gs1ErrEmpty;

  /// No description provided for @gs1ErrLength.
  ///
  /// In ar, this message translates to:
  /// **'طول القيمة في {ai} غير مسموح'**
  String gs1ErrLength(String ai);

  /// No description provided for @gs1ErrCharset.
  ///
  /// In ar, this message translates to:
  /// **'حرف غير مسموح في {ai}: استخدم الحروف اللاتينية والأرقام وبعض الرموز'**
  String gs1ErrCharset(String ai);

  /// No description provided for @gs1ErrDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ غير صالح: اكتبه مثل 2027-12-31'**
  String get gs1ErrDate;

  /// No description provided for @gs1ErrDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'{ai} مكرر'**
  String gs1ErrDuplicate(String ai);

  /// No description provided for @gs1ErrSyntax.
  ///
  /// In ar, this message translates to:
  /// **'صيغة GS1 غير صحيحة'**
  String get gs1ErrSyntax;

  /// No description provided for @scaleTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملصق الميزان'**
  String get scaleTitle;

  /// No description provided for @scaleNote.
  ///
  /// In ar, this message translates to:
  /// **'تخطيط باركود الميزان (البادئة 20–29) يختلف من متجر لآخر ومن مورّد ميزان لآخر، ولا تفرض GS1 تقسيماً واحداً. أدخل التخطيط الذي يستخدمه نظام نقاط البيع لديك كما يعطيك إياه المورّد؛ التطبيق لا يفترض أي تخطيط.'**
  String get scaleNote;

  /// No description provided for @scalePrefix.
  ///
  /// In ar, this message translates to:
  /// **'البادئة (20–29)'**
  String get scalePrefix;

  /// No description provided for @scaleItemDigits.
  ///
  /// In ar, this message translates to:
  /// **'أرقام الصنف'**
  String get scaleItemDigits;

  /// No description provided for @scaleValueDigits.
  ///
  /// In ar, this message translates to:
  /// **'أرقام الوزن/السعر'**
  String get scaleValueDigits;

  /// No description provided for @scaleDecimals.
  ///
  /// In ar, this message translates to:
  /// **'المنازل العشرية'**
  String get scaleDecimals;

  /// No description provided for @scaleKindWeight.
  ///
  /// In ar, this message translates to:
  /// **'وزن'**
  String get scaleKindWeight;

  /// No description provided for @scaleKindPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر'**
  String get scaleKindPrice;

  /// No description provided for @scalePcd.
  ///
  /// In ar, this message translates to:
  /// **'رقم تحقق للوزن/السعر'**
  String get scalePcd;

  /// No description provided for @scaleLayoutOk.
  ///
  /// In ar, this message translates to:
  /// **'التخطيط مكتمل: 12 رقماً ثم رقم التحقق'**
  String get scaleLayoutOk;

  /// No description provided for @scaleErrPrefix.
  ///
  /// In ar, this message translates to:
  /// **'البادئة رقمان من 20 إلى 29'**
  String get scaleErrPrefix;

  /// No description provided for @scaleErrPcd.
  ///
  /// In ar, this message translates to:
  /// **'مع رقم التحقق تكون أرقام القيمة 4 أو 5'**
  String get scaleErrPcd;

  /// No description provided for @scaleErrDecimals.
  ///
  /// In ar, this message translates to:
  /// **'المنازل العشرية من 0 إلى 5'**
  String get scaleErrDecimals;

  /// No description provided for @scaleErrDigits.
  ///
  /// In ar, this message translates to:
  /// **'مجموع الأرقام {count} من 12 (البادئة + الصنف + التحقق + القيمة)'**
  String scaleErrDigits(int count);

  /// No description provided for @scaleSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ التخطيط'**
  String get scaleSave;

  /// No description provided for @scaleSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ التخطيط'**
  String get scaleSaved;

  /// No description provided for @scaleTry.
  ///
  /// In ar, this message translates to:
  /// **'جرّب التخطيط'**
  String get scaleTry;

  /// No description provided for @scaleItemCode.
  ///
  /// In ar, this message translates to:
  /// **'رقم الصنف'**
  String get scaleItemCode;

  /// No description provided for @scaleWeightKg.
  ///
  /// In ar, this message translates to:
  /// **'الوزن (كجم)'**
  String get scaleWeightKg;

  /// No description provided for @scalePriceSar.
  ///
  /// In ar, this message translates to:
  /// **'السعر (ر.س)'**
  String get scalePriceSar;

  /// No description provided for @scaleUnitPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر الكيلو (ر.س)'**
  String get scaleUnitPrice;

  /// No description provided for @scaleErrValue.
  ///
  /// In ar, this message translates to:
  /// **'رقم الصنف {item} أرقام والقيمة حتى {value} أرقام'**
  String scaleErrValue(int item, int value);

  /// No description provided for @scaleTotal.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ: {total}'**
  String scaleTotal(String total);

  /// No description provided for @scaleCreate.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ ملصق ميزان'**
  String get scaleCreate;

  /// No description provided for @approvalApprove.
  ///
  /// In ar, this message translates to:
  /// **'وافق'**
  String get approvalApprove;

  /// No description provided for @approvalApprover.
  ///
  /// In ar, this message translates to:
  /// **'المشرف أو المدير'**
  String get approvalApprover;

  /// No description provided for @approvalMaxHelp.
  ///
  /// In ar, this message translates to:
  /// **'اتركه فارغاً لعدم وضع حد'**
  String get approvalMaxHelp;

  /// No description provided for @approvalMaxLabels.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى للملصقات دون موافقة'**
  String get approvalMaxLabels;

  /// No description provided for @approvalNoDesigns.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تصاميم محفوظة بعد.'**
  String get approvalNoDesigns;

  /// No description provided for @approvalPolicyHelp.
  ///
  /// In ar, this message translates to:
  /// **'مهام المشغّل الكبيرة أو على تصاميم مختارة تحتاج رمز مشرف أو مدير.'**
  String get approvalPolicyHelp;

  /// No description provided for @approvalPolicySwitch.
  ///
  /// In ar, this message translates to:
  /// **'اطلب موافقة على طباعة المشغّل'**
  String get approvalPolicySwitch;

  /// No description provided for @approvalPolicyTitle.
  ///
  /// In ar, this message translates to:
  /// **'موافقة الطباعة'**
  String get approvalPolicyTitle;

  /// No description provided for @approvalReasonTemplate.
  ///
  /// In ar, this message translates to:
  /// **'هذا التصميم يحتاج موافقة قبل الطباعة.'**
  String get approvalReasonTemplate;

  /// No description provided for @approvalReasonTooMany.
  ///
  /// In ar, this message translates to:
  /// **'المهمة أكثر من {max} ملصق وتحتاج موافقة.'**
  String approvalReasonTooMany(String max);

  /// No description provided for @approvalReject.
  ///
  /// In ar, this message translates to:
  /// **'ارفض'**
  String get approvalReject;

  /// No description provided for @approvalSameDeviceNote.
  ///
  /// In ar, this message translates to:
  /// **'الموافقة تتم على هذا الجهاز برمز المشرف أو المدير. المهام المُرسلة إلى الطابور تنتظر حتى يوافق أحدهم من شاشة الطابور.'**
  String get approvalSameDeviceNote;

  /// No description provided for @approvalTemplates.
  ///
  /// In ar, this message translates to:
  /// **'تصاميم تحتاج موافقة دائماً'**
  String get approvalTemplates;

  /// No description provided for @approvalTitle.
  ///
  /// In ar, this message translates to:
  /// **'موافقة المشرف'**
  String get approvalTitle;

  /// No description provided for @auditAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الأحداث'**
  String get auditAll;

  /// No description provided for @auditEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أحداث بعد.'**
  String get auditEmpty;

  /// No description provided for @auditExport.
  ///
  /// In ar, this message translates to:
  /// **'تصدير CSV'**
  String get auditExport;

  /// No description provided for @auditLanJob.
  ///
  /// In ar, this message translates to:
  /// **'طباعة من هاتف'**
  String get auditLanJob;

  /// No description provided for @auditPrintApproved.
  ///
  /// In ar, this message translates to:
  /// **'وافق على طباعة'**
  String get auditPrintApproved;

  /// No description provided for @auditPrintDone.
  ///
  /// In ar, this message translates to:
  /// **'طباعة مكتملة'**
  String get auditPrintDone;

  /// No description provided for @auditPrintFailed.
  ///
  /// In ar, this message translates to:
  /// **'طباعة تعذّرت'**
  String get auditPrintFailed;

  /// No description provided for @auditPrintsOnly.
  ///
  /// In ar, this message translates to:
  /// **'الطباعة فقط'**
  String get auditPrintsOnly;

  /// No description provided for @auditSignIn.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get auditSignIn;

  /// No description provided for @auditSignInFailed.
  ///
  /// In ar, this message translates to:
  /// **'رمز خاطئ'**
  String get auditSignInFailed;

  /// No description provided for @auditSingleUser.
  ///
  /// In ar, this message translates to:
  /// **'المستخدم المحلي'**
  String get auditSingleUser;

  /// No description provided for @auditSync.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة'**
  String get auditSync;

  /// No description provided for @auditTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل التدقيق'**
  String get auditTitle;

  /// No description provided for @queueAddedAwaiting.
  ///
  /// In ar, this message translates to:
  /// **'أُضيفت إلى الطابور بانتظار موافقة المشرف.'**
  String get queueAddedAwaiting;

  /// No description provided for @queueRequestedApproved.
  ///
  /// In ar, this message translates to:
  /// **'طلبها {who} · وافق {by}'**
  String queueRequestedApproved(String who, String by);

  /// No description provided for @queueRequestedBy.
  ///
  /// In ar, this message translates to:
  /// **'طلبها {who}'**
  String queueRequestedBy(String who);

  /// No description provided for @queueStateAwaiting.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الموافقة'**
  String get queueStateAwaiting;

  /// No description provided for @syncAllowLan.
  ///
  /// In ar, this message translates to:
  /// **'اسمح بالمزامنة من الأجهزة الموثوقة'**
  String get syncAllowLan;

  /// No description provided for @syncAllowLanHelp.
  ///
  /// In ar, this message translates to:
  /// **'الهواتف المقترنة بهذا الحاسوب تزامن المكتبة والقوالب والإعدادات العامة معه.'**
  String get syncAllowLanHelp;

  /// No description provided for @syncBadFile.
  ///
  /// In ar, this message translates to:
  /// **'ملف المزامنة غير صالح ({code}).'**
  String syncBadFile(String code);

  /// No description provided for @syncDone.
  ///
  /// In ar, this message translates to:
  /// **'طُبّق {applied} تغيير · {conflicts} تعارض حُلّ بآخر تعديل · {failed} تعذّر'**
  String syncDone(String applied, String conflicts, String failed);

  /// No description provided for @syncExport.
  ///
  /// In ar, this message translates to:
  /// **'صدّر ملف مزامنة'**
  String get syncExport;

  /// No description provided for @syncFiles.
  ///
  /// In ar, this message translates to:
  /// **'ملفات المزامنة'**
  String get syncFiles;

  /// No description provided for @syncFolderFiles.
  ///
  /// In ar, this message translates to:
  /// **'قُرئ {count} ملف من أجهزة أخرى.'**
  String syncFolderFiles(String count);

  /// No description provided for @syncFolderHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختر مجلداً مشتركاً (شبكة أو ذاكرة USB). كل جهاز يكتب ملفه فيه ويقرأ ملفات الأجهزة الأخرى.'**
  String get syncFolderHelp;

  /// No description provided for @syncFolderTitle.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة عبر مجلد أو USB'**
  String get syncFolderTitle;

  /// No description provided for @syncImport.
  ///
  /// In ar, this message translates to:
  /// **'استورد ملف مزامنة'**
  String get syncImport;

  /// No description provided for @syncIntro.
  ///
  /// In ar, this message translates to:
  /// **'تُزامَن مكتبة المنتجات والتشغيلات والتصاميم والإعدادات العامة. إذا عُدّل السجل نفسه على جهازين يُعتمد آخر تعديل، والحذف ينتقل أيضاً.'**
  String get syncIntro;

  /// No description provided for @syncLanDone.
  ///
  /// In ar, this message translates to:
  /// **'تمت المزامنة مع {name}.'**
  String syncLanDone(String name);

  /// No description provided for @syncLanHelp.
  ///
  /// In ar, this message translates to:
  /// **'يزامن مع الحاسوب الذي اقترن به هذا الهاتف في «اطبع عبر الحاسوب».'**
  String get syncLanHelp;

  /// No description provided for @syncLanNotPaired.
  ///
  /// In ar, this message translates to:
  /// **'اقترن بالحاسوب أولاً من «اطبع عبر الحاسوب».'**
  String get syncLanNotPaired;

  /// No description provided for @syncLanNow.
  ///
  /// In ar, this message translates to:
  /// **'زامن مع الحاسوب'**
  String get syncLanNow;

  /// No description provided for @syncLanOff.
  ///
  /// In ar, this message translates to:
  /// **'المزامنة غير مسموحة على الحاسوب. فعّلها من الإعدادات ← المزامنة.'**
  String get syncLanOff;

  /// No description provided for @syncLanTitle.
  ///
  /// In ar, this message translates to:
  /// **'المزامنة عبر الشبكة المحلية'**
  String get syncLanTitle;

  /// No description provided for @syncNothingNew.
  ///
  /// In ar, this message translates to:
  /// **'لا جديد للمزامنة.'**
  String get syncNothingNew;

  /// No description provided for @syncNow.
  ///
  /// In ar, this message translates to:
  /// **'زامن الآن'**
  String get syncNow;

  /// No description provided for @syncPickFolder.
  ///
  /// In ar, this message translates to:
  /// **'اختر المجلد'**
  String get syncPickFolder;

  /// No description provided for @syncSecurityNote.
  ///
  /// In ar, this message translates to:
  /// **'لا تُزامَن أبداً: المستخدمون ورموز PIN ورمز الاسترداد وأسرار ربط الأجهزة والطابعات وصور المنتجات. الاتصال عبر الشبكة غير مشفّر (بلا TLS) لكنه موقّع لكل طلب، فاستخدمه على شبكة المحل الخاصة فقط. ملف المزامنة غير موقّع: استورد ملفات أجهزتك فقط.'**
  String get syncSecurityNote;

  /// No description provided for @syncSkippedFiles.
  ///
  /// In ar, this message translates to:
  /// **'تُجوهلت ملفات غير صالحة: {files}'**
  String syncSkippedFiles(String files);

  /// No description provided for @syncTitle.
  ///
  /// In ar, this message translates to:
  /// **'المزامنة بين الأجهزة'**
  String get syncTitle;

  /// No description provided for @teamAddUser.
  ///
  /// In ar, this message translates to:
  /// **'أضف مستخدماً'**
  String get teamAddUser;

  /// No description provided for @teamChangePin.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الرمز'**
  String get teamChangePin;

  /// No description provided for @teamDisable.
  ///
  /// In ar, this message translates to:
  /// **'أوقف الأدوار'**
  String get teamDisable;

  /// No description provided for @teamDisableConfirm.
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف كل المستخدمين ورموزهم ويعود التطبيق لمستخدم واحد بلا رمز. سجل التدقيق يبقى.'**
  String get teamDisableConfirm;

  /// No description provided for @teamEnable.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الأدوار'**
  String get teamEnable;

  /// No description provided for @teamEnableTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حساب المدير الأول'**
  String get teamEnableTitle;

  /// No description provided for @teamForbidden.
  ///
  /// In ar, this message translates to:
  /// **'ليست لديك صلاحية لهذا.'**
  String get teamForbidden;

  /// No description provided for @teamForgotAdmin.
  ///
  /// In ar, this message translates to:
  /// **'نسيت رمز المدير؟'**
  String get teamForgotAdmin;

  /// No description provided for @teamIntro.
  ///
  /// In ar, this message translates to:
  /// **'الأدوار اختيارية ومتوقفة افتراضياً. المدير يدير كل شيء، والمشرف يعدّل ويطبع ويوافق، والمشغّل يطبع فقط. لا تُحفظ الرموز نفسها، بل تجزئة مملّحة لها على هذا الجهاز فقط.'**
  String get teamIntro;

  /// No description provided for @teamLastAdmin.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يبقى مدير واحد على الأقل.'**
  String get teamLastAdmin;

  /// No description provided for @teamLock.
  ///
  /// In ar, this message translates to:
  /// **'قفل'**
  String get teamLock;

  /// No description provided for @teamLocked.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. حاول بعد {minutes} دقيقة.'**
  String teamLocked(String minutes);

  /// No description provided for @teamMakeRole.
  ///
  /// In ar, this message translates to:
  /// **'اجعله {role}'**
  String teamMakeRole(String role);

  /// No description provided for @teamName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get teamName;

  /// No description provided for @teamNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الاسم.'**
  String get teamNameRequired;

  /// No description provided for @teamNameTaken.
  ///
  /// In ar, this message translates to:
  /// **'الاسم مستخدم أو غير صالح.'**
  String get teamNameTaken;

  /// No description provided for @teamNeedPermission.
  ///
  /// In ar, this message translates to:
  /// **'هذه الصفحة تحتاج صلاحية «{permission}». ادخل بمستخدم لديه الصلاحية.'**
  String teamNeedPermission(String permission);

  /// No description provided for @teamNewPin.
  ///
  /// In ar, this message translates to:
  /// **'الرمز الجديد'**
  String get teamNewPin;

  /// No description provided for @teamPin.
  ///
  /// In ar, this message translates to:
  /// **'الرمز (PIN)'**
  String get teamPin;

  /// No description provided for @teamPinAgain.
  ///
  /// In ar, this message translates to:
  /// **'أعد كتابة الرمز'**
  String get teamPinAgain;

  /// No description provided for @teamPinMismatch.
  ///
  /// In ar, this message translates to:
  /// **'الرمزان غير متطابقين.'**
  String get teamPinMismatch;

  /// No description provided for @teamPinRule.
  ///
  /// In ar, this message translates to:
  /// **'من 4 إلى 8 أرقام.'**
  String get teamPinRule;

  /// No description provided for @teamPinTrivial.
  ///
  /// In ar, this message translates to:
  /// **'رمز سهل التخمين (مثل 0000 أو 1234). اختر غيره.'**
  String get teamPinTrivial;

  /// No description provided for @teamRecoverHelp.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رمز الاسترداد الذي ظهر عند تفعيل الأدوار، ثم رمزاً جديداً للمدير. يعمل الرمز مرة واحدة ويظهر لك رمز جديد.'**
  String get teamRecoverHelp;

  /// No description provided for @teamRecoverReset.
  ///
  /// In ar, this message translates to:
  /// **'أعد تعيين رمز المدير'**
  String get teamRecoverReset;

  /// No description provided for @teamRecoveryBody.
  ///
  /// In ar, this message translates to:
  /// **'اكتب هذا الرمز واحفظه في مكان آمن خارج الجهاز. يُستخدم مرة واحدة إذا نسي المدير رمزه، ولن يظهر مرة أخرى. لا يوجد باب خلفي آخر: من دونه يلزم حذف بيانات التطبيق.'**
  String get teamRecoveryBody;

  /// No description provided for @teamRecoveryExplain.
  ///
  /// In ar, this message translates to:
  /// **'رمز استرداد جديد يلغي القديم.'**
  String get teamRecoveryExplain;

  /// No description provided for @teamRecoverySaved.
  ///
  /// In ar, this message translates to:
  /// **'حفظته'**
  String get teamRecoverySaved;

  /// No description provided for @teamRecoveryTitle.
  ///
  /// In ar, this message translates to:
  /// **'رمز الاسترداد'**
  String get teamRecoveryTitle;

  /// No description provided for @teamRenewCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز استرداد جديد'**
  String get teamRenewCode;

  /// No description provided for @teamSettingsHelp.
  ///
  /// In ar, this message translates to:
  /// **'أدوار اختيارية برموز PIN، سجل من طبع ماذا ومتى، ومزامنة المكتبة والقوالب بين الأجهزة.'**
  String get teamSettingsHelp;

  /// No description provided for @teamSettingsSection.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمون والمزامنة'**
  String get teamSettingsSection;

  /// No description provided for @teamSignIn.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get teamSignIn;

  /// No description provided for @teamSignedInAs.
  ///
  /// In ar, this message translates to:
  /// **'{name} · {role}'**
  String teamSignedInAs(String name, String role);

  /// No description provided for @teamSwitchTitle.
  ///
  /// In ar, this message translates to:
  /// **'تبديل المستخدم'**
  String get teamSwitchTitle;

  /// No description provided for @teamUnknownUser.
  ///
  /// In ar, this message translates to:
  /// **'المستخدم غير موجود.'**
  String get teamUnknownUser;

  /// No description provided for @teamUsers.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمون'**
  String get teamUsers;

  /// No description provided for @teamUsersTitle.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمون والصلاحيات'**
  String get teamUsersTitle;

  /// No description provided for @teamWhoIsUsing.
  ///
  /// In ar, this message translates to:
  /// **'من يستخدم التطبيق؟'**
  String get teamWhoIsUsing;

  /// No description provided for @teamWrongPin.
  ///
  /// In ar, this message translates to:
  /// **'رمز خاطئ. باقي {left} محاولات.'**
  String teamWrongPin(String left);

  /// No description provided for @teamYou.
  ///
  /// In ar, this message translates to:
  /// **'أنت'**
  String get teamYou;

  /// No description provided for @fileErrTooLarge.
  ///
  /// In ar, this message translates to:
  /// **'الملف أكبر من الحجم المسموح.'**
  String get fileErrTooLarge;

  /// No description provided for @fileErrDamaged.
  ///
  /// In ar, this message translates to:
  /// **'الملف تالف أو غير مكتمل. جرّب نسخة أخرى منه.'**
  String get fileErrDamaged;

  /// No description provided for @fileErrUnsupported.
  ///
  /// In ar, this message translates to:
  /// **'صيغة الملف غير مدعومة.'**
  String get fileErrUnsupported;

  /// No description provided for @fileErrNoData.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد بيانات في الملف.'**
  String get fileErrNoData;

  /// No description provided for @fileErrTooManyColumns.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأعمدة أكبر من المسموح (200).'**
  String get fileErrTooManyColumns;

  /// No description provided for @fileErrNewer.
  ///
  /// In ar, this message translates to:
  /// **'الملف من إصدار أحدث من التطبيق. حدّث التطبيق أولاً.'**
  String get fileErrNewer;

  /// No description provided for @fileErrChecksum.
  ///
  /// In ar, this message translates to:
  /// **'فشل التحقق من الملف: ربما تغيّر أو تلف أثناء النسخ.'**
  String get fileErrChecksum;

  /// No description provided for @crashTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقارير الأعطال'**
  String get crashTitle;

  /// No description provided for @crashIntro.
  ///
  /// In ar, this message translates to:
  /// **'عند حدوث خطأ غير متوقع يحفظ التطبيق تقريراً على هذا الجهاز فقط (آخر 20 تقريراً)، بعد حذف محتوى الملصقات والمسارات وعناوين IP. لا يُرسل شيء عبر الإنترنت؛ يمكنك حفظ تقرير في ملف أو نسخه لإرساله للدعم إن أردت.'**
  String get crashIntro;

  /// No description provided for @crashNone.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تقارير أعطال.'**
  String get crashNone;

  /// No description provided for @crashSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ في ملف'**
  String get crashSave;

  /// No description provided for @crashCopy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ للمشاركة'**
  String get crashCopy;

  /// No description provided for @crashCopied.
  ///
  /// In ar, this message translates to:
  /// **'نُسخ التقرير. الصقه في رسالة للدعم.'**
  String get crashCopied;

  /// No description provided for @crashClear.
  ///
  /// In ar, this message translates to:
  /// **'حذف كل التقارير'**
  String get crashClear;

  /// No description provided for @crashClearConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف كل تقارير الأعطال من هذا الجهاز؟'**
  String get crashClearConfirm;

  /// No description provided for @crashEnabled.
  ///
  /// In ar, this message translates to:
  /// **'حفظ تقارير الأعطال محلياً'**
  String get crashEnabled;

  /// No description provided for @crashEnabledHelp.
  ///
  /// In ar, this message translates to:
  /// **'بلا إنترنت وبلا بيانات شخصية. أوقفه إن لم ترغب بذلك.'**
  String get crashEnabledHelp;

  /// No description provided for @crashOpen.
  ///
  /// In ar, this message translates to:
  /// **'عرض التقارير ({count})'**
  String crashOpen(String count);

  /// No description provided for @diagnosticsSection.
  ///
  /// In ar, this message translates to:
  /// **'التشخيص'**
  String get diagnosticsSection;

  /// No description provided for @a11ySection.
  ///
  /// In ar, this message translates to:
  /// **'إمكانية الوصول'**
  String get a11ySection;

  /// No description provided for @a11yHighContrast.
  ///
  /// In ar, this message translates to:
  /// **'تباين عالٍ'**
  String get a11yHighContrast;

  /// No description provided for @a11yHighContrastHelp.
  ///
  /// In ar, this message translates to:
  /// **'ألوان أقوى وحدود أوضح وخط أعرض.'**
  String get a11yHighContrastHelp;

  /// No description provided for @a11yTextSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم النص'**
  String get a11yTextSize;

  /// No description provided for @a11yTextSystem.
  ///
  /// In ar, this message translates to:
  /// **'النظام'**
  String get a11yTextSystem;

  /// No description provided for @a11yTextHelp.
  ///
  /// In ar, this message translates to:
  /// **'«النظام» يتبع حجم خط الجهاز حتى ‎200%‎.'**
  String get a11yTextHelp;

  /// No description provided for @a11yReaderHelp.
  ///
  /// In ar, this message translates to:
  /// **'الأزرار وعناصر الملصق وطابور الطباعة لها أسماء عربية لقارئ الشاشة (TalkBack وNarrator).'**
  String get a11yReaderHelp;

  /// No description provided for @a11yPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة: ملصق سعر 58×40'**
  String get a11yPreview;

  /// No description provided for @semCanvas.
  ///
  /// In ar, this message translates to:
  /// **'لوحة الملصق، {count} عناصر'**
  String semCanvas(String count);

  /// No description provided for @semElement.
  ///
  /// In ar, this message translates to:
  /// **'{kind}: {content}'**
  String semElement(String kind, String content);

  /// No description provided for @semElementSelected.
  ///
  /// In ar, this message translates to:
  /// **'محدد'**
  String get semElementSelected;

  /// No description provided for @semQueueJob.
  ///
  /// In ar, this message translates to:
  /// **'مهمة طباعة {title}، {status}، {done} من {total}'**
  String semQueueJob(String title, String status, String done, String total);

  /// No description provided for @semElemText.
  ///
  /// In ar, this message translates to:
  /// **'نص'**
  String get semElemText;

  /// No description provided for @semElemBarcode.
  ///
  /// In ar, this message translates to:
  /// **'باركود'**
  String get semElemBarcode;

  /// No description provided for @semElemQr.
  ///
  /// In ar, this message translates to:
  /// **'رمز QR'**
  String get semElemQr;

  /// No description provided for @semElemImage.
  ///
  /// In ar, this message translates to:
  /// **'صورة'**
  String get semElemImage;

  /// No description provided for @semElemShape.
  ///
  /// In ar, this message translates to:
  /// **'شكل'**
  String get semElemShape;

  /// No description provided for @semElemLine.
  ///
  /// In ar, this message translates to:
  /// **'خط'**
  String get semElemLine;

  /// No description provided for @semElemOther.
  ///
  /// In ar, this message translates to:
  /// **'عنصر'**
  String get semElemOther;

  /// No description provided for @semCopiesLess.
  ///
  /// In ar, this message translates to:
  /// **'نسخة أقل'**
  String get semCopiesLess;

  /// No description provided for @semCopiesMore.
  ///
  /// In ar, this message translates to:
  /// **'نسخة أكثر'**
  String get semCopiesMore;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
