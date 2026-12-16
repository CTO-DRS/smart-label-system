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
  /// **'المرحلة 1 (النواة): المحرر والقوالب والحفظ. الطباعة الفعلية تأتي في المرحلة 2.'**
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
