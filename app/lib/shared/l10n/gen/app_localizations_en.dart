// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Smart Label System';

  @override
  String get home => 'Home';

  @override
  String get templates => 'Templates';

  @override
  String get settings => 'Settings';

  @override
  String get greeting => 'Hello, what are we labeling today?';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get newBlankLabel => 'Blank label';

  @override
  String get fromTemplate => 'From template';

  @override
  String get importSlabel => 'Import .slabel';

  @override
  String get backupNow => 'Back up now';

  @override
  String get recentDesigns => 'Recent designs';

  @override
  String get noDesignsYet => 'No designs yet. Start with a blank label or a template.';

  @override
  String get featuredTemplates => 'Suggested templates';

  @override
  String get seeAll => 'See all';

  @override
  String get open => 'Open';

  @override
  String get delete => 'Delete';

  @override
  String get rename => 'Rename';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Save';

  @override
  String get create => 'Create';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get deletedDesign => 'Design deleted';

  @override
  String get newLabelTitle => 'New label';

  @override
  String get labelName => 'Label name';

  @override
  String get widthMm => 'Width (mm)';

  @override
  String get heightMm => 'Height (mm)';

  @override
  String get invalidSize => 'Invalid size (width 1–104 mm)';

  @override
  String get untitled => 'Untitled label';

  @override
  String get allCategories => 'All';

  @override
  String get useTemplate => 'Use template';

  @override
  String get editor => 'Editor';

  @override
  String get addText => 'Text';

  @override
  String get addBarcode => 'Barcode';

  @override
  String get addQr => 'QR';

  @override
  String get addRect => 'Rectangle';

  @override
  String get addEllipse => 'Ellipse';

  @override
  String get addLine => 'Line';

  @override
  String get newText => 'New text';

  @override
  String get layers => 'Layers';

  @override
  String get inspector => 'Properties';

  @override
  String get grid => 'Grid';

  @override
  String get snap => 'Smart snapping';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get zoomFit => 'Fit';

  @override
  String get alignLeft => 'Align left';

  @override
  String get alignCenterH => 'Center horizontally';

  @override
  String get alignRight => 'Align right';

  @override
  String get alignTop => 'Align top';

  @override
  String get alignCenterV => 'Center vertically';

  @override
  String get alignBottom => 'Align bottom';

  @override
  String get distributeH => 'Distribute horizontally';

  @override
  String get distributeV => 'Distribute vertically';

  @override
  String get bringToFront => 'Bring to front';

  @override
  String get sendToBack => 'Send to back';

  @override
  String get bringForward => 'Bring forward';

  @override
  String get sendBackward => 'Send backward';

  @override
  String get group => 'Group';

  @override
  String get ungroup => 'Ungroup';

  @override
  String get lock => 'Lock';

  @override
  String get unlock => 'Unlock';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get copy => 'Copy';

  @override
  String get paste => 'Paste';

  @override
  String get noSelection => 'Select an element to see its properties';

  @override
  String multiSelection(int count) {
    return '$count elements selected';
  }

  @override
  String get labelSettings => 'Label settings';

  @override
  String get positionSize => 'Position & size (mm)';

  @override
  String get rotation => 'Rotation (°)';

  @override
  String get text => 'Text';

  @override
  String get fontSize => 'Font size (pt)';

  @override
  String get bold => 'Bold';

  @override
  String get italic => 'Italic';

  @override
  String get textAlign => 'Alignment';

  @override
  String get barcodeType => 'Barcode type';

  @override
  String get barcodeData => 'Barcode data';

  @override
  String get showText => 'Show text';

  @override
  String get qrData => 'QR content';

  @override
  String get strokeWidth => 'Stroke width (mm)';

  @override
  String get fill => 'Fill';

  @override
  String get cornerRadius => 'Corner radius (mm)';

  @override
  String get dataBinding => 'Data binding';

  @override
  String get fieldName => 'Field name';

  @override
  String get format => 'Format';

  @override
  String get invalidValue => 'Invalid value';

  @override
  String get invalidBarcode => 'Invalid data for this type';

  @override
  String get invalidFormat => 'Unknown format';

  @override
  String get saving => 'Saving…';

  @override
  String get saved => 'Saved';

  @override
  String get unsaved => 'Unsaved changes';

  @override
  String get saveError => 'Save failed';

  @override
  String get exportSlabel => 'Export .slabel';

  @override
  String exportedTo(String path) {
    return 'Saved to: $path';
  }

  @override
  String get barcodePreviewNote =>
      'Approximate preview — real barcode rendering arrives in Phase 2';

  @override
  String get designNotFound => 'Design not found or corrupt';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get backupRestore => 'Backup & restore';

  @override
  String get exportBackup => 'Export backup';

  @override
  String get restoreBackup => 'Restore backup';

  @override
  String get noBackups => 'No backups in the app folder';

  @override
  String restoreConfirm(int designs) {
    return 'All current data will be replaced by this backup ($designs designs). Continue?';
  }

  @override
  String get restoreDone => 'Restore completed';

  @override
  String operationFailed(String error) {
    return 'Operation failed: $error';
  }

  @override
  String backupFolder(String path) {
    return 'Files folder: $path';
  }

  @override
  String get about => 'About';

  @override
  String get aboutBody =>
      'Phase 1 (core): editor, templates and storage. Real printing arrives in Phase 2.';

  @override
  String get chooseFile => 'Choose a file';

  @override
  String noSlabelFiles(String path) {
    return 'No .slabel files in the import folder: $path';
  }

  @override
  String get importedDesign => 'Design imported';

  @override
  String elementsCount(int count) {
    return '$count elements';
  }

  @override
  String get lockedElement => 'Element is locked';

  @override
  String get visible => 'Visible';

  @override
  String get deleteElement => 'Delete element';
}
