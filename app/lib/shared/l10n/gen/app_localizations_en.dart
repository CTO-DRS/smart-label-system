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
      'Version 0.5.0 (pre-release): offline label design and printing for any printer. Not yet verified on real printers.';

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

  @override
  String get printers => 'Printers';

  @override
  String get printJobs => 'Print jobs';

  @override
  String get addPrinter => 'Add printer';

  @override
  String get editPrinter => 'Printer settings';

  @override
  String get noPrinters => 'No printers yet. Add your Zebra TLP 2844 to start printing.';

  @override
  String get printerName => 'Name';

  @override
  String get printerModel => 'Model';

  @override
  String get printerLanguage => 'Command language';

  @override
  String get languageRaster => 'EPL2 full image';

  @override
  String get connection => 'Connection';

  @override
  String get transportWinspool => 'Windows printer (RAW)';

  @override
  String get transportUsb => 'USB (Android)';

  @override
  String get transportTcp => 'Network (TCP 9100)';

  @override
  String get transportSerial => 'Serial (COM)';

  @override
  String get windowsPrinter => 'Windows printer name';

  @override
  String get findPrinters => 'Find printers';

  @override
  String get noneFound => 'Nothing found';

  @override
  String get host => 'IP address or host';

  @override
  String get port => 'Port';

  @override
  String get comPort => 'COM port';

  @override
  String get baudRate => 'Baud rate';

  @override
  String get usbDevice => 'USB device';

  @override
  String get dpi => 'Resolution (dpi)';

  @override
  String get maxWidthDots => 'Print head width (dots)';

  @override
  String get memoryKb => 'Image memory (KB)';

  @override
  String get mediaProfile => 'Label stock';

  @override
  String get labelWidthMm => 'Label width (mm)';

  @override
  String get labelHeightMm => 'Label height (mm)';

  @override
  String get gapMm => 'Gap / mark (mm)';

  @override
  String get mediaType => 'Media';

  @override
  String get mediaGap => 'Gap';

  @override
  String get mediaBlackMark => 'Black mark';

  @override
  String get mediaContinuous => 'Continuous';

  @override
  String get speed => 'Speed';

  @override
  String get density => 'Darkness (0–15)';

  @override
  String get direction => 'Direction';

  @override
  String get directionTop => 'Top first (ZT)';

  @override
  String get directionBottom => 'Bottom first (ZB)';

  @override
  String get offsetX => 'Horizontal offset (dots)';

  @override
  String get offsetY => 'Vertical offset (dots)';

  @override
  String get setDefault => 'Default printer';

  @override
  String get testPrint => 'Test print';

  @override
  String get calibrate => 'Calibrate (AutoSense)';

  @override
  String get configLabel => 'Print configuration';

  @override
  String get print => 'Print';

  @override
  String get printPreview => 'Print preview';

  @override
  String get copies => 'Copies';

  @override
  String get printMode => 'Mode';

  @override
  String get modeAuto => 'Hybrid (recommended)';

  @override
  String get modeFullRaster => 'Full image';

  @override
  String get previewNote =>
      'Black dots are exactly what is sent as bitmaps. Items marked native are drawn by the printer\'s own fonts and bar code generator and can look slightly different.';

  @override
  String get hardwareWarning =>
      'Printing has not been verified on a real printer yet. Check the first labels carefully.';

  @override
  String get noPrinterSelected => 'Add a printer first';

  @override
  String get reprint => 'Reprint';

  @override
  String get noJobs => 'No print jobs yet.';

  @override
  String get statusDone => 'Sent';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusSending => 'Sending';

  @override
  String get deletePrinter => 'Delete printer';

  @override
  String get required => 'Required';

  @override
  String get invalidNumber => 'Invalid number';

  @override
  String get native => 'native';

  @override
  String get bitmap => 'bitmap';

  @override
  String sentBytes(String bytes) {
    return 'Sent $bytes bytes. Check the label on the printer.';
  }

  @override
  String printFailed(String error) {
    return 'Printing failed: $error';
  }

  @override
  String planError(String message) {
    return 'Cannot print: $message';
  }

  @override
  String pathLabel(String path) {
    return 'Path: $path';
  }

  @override
  String payloadInfo(String gw, String buf, String mem) {
    return 'Bitmap data $gw B · label buffer $buf of $mem B';
  }

  @override
  String get data => 'Data';

  @override
  String get createWhat => 'What shall we make?';

  @override
  String get assistant => 'Assistant';

  @override
  String get askAssistant => 'Ask in plain words';

  @override
  String get heroTitle => 'What are we printing today?';

  @override
  String get heroSubtitle => 'Design, bind your data and print on your thermal printer in minutes.';

  @override
  String get searchHint => 'Search designs and templates…';

  @override
  String get lastDesign => 'Last design';

  @override
  String get noLastDesign => 'Your first label is waiting';

  @override
  String get printLast => 'Print last';

  @override
  String get importData => 'Import data';

  @override
  String get importDataSub => 'Excel · CSV · JSON';

  @override
  String get newLabelSub => 'Custom size in mm';

  @override
  String templatesCount(int count) {
    return '$count ready templates';
  }

  @override
  String printersCount(int count) {
    return '$count printers set up';
  }

  @override
  String get printersNone => 'No printer yet';

  @override
  String get printerUnverified => 'Connection not tested';

  @override
  String noResults(String query) {
    return 'No results for “$query”';
  }

  @override
  String get dataSources => 'Data sources';

  @override
  String get importFile => 'Import file';

  @override
  String get pasteData => 'Paste data';

  @override
  String get pasteHint => 'Paste a table copied from Excel, or CSV text';

  @override
  String get noDataSources => 'No data yet. Import an Excel/CSV file or paste a table.';

  @override
  String importFolderHint(String path) {
    return 'Put .xlsx, .csv or .json files in: $path';
  }

  @override
  String get noImportFiles => 'No files in the import folder';

  @override
  String rowsCount(int count) {
    return '$count records';
  }

  @override
  String columnsCount(int count) {
    return '$count columns';
  }

  @override
  String invalidRows(int count) {
    return '$count records with problems';
  }

  @override
  String get sourceName => 'Source name';

  @override
  String get deleteSource => 'Delete source';

  @override
  String importedRows(int count) {
    return 'Imported $count records';
  }

  @override
  String get batchPrint => 'Batch print';

  @override
  String get dataSource => 'Data source';

  @override
  String get chooseDataSource => 'Choose a data source';

  @override
  String get fieldMapping => 'Map fields to columns';

  @override
  String get unmapped => 'Not mapped';

  @override
  String get copiesPerRecord => 'Copies per record';

  @override
  String get copiesFromColumn => 'Copies from column';

  @override
  String get none => 'None';

  @override
  String get rangeFrom => 'From record';

  @override
  String get rangeTo => 'To record';

  @override
  String recordOf(int n, int total) {
    return 'Record $n of $total';
  }

  @override
  String batchSummary(int records, int labels) {
    return '$records records → $labels labels';
  }

  @override
  String get statusOk => 'OK';

  @override
  String get statusInvalid => 'Problems';

  @override
  String get statusSkipped => 'Skipped';

  @override
  String get statusBlocked => 'Blocked';

  @override
  String printLabels(int count) {
    return 'Print $count labels';
  }

  @override
  String jobsProgress(int n, int total) {
    return 'Job $n of $total';
  }

  @override
  String batchDone(int count) {
    return 'Printed $count labels';
  }

  @override
  String get nextRecord => 'Next record';

  @override
  String get prevRecord => 'Previous record';

  @override
  String get sampleData => 'Sample data';

  @override
  String get assistantTitle => 'Smart assistant';

  @override
  String get assistantHint => 'e.g. print 100 labels 50x25 from Excel with name, price and barcode';

  @override
  String get assistantOffline => 'Works offline — your request never leaves the device';

  @override
  String get understood => 'Here is what I understood';

  @override
  String get notUnderstood => 'I did not understand that yet';

  @override
  String get runPlan => 'Run the plan';

  @override
  String get previewBeforePrint => 'Nothing prints before you preview and confirm';

  @override
  String get reviewDesign => 'Review design';

  @override
  String get suggestions => 'Assistant notes';

  @override
  String get noSuggestions => 'No notes — ready to print';

  @override
  String get applyFix => 'Fix';

  @override
  String get applyAllFixes => 'Fix all';

  @override
  String get insertField => 'Insert field';

  @override
  String get systemFields => 'System fields';

  @override
  String get formatPresets => 'Format presets';

  @override
  String get previewValue => 'Preview';

  @override
  String get rulers => 'Rulers';

  @override
  String get tools => 'Tools';

  @override
  String get properties => 'Properties';

  @override
  String get emptyTemplatesSearch => 'No matching templates';

  @override
  String get createBlankSub => 'Start from scratch';

  @override
  String get mm => 'mm';

  @override
  String labelsCount(int count) {
    return '$count labels';
  }

  @override
  String confidence(int pct) {
    return 'Understood $pct%';
  }

  @override
  String get assistantSend => 'Send';

  @override
  String get assistantCreate => 'Create and open the design';

  @override
  String get assistantExample1 => 'print 100 labels 50x25 from Excel with name, price and barcode';

  @override
  String get assistantExample2 => 'design a 40x30 label with QR and Hijri expiry';

  @override
  String get assistantExample3 => 'shelf label 58x40 with name, price and serial';

  @override
  String get unbind => 'Unbind';

  @override
  String get review => 'Review';

  @override
  String reviewCount(int count) {
    return '$count notes';
  }

  @override
  String get slabelFiles => 'Label designs (.slabel)';

  @override
  String get backupFiles => 'Backups (.slbackup)';

  @override
  String get dataFiles => 'Data files (Excel / CSV / JSON)';

  @override
  String get imageFiles => 'Images (PNG / JPG)';

  @override
  String get addImage => 'Insert image';

  @override
  String get insert => 'Insert';

  @override
  String get imageOriginal => 'Original';

  @override
  String get imagePrinted => 'As printed (203 dpi)';

  @override
  String get imageUnsupported => 'Unsupported file: choose a PNG or JPG image';

  @override
  String get imageTooLarge => 'The image is larger than 20 MB';

  @override
  String get editText => 'Edit text';

  @override
  String get dragToReorder => 'Drag to reorder';

  @override
  String get transportSystem => 'System print';

  @override
  String get langTspl => 'TSPL / TSPL2 (TSC)';

  @override
  String get langEscpos => 'ESC/POS (raster)';

  @override
  String get langCpcl => 'CPCL (raster)';

  @override
  String get langSystemDriver => 'System driver (any printer)';

  @override
  String get systemDriverNote =>
      'Sends the label image through the printer\'s installed system driver. A little slower, but works with any printer that has a driver.';

  @override
  String get scanTitle => 'Find printers';

  @override
  String get scanHint =>
      'We scan installed Windows printers and USB devices and suggest a command language for each. You can always change it.';

  @override
  String get rescan => 'Scan again';

  @override
  String get scanNoneFound =>
      'No printers found. Add a network printer by IP, or scan again after connecting one.';

  @override
  String get sourceWindows => 'Windows printer';

  @override
  String get sourceUsb => 'USB';

  @override
  String get sourceNetwork => 'Network';

  @override
  String suggestedLanguage(String lang) {
    return 'Suggested: $lang';
  }

  @override
  String get confidenceHigh => 'High confidence';

  @override
  String get confidenceMedium => 'Medium confidence';

  @override
  String get confidenceLow => 'Low confidence';

  @override
  String get manualIpTitle => 'Network printer (IP)';

  @override
  String get manualIpHint => 'e.g. 192.168.1.50';

  @override
  String get continueAction => 'Continue';

  @override
  String get configureTitle => 'Set up the printer';

  @override
  String get modelPreset => 'Model preset';

  @override
  String get stockPreset => 'Label stock';

  @override
  String get customValue => 'Custom';

  @override
  String get saveStock => 'Save size to my stocks';

  @override
  String get deleteStock => 'Delete stock';

  @override
  String get stockSaved => 'Stock saved';

  @override
  String get testAndConfirm => 'Test & confirm';

  @override
  String get saveWithoutTest => 'Save without testing';

  @override
  String get didItPrint => 'Did the test label print correctly?';

  @override
  String get didItPrintHint =>
      'Check: the frame is fully on the label, the mm ruler is right, the Arabic text is clear, and the barcode and QR scan.';

  @override
  String get printedYes => 'Yes, lock this setup';

  @override
  String get printedNo => 'No';

  @override
  String get notPrintedTips =>
      'Try another language, or the system driver (works with any printer that has a driver), or change the DPI or size, then test again.';

  @override
  String get printerVerified => 'Verified';

  @override
  String get testLabelSent => 'Test label sent';

  @override
  String get manualSetup => 'Advanced manual setup';

  @override
  String get smartCreate => 'Smart create';

  @override
  String get smartCreateHint => 'Answer a few questions, we design it';

  @override
  String get wizardNext => 'Next';

  @override
  String get wizardBack => 'Back';

  @override
  String get wizardSkip => 'Skip';

  @override
  String get wizardFinish => 'Show designs';

  @override
  String wizardStep(int n, int total) {
    return 'Question $n of $total';
  }

  @override
  String get wizardPreview => 'Live preview';

  @override
  String get wizardPickVariant => 'Pick a design';

  @override
  String wizardScore(int score) {
    return 'Fit $score%';
  }

  @override
  String get wizardBest => 'Best';

  @override
  String get openInEditor => 'Open in editor';

  @override
  String get printNow => 'Print now';

  @override
  String get saveAsTemplate => 'Save as template';

  @override
  String get templateSaved => 'Saved to My templates';

  @override
  String get myTemplates => 'My templates';

  @override
  String get myTemplatesEmpty =>
      'No templates yet. Save any design as a template from Smart create.';

  @override
  String get textAnswerHint => 'Type here';

  @override
  String get priceAmount => 'Amount';

  @override
  String get barcodeValue => 'Barcode number';

  @override
  String get generateStoreCode => 'Generate in-store code';

  @override
  String barcodeFixTo(String code) {
    return 'Fix to $code';
  }

  @override
  String get barcodeLooksGood => 'Number is valid';

  @override
  String get dateValue => 'Date (yyyy-mm-dd)';

  @override
  String get calendarGregorian => 'Gregorian';

  @override
  String get calendarHijri => 'Hijri';

  @override
  String get sizeWidthMm => 'Width (mm)';

  @override
  String get sizeHeightMm => 'Height (mm)';

  @override
  String get nextStepTitle => 'Next step';

  @override
  String get checklistTitle => 'First label in 3 steps';

  @override
  String checklistProgress(int done) {
    return '$done of 3';
  }

  @override
  String get tourDone => 'Got it';

  @override
  String get dismissTip => 'Dismiss';

  @override
  String get coachShowMe => 'Show me';

  @override
  String get coachDoIt => 'Do it for me';

  @override
  String get coachNext => 'Next';

  @override
  String get help => 'Help';

  @override
  String get helpCenter => 'Help center';

  @override
  String get helpSearchHint => 'Search help…';

  @override
  String get helpNoResults => 'No results. Try another word.';

  @override
  String get guidanceSection => 'Guidance';

  @override
  String get modeBeginner => 'Beginner';

  @override
  String get modeExpert => 'Expert';

  @override
  String get modeHint => 'Expert hides teaching tips; important warnings stay.';

  @override
  String get resetTips => 'Reset tips';

  @override
  String get tipsResetDone => 'Tips will show again';

  @override
  String get noPrinterForPrint => 'Add a printer first to print';

  @override
  String get paletteTitle => 'Command palette';

  @override
  String get paletteHint => 'Type a command, page or file… (Ctrl+K)';

  @override
  String get paletteEmpty => 'No results. Try another word.';

  @override
  String get paletteActions => 'Actions';

  @override
  String get paletteGoTo => 'Go to';

  @override
  String get paletteRecentFile => 'Recent file';

  @override
  String get paletteDesign => 'Design';

  @override
  String get newLabel => 'New label';

  @override
  String get openFile => 'Open a file';

  @override
  String get printLastNone => 'You have not printed a label yet.';

  @override
  String get productLibrary => 'Product library';

  @override
  String get addPrinterAction => 'Add printer';

  @override
  String get importDataAction => 'Import data';

  @override
  String get savedNow => 'Saved';

  @override
  String get recentFiles => 'Recent files';

  @override
  String recentFileMissing(String name) {
    return 'File no longer exists: $name';
  }

  @override
  String get dropHere => 'Drop the file here';

  @override
  String dropUnsupported(String name) {
    return 'Unsupported file: $name';
  }

  @override
  String get dropImageNeedsEditor => 'Open a design, then drop the image on it.';

  @override
  String dataImportedNamed(String name) {
    return 'Imported “$name”';
  }

  @override
  String get imageAdded => 'Image added';

  @override
  String get deletedLayer => 'Element deleted';

  @override
  String deletedLayers(int n) {
    return '$n elements deleted';
  }

  @override
  String deletedPrinter(String name) {
    return 'Printer “$name” deleted';
  }

  @override
  String deletedProduct(String name) {
    return 'Product “$name” deleted';
  }

  @override
  String deletedProducts(int n) {
    return '$n products deleted';
  }

  @override
  String get recoveryTitle => 'Restore your last unsaved change?';

  @override
  String recoveryBody(String name, String time) {
    return 'The app closed before your changes to “$name” were saved ($time).';
  }

  @override
  String get recoveryRestore => 'Restore';

  @override
  String get recoveryDiscard => 'Discard';

  @override
  String get recoveryDone => 'Last change restored';

  @override
  String get units => 'Units';

  @override
  String get unitsMm => 'Millimetres';

  @override
  String get unitsInch => 'Inches';

  @override
  String get scanSection => 'Scanner & products';

  @override
  String get offLookup => 'Look up product names on Open Food Facts';

  @override
  String get offPrivacy =>
      'When on, only the bar code number (nothing else) is sent over the internet to the public Open Food Facts server to fetch the product name. Off by default; the app works fully without it.';

  @override
  String offFound(String name) {
    return 'From Open Food Facts: $name';
  }

  @override
  String get offNotFound => 'Not found on Open Food Facts';

  @override
  String get offFailed => 'Could not reach Open Food Facts';

  @override
  String get scanBarcode => 'Scan bar code with the camera';

  @override
  String get scanManual => 'Enter the number manually';

  @override
  String get scanTorch => 'Torch';

  @override
  String get scanNoCamera => 'No camera, or permission was denied. Enter the number manually.';

  @override
  String scanFoundInLibrary(String name) {
    return 'Found in the library: $name';
  }

  @override
  String get libraryEmpty => 'No products yet. Add one or import an Excel/CSV file.';

  @override
  String get librarySearch => 'Search by name, bar code or code';

  @override
  String get addProduct => 'Add product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get importProducts => 'Import products';

  @override
  String get exportProducts => 'Export CSV';

  @override
  String productsImported(int n) {
    return '$n products added';
  }

  @override
  String productsImportedSkipped(int n, int bad) {
    return '$n products added, $bad rows with errors skipped';
  }

  @override
  String productsExported(String path) {
    return 'Products exported to $path';
  }

  @override
  String selectedCount(int n) {
    return '$n selected';
  }

  @override
  String get batchFromProducts => 'Print selected';

  @override
  String get pickDesignForBatch => 'Pick the label design to print';

  @override
  String get pickProduct => 'Pick from library';

  @override
  String get fillFromProduct => 'Fill from product';

  @override
  String filledFromProduct(String name) {
    return 'Filled from “$name”';
  }

  @override
  String get nothingToFill => 'No fields match the product (name, price, bar code…)';

  @override
  String get productName => 'Product name';

  @override
  String get productSku => 'Code (SKU)';

  @override
  String get productBarcode => 'Bar code';

  @override
  String get productPrice => 'Price';

  @override
  String get productCurrency => 'Currency';

  @override
  String get productUnit => 'Unit';

  @override
  String get productExpiryDays => 'Shelf life (days)';

  @override
  String get productNotes => 'Notes';

  @override
  String get productImage => 'Picture';

  @override
  String productDuplicateBarcode(String name) {
    return 'This bar code is already used by: $name';
  }

  @override
  String get vRequired => 'This field is required';

  @override
  String get vNumber => 'Enter a valid number, e.g. 12.50';

  @override
  String get vPositive => 'Must be greater than zero';

  @override
  String get vWholeDays => 'Enter whole days between 0 and 3650';

  @override
  String get vCurrency => 'Currency is three letters, e.g. SAR';

  @override
  String get vBarcodeDigits => 'The bar code has characters that are not allowed';

  @override
  String get vBarcodeCheck => 'The last (check) digit is wrong — check the number';

  @override
  String get vTooLong => 'Text is too long';

  @override
  String vRange(String min, String max) {
    return 'Value must be between $min and $max';
  }

  @override
  String get vIp => 'Enter a valid IP address, e.g. 192.168.1.50';

  @override
  String get requiredField => 'Required field';

  @override
  String get requiredFieldHint => 'Labels will not print while this is empty';

  @override
  String requiredEmptyBlock(String names) {
    return 'Fill the required fields before printing: $names';
  }

  @override
  String requiredEmptyBatch(int n, String names) {
    return '$n records miss a required field ($names). Complete them, then print.';
  }

  @override
  String get shortcutsHelp => 'Keyboard shortcuts';

  @override
  String get camScanTitle => 'Point the camera at the bar code';

  @override
  String get camScanHint => 'Keep the bar code inside the frame; it reads automatically';

  @override
  String get printLastLabel => 'Print last label';

  @override
  String get librarySub => 'Prices and bar codes, ready';

  @override
  String get paletteSub => 'Ctrl+K — find any command';

  @override
  String get lastPrinted => 'Last printed';

  @override
  String get lanPrintViaPc => 'Print via PC';

  @override
  String get lanConnectTitle => 'Connect to the PC';

  @override
  String get lanConnectHint =>
      'On the PC open Settings → Print host and turn it on, then scan the code or type the address and PIN. Both devices must be on the same network.';

  @override
  String get lanScanQr => 'Scan the PC\'s QR code';

  @override
  String get lanHostAddress => 'PC address (IP)';

  @override
  String get lanPort => 'Port';

  @override
  String get lanPin => 'PIN (6 digits)';

  @override
  String get lanConnect => 'Connect';

  @override
  String get lanBadAddress => 'Type a valid local address (like 192.168.1.20) and a 6-digit PIN.';

  @override
  String lanConnectedTo(String name) {
    return 'Connected to $name';
  }

  @override
  String get lanDisconnect => 'Disconnect';

  @override
  String get lanChoosePrinter => 'Choose one of the PC\'s printers';

  @override
  String get lanNoPrinters => 'The PC has no printers. Add one there first.';

  @override
  String get lanSend => 'Print on the PC';

  @override
  String lanSent(String copies, String printer) {
    return 'Sent $copies copies to $printer';
  }

  @override
  String get lanBadQr => 'This code is not a print host code.';

  @override
  String get lanErrBadPin => 'Wrong PIN.';

  @override
  String get lanErrLocked => 'Too many wrong tries. Wait 5 minutes.';

  @override
  String get lanErrRateLimited => 'Too many requests. Wait a minute.';

  @override
  String get lanErrUnreachable =>
      'Can\'t reach the PC. Check both are on the same network and the print host is on.';

  @override
  String get lanErrUnauthorized => 'This phone is no longer trusted. Enter the PIN again.';

  @override
  String get lanErrTooWide => 'The label is wider than this printer\'s head.';

  @override
  String lanErrPrint(String detail) {
    return 'Printing on the PC failed: $detail';
  }

  @override
  String lanErrOther(String code) {
    return 'Connection error ($code)';
  }

  @override
  String get lanHostSection => 'Print host';

  @override
  String get lanHostSwitch => 'Share this PC\'s printers with phones on the same network';

  @override
  String get lanHostOffNote => 'Off by default. Local network only; a phone needs the PIN.';

  @override
  String get lanFirewallNote =>
      'On first start Windows Firewall may ask: allow private networks only, not public ones.';

  @override
  String get lanHostPin => 'PIN';

  @override
  String get lanNewPin => 'New PIN';

  @override
  String get lanScanFromPhone => 'On the phone: Print → Print via PC → scan the code.';

  @override
  String lanPaired(String count) {
    return 'Trusted phones: $count';
  }

  @override
  String get lanJobLog => 'Print requests';

  @override
  String get lanNoJobs => 'No requests yet.';

  @override
  String lanHostError(String error) {
    return 'Couldn\'t start the host: $error';
  }

  @override
  String get lanNoNetwork => 'This PC isn\'t on a local network.';

  @override
  String get lanApply => 'Apply';

  @override
  String get ocrTitle => 'Label from a photo';

  @override
  String get ocrLatinOnly =>
      'The “Fast Latin” engine (Google ML Kit) reads Latin letters, digits and bar codes only; Arabic is not supported by it. To read Arabic, download the Arabic pack below, or type the Arabic text in the editor.';

  @override
  String get ocrLabelSize => 'New label size';

  @override
  String get ocrTakePhoto => 'Take photo';

  @override
  String get ocrPickPhoto => 'From gallery';

  @override
  String get ocrNothing => 'No Latin text or bar code found. Try a clearer, closer photo.';

  @override
  String ocrFound(String texts, String codes) {
    return 'Found $texts text blocks and $codes codes';
  }

  @override
  String get ocrOpenEditor => 'Open in the editor to review';

  @override
  String get ocrReviewNote => 'Check every text before printing: machine reading can be wrong.';

  @override
  String get ocrDesignName => 'Label from photo';

  @override
  String get fromPhoto => 'From a photo';

  @override
  String get fromPhotoSub => 'Photograph an old label and turn it into a design';

  @override
  String get transportBluetooth => 'Bluetooth (Android)';

  @override
  String get btAddress => 'Bluetooth address (MAC)';

  @override
  String get sourceBluetooth => 'Bluetooth';

  @override
  String get btSectionTitle => 'Bluetooth printers';

  @override
  String get btSectionHint =>
      'Pair the printer in the phone\'s Bluetooth settings first (the PIN is often 0000 or 1234). Only Bluetooth Classic (SPP) is supported, not BLE printers. The suggestion comes from the device name only, so confirm it with the test label.';

  @override
  String get btNonePaired => 'No paired Bluetooth devices.';

  @override
  String get btNearbyTitle => 'Nearby (not paired)';

  @override
  String get btNoneNearby => 'No nearby Bluetooth devices found.';

  @override
  String get btSearchNearby => 'Search nearby';

  @override
  String get btSearching => 'Searching…';

  @override
  String get btProblemUnsupported => 'This device has no Bluetooth.';

  @override
  String get btProblemOff => 'Bluetooth is off. Turn it on in the phone settings, then rescan.';

  @override
  String get btProblemDenied =>
      'The app is not allowed to use nearby devices. Allow it in the app settings, then rescan.';

  @override
  String btProblemFailed(String detail) {
    return 'Bluetooth scan failed: $detail';
  }

  @override
  String btBleSkipped(int count) {
    return '$count BLE-only device(s) hidden (not supported).';
  }

  @override
  String get ocrTesseractNote =>
      'Reads Arabic, English and digits on the device, offline (Tesseract). Slower than “Fast Latin”; it can misread decorative fonts and tilted photos, and doubtful text is marked “review”.';

  @override
  String get ocrEngineTitle => 'Reading engine';

  @override
  String get ocrEngineAuto => 'Auto';

  @override
  String get ocrEngineLatin => 'Fast Latin';

  @override
  String get ocrEngineArabic => 'Arabic + English';

  @override
  String get ocrArabicPack => 'Arabic language pack';

  @override
  String ocrPackNotInstalled(String size) {
    return 'Not installed. Downloaded once, only if you ask ($size); reading then works offline. Source: official Tesseract data (Apache-2.0); every file is checksum-verified.';
  }

  @override
  String ocrPackInstalled(String size) {
    return 'Installed ($size) and works offline. “Auto” now uses it.';
  }

  @override
  String ocrPackDownload(String size) {
    return 'Download pack ($size)';
  }

  @override
  String ocrPackDownloading(String done, String total) {
    return 'Downloading… $done of $total';
  }

  @override
  String get ocrPackCancel => 'Cancel download';

  @override
  String get ocrPackRemove => 'Remove pack';

  @override
  String ocrPackFailed(String error) {
    return 'Could not download the pack ($error). Check the connection and try again.';
  }

  @override
  String get ocrPackChecksum =>
      'The downloaded file did not match its expected checksum, so it was deleted and not used. Try again.';

  @override
  String get ocrLowConfidence => 'low confidence — review';

  @override
  String ocrLowCount(String n) {
    return '$n text(s) have low confidence; review them in the editor before printing.';
  }

  @override
  String get thermalPreview => 'Thermal preview';

  @override
  String get thermalPreviewHint =>
      'Each square is one dot the print head heats. Pinch or scroll to zoom in on the dots.';

  @override
  String get thermalLegendBitmap => 'Bitmap';

  @override
  String get thermalLegendNative => 'Printer command';

  @override
  String get thermalLegendText => 'Printer font text (approximate)';

  @override
  String thermalSize(String size, String dpi) {
    return '$size dots · $dpi dpi';
  }

  @override
  String get thermalNoClip => 'Nothing falls outside the printable area.';

  @override
  String thermalClipped(String name, String dots, String edge) {
    return '“$name” loses $dots dots at $edge.';
  }

  @override
  String thermalClippedHead(String name, String dots) {
    return '“$name” runs $dots dots past the print head; that part will not print.';
  }

  @override
  String get edgeLeft => 'the left edge';

  @override
  String get edgeRight => 'the right edge';

  @override
  String get edgeTop => 'the top edge';

  @override
  String get edgeBottom => 'the bottom edge';

  @override
  String get sizeSuggestTitle => 'Best label size';

  @override
  String sizeApply(String pct) {
    return 'Apply size (scale $pct%)';
  }

  @override
  String get sizeApplied => 'Label size changed and the design scaled. You can undo.';

  @override
  String sizeSkippedWide(String n) {
    return '$n sizes left out: wider than the print head.';
  }

  @override
  String get queueTitle => 'Print queue';

  @override
  String get queueEmpty => 'No jobs in the queue. Send a batch from the batch print screen.';

  @override
  String get queueStatePending => 'Waiting';

  @override
  String get queueStatePrinting => 'Printing';

  @override
  String get queueStatePaused => 'Paused';

  @override
  String get queueStateDone => 'Done';

  @override
  String get queueStateFailed => 'Failed';

  @override
  String get queueStateCancelled => 'Cancelled';

  @override
  String queueProgress(String sent, String total, String labels) {
    return '$sent of $total rows · $labels labels';
  }

  @override
  String queueEta(String time) {
    return 'Time left (estimate): $time';
  }

  @override
  String queueEtaMinutes(String n) {
    return 'about $n min';
  }

  @override
  String get queueEtaUnderMinute => 'under a minute';

  @override
  String get queuePause => 'Pause';

  @override
  String get queueResume => 'Resume';

  @override
  String get queueCancel => 'Cancel job';

  @override
  String queueRetryFrom(String row) {
    return 'Continue from row $row';
  }

  @override
  String get queuePausing => 'Pausing after the current chunk…';

  @override
  String get queueCancelling => 'Cancelling after the current chunk…';

  @override
  String queueSkipped(String n) {
    return 'Skipped $n rows (missing data or zero copies).';
  }

  @override
  String get queueUncertainTitle => 'Did these labels print?';

  @override
  String queueUncertainBody(String from, String to, String labels) {
    return 'Sending stopped during rows $from to $to ($labels labels) and we cannot tell how many printed. Check the printer, then choose, so no label prints twice.';
  }

  @override
  String get queueNonePrinted => 'None printed — send them again';

  @override
  String get queueAllPrinted => 'All printed — continue after them';

  @override
  String get queueSomePrinted => 'Some printed — continue from row…';

  @override
  String get queueFromRowTitle => 'Continue from which row?';

  @override
  String queueFromRowHint(String from, String to) {
    return 'A row from $from to $to';
  }

  @override
  String get queueClearFinished => 'Clear finished';

  @override
  String get queueSend => 'To queue';

  @override
  String queueConfirm(String rows, String printer) {
    return '$rows rows go to the «$printer» queue in chunks. Pause or cancel from the queue screen; the queue continues after the app restarts.';
  }

  @override
  String get queueAdded => 'Job added to the print queue.';

  @override
  String queueLastError(String error) {
    return 'Last error: $error';
  }

  @override
  String get queueAppStopped => 'The app stopped while sending.';

  @override
  String get lanTrustedTitle => 'Trusted phones';

  @override
  String get lanTrustedNone =>
      'No trusted phones yet. A phone becomes trusted after entering the PIN once.';

  @override
  String get lanTrustedNote =>
      'A trusted phone prints without the PIN, even after a restart or a new PIN. Revoke any phone you do not know or no longer use.';

  @override
  String lanTrustedSince(String date) {
    return 'Trusted since $date';
  }

  @override
  String lanLastSeen(String date) {
    return 'Last request $date';
  }

  @override
  String get lanRevoke => 'Revoke';

  @override
  String get lanRevokeAll => 'Revoke all';

  @override
  String lanRevokeConfirm(String name) {
    return '«$name» will need the PIN again to print on this PC.';
  }

  @override
  String get lanErrOldClient =>
      'This phone runs an older app version. Update the app on the phone, then enter the PIN again.';

  @override
  String get lanSecurityNote =>
      'Every request is signed with the phone\'s own key (HMAC); replayed or changed requests are refused. The connection itself is not encrypted: use it on the shop\'s private network only.';

  @override
  String get updateSection => 'Updates';

  @override
  String get updateSwitch => 'Check for a new version';

  @override
  String get updateSwitchNote =>
      'Off by default. When on, it asks GitHub at most once a day at launch and sends nothing about you. Nothing is downloaded or installed automatically.';

  @override
  String get updateCheckNow => 'Check now';

  @override
  String get updateChecking => 'Checking…';

  @override
  String updateCurrent(String version) {
    return 'Current version: $version';
  }

  @override
  String get updateUpToDate => 'You have the latest version.';

  @override
  String get updateFailed => 'Could not check now (offline?). It will try again tomorrow.';

  @override
  String updateAvailable(String version) {
    return 'New version: $version';
  }

  @override
  String get updatePrerelease => 'pre-release';

  @override
  String get updateNotes => 'What\'s new';

  @override
  String updateDownload(String file) {
    return 'Download $file';
  }

  @override
  String updateDownloadSize(String mb) {
    return 'Size: $mb MB';
  }

  @override
  String get updateReleasePage => 'Release page';

  @override
  String get updateNoAsset => 'No file for this device in this release; open the release page.';

  @override
  String get updateInstallNote =>
      'After downloading, open the file yourself to install it. Compare its hash with SHA256SUMS.txt on the release page.';

  @override
  String updateLastCheck(String date) {
    return 'Last check: $date';
  }

  @override
  String get matrixQr => 'QR';

  @override
  String get matrixGs1Dm => 'GS1 DataMatrix';

  @override
  String get matrixGs1Note =>
      'Enter GS1 data in bracketed form, e.g. (01)GTIN then (17)expiry YYMMDD and (10)batch. Square symbols only.';

  @override
  String get gs1Data => 'GS1 data';

  @override
  String get expiryTitle => 'Expiry dates';

  @override
  String get expiryCheckNow => 'Check now';

  @override
  String get expiryAddBatch => 'Add batch';

  @override
  String get expiryLead => 'Alert before expiry';

  @override
  String expiryLeadDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: 'On the day only',
    );
    return '$_temp0';
  }

  @override
  String get expiryNoteAndroid =>
      'The app checks batches when it opens and on «Check now», with one notification per batch. There is no background check while the app is closed.';

  @override
  String get expiryNoteInApp =>
      'On this device alerts show in this list only (no system notifications). The app checks when it opens and on «Check now»; there is no background check.';

  @override
  String get expiryEmpty => 'No expired or expiring batches';

  @override
  String expiryExpired(int count) {
    return 'Expired ($count)';
  }

  @override
  String expirySoon(int count) {
    return 'Expiring soon ($count)';
  }

  @override
  String expiryOkCount(int count) {
    return '$count more batches valid beyond the alert window';
  }

  @override
  String expiryDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String expiryDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get expiryToday => 'expires today';

  @override
  String get expiryBatchNo => 'Batch';

  @override
  String expiryQty(int qty) {
    return 'Qty $qty';
  }

  @override
  String get expiryQtyLabel => 'Quantity (optional)';

  @override
  String get expiryDateLabel => 'Expiry date (yyyy-mm-dd)';

  @override
  String get expiryChooseProduct => 'Choose the product';

  @override
  String get expiryNeedProduct => 'Choose a product first';

  @override
  String get expiryBadDate => 'Enter the date as 2027-03-31';

  @override
  String expiryNoticeExpired(String name) {
    return 'Expired: $name';
  }

  @override
  String expiryNoticeSoon(String name) {
    return 'Expiring soon: $name';
  }

  @override
  String get expiryPermissionDenied =>
      'Notifications are not allowed. Turn them on in Android settings; this list always works.';

  @override
  String expiryNotified(int count) {
    return '$count notifications sent';
  }

  @override
  String expiryDueInApp(int count) {
    return '$count alerts in the list';
  }

  @override
  String get expiryNothingNew => 'Nothing new: every alert was already shown';

  @override
  String get galleryTitle => 'Template gallery';

  @override
  String get galleryPickTitle => 'Choose a template';

  @override
  String get galleryWizard => 'Help me choose';

  @override
  String get gallerySearch => 'Search: price, expiry, scale, pharmacy, 50×30…';

  @override
  String get galleryAllSizes => 'All sizes';

  @override
  String galleryCount(int count) {
    return '$count templates';
  }

  @override
  String get galleryEmpty => 'No templates match';

  @override
  String get galleryOpen => 'Template gallery';

  @override
  String get printWithTemplate => 'Print with template';

  @override
  String get printWithTemplateDone => 'Label prepared from the template with the product\'s data';

  @override
  String get productTemplate => 'Template for printing';

  @override
  String get productTemplateNone => 'None';

  @override
  String get productTemplatePick => 'Choose';

  @override
  String get libraryGs1 => 'GS1 bar code builder';

  @override
  String get libraryScale => 'Scale label';

  @override
  String get gs1Title => 'GS1 bar code builder';

  @override
  String get gs1FromLibrary => 'Fill from a library product';

  @override
  String get gs1Gtin => 'GTIN (01) — bar code number';

  @override
  String get gs1Expiry => 'Expiry (17) — yyyy-mm-dd';

  @override
  String get gs1Batch => 'Batch (10)';

  @override
  String get gs1Serial => 'Serial (21)';

  @override
  String get gs1Linear => 'GS1-128';

  @override
  String get gs1Note =>
      'Built per the GS1 General Specifications: 14-digit GTIN, dates as YYMMDD. Scan the printed label with a GS1-capable reader before relying on it.';

  @override
  String get gs1Copy => 'Copy';

  @override
  String get gs1Copied => 'GS1 data copied';

  @override
  String get gs1Create => 'Create label';

  @override
  String get gs1ErrGtin => 'Invalid GTIN: check the digits and the last check digit';

  @override
  String get gs1ErrBracket => 'Brackets ( ) cannot be used inside values';

  @override
  String get gs1ErrEmpty => 'Enter a GTIN or at least one field';

  @override
  String gs1ErrLength(String ai) {
    return 'Length not allowed in $ai';
  }

  @override
  String gs1ErrCharset(String ai) {
    return 'Character not allowed in $ai: use Latin letters, digits and some symbols';
  }

  @override
  String get gs1ErrDate => 'Invalid date: write it like 2027-12-31';

  @override
  String gs1ErrDuplicate(String ai) {
    return '$ai is repeated';
  }

  @override
  String get gs1ErrSyntax => 'Invalid GS1 syntax';

  @override
  String get scaleTitle => 'Scale label';

  @override
  String get scaleNote =>
      'Scale bar code layouts (prefix 20–29) differ by retailer and scale vendor; GS1 sets no single split. Enter the layout your point-of-sale system uses, as your vendor gives it; the app assumes none.';

  @override
  String get scalePrefix => 'Prefix (20–29)';

  @override
  String get scaleItemDigits => 'Item digits';

  @override
  String get scaleValueDigits => 'Weight/price digits';

  @override
  String get scaleDecimals => 'Decimals';

  @override
  String get scaleKindWeight => 'Weight';

  @override
  String get scaleKindPrice => 'Price';

  @override
  String get scalePcd => 'Weight/price check digit';

  @override
  String get scaleLayoutOk => 'Layout complete: 12 digits then the check digit';

  @override
  String get scaleErrPrefix => 'The prefix is two digits from 20 to 29';

  @override
  String get scaleErrPcd => 'With a check digit the value has 4 or 5 digits';

  @override
  String get scaleErrDecimals => 'Decimals from 0 to 5';

  @override
  String scaleErrDigits(int count) {
    return 'Digits total $count of 12 (prefix + item + check + value)';
  }

  @override
  String get scaleSave => 'Save layout';

  @override
  String get scaleSaved => 'Layout saved';

  @override
  String get scaleTry => 'Try the layout';

  @override
  String get scaleItemCode => 'Item code';

  @override
  String get scaleWeightKg => 'Weight (kg)';

  @override
  String get scalePriceSar => 'Price (SAR)';

  @override
  String get scaleUnitPrice => 'Price per kg (SAR)';

  @override
  String scaleErrValue(int item, int value) {
    return 'Item code has $item digits and the value up to $value';
  }

  @override
  String scaleTotal(String total) {
    return 'Total: $total';
  }

  @override
  String get scaleCreate => 'Create scale label';

  @override
  String get approvalApprove => 'Approve';

  @override
  String get approvalApprover => 'Supervisor or admin';

  @override
  String get approvalMaxHelp => 'Leave empty for no limit';

  @override
  String get approvalMaxLabels => 'Most labels without approval';

  @override
  String get approvalNoDesigns => 'No saved designs yet.';

  @override
  String get approvalPolicyHelp =>
      'Large operator jobs, or jobs on chosen designs, need a supervisor\'s or admin\'s PIN.';

  @override
  String get approvalPolicySwitch => 'Require approval for operator prints';

  @override
  String get approvalPolicyTitle => 'Print approval';

  @override
  String get approvalReasonTemplate => 'This design needs approval before printing.';

  @override
  String approvalReasonTooMany(String max) {
    return 'The job is over $max labels and needs approval.';
  }

  @override
  String get approvalReject => 'Reject';

  @override
  String get approvalSameDeviceNote =>
      'Approval happens on this device with a supervisor\'s or admin\'s PIN. Jobs sent to the queue wait until one of them approves on the queue screen.';

  @override
  String get approvalTemplates => 'Designs that always need approval';

  @override
  String get approvalTitle => 'Supervisor approval';

  @override
  String get auditAll => 'All events';

  @override
  String get auditEmpty => 'No events yet.';

  @override
  String get auditExport => 'Export CSV';

  @override
  String get auditLanJob => 'Print from a phone';

  @override
  String get auditPrintApproved => 'Approved a print';

  @override
  String get auditPrintDone => 'Print done';

  @override
  String get auditPrintFailed => 'Print failed';

  @override
  String get auditPrintsOnly => 'Prints only';

  @override
  String get auditSignIn => 'Signed in';

  @override
  String get auditSignInFailed => 'Wrong PIN';

  @override
  String get auditSingleUser => 'Local user';

  @override
  String get auditSync => 'Sync';

  @override
  String get auditTitle => 'Audit log';

  @override
  String get queueAddedAwaiting => 'Added to the queue, waiting for a supervisor\'s approval.';

  @override
  String queueRequestedApproved(String who, String by) {
    return 'Requested by $who · approved by $by';
  }

  @override
  String queueRequestedBy(String who) {
    return 'Requested by $who';
  }

  @override
  String get queueStateAwaiting => 'Awaiting approval';

  @override
  String get syncAllowLan => 'Allow sync from trusted devices';

  @override
  String get syncAllowLanHelp =>
      'Phones paired with this PC sync the library, designs and general settings with it.';

  @override
  String syncBadFile(String code) {
    return 'The sync file is not valid ($code).';
  }

  @override
  String syncDone(String applied, String conflicts, String failed) {
    return '$applied changes applied · $conflicts conflicts resolved by the latest edit · $failed failed';
  }

  @override
  String get syncExport => 'Export sync file';

  @override
  String get syncFiles => 'Sync files';

  @override
  String syncFolderFiles(String count) {
    return 'Read $count files from other devices.';
  }

  @override
  String get syncFolderHelp =>
      'Choose a shared folder (network or USB stick). Each device writes its file there and reads the others\'.';

  @override
  String get syncFolderTitle => 'Sync through a folder or USB';

  @override
  String get syncImport => 'Import sync file';

  @override
  String get syncIntro =>
      'The product library, batches, designs and general settings sync. When the same record changed on two devices the latest edit wins; deletes travel too.';

  @override
  String syncLanDone(String name) {
    return 'Synced with $name.';
  }

  @override
  String get syncLanHelp => 'Syncs with the PC this phone paired with in «Print via PC».';

  @override
  String get syncLanNotPaired => 'Pair with the PC first from «Print via PC».';

  @override
  String get syncLanNow => 'Sync with the PC';

  @override
  String get syncLanOff => 'Sync is not allowed on the PC. Turn it on in Settings → Sync.';

  @override
  String get syncLanTitle => 'Sync over the local network';

  @override
  String get syncNothingNew => 'Nothing new to sync.';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncPickFolder => 'Choose folder';

  @override
  String get syncSecurityNote =>
      'Never synced: users, PINs, the recovery code, device pairing secrets, printers and product pictures. The network link is not encrypted (no TLS) but every request is signed; use it on the shop\'s private network only. Sync files are not signed: import only your own devices\' files.';

  @override
  String syncSkippedFiles(String files) {
    return 'Skipped invalid files: $files';
  }

  @override
  String get syncTitle => 'Sync between devices';

  @override
  String get teamAddUser => 'Add user';

  @override
  String get teamChangePin => 'Change PIN';

  @override
  String get teamDisable => 'Turn roles off';

  @override
  String get teamDisableConfirm =>
      'All users and PINs are deleted and the app returns to a single user without a PIN. The audit log stays.';

  @override
  String get teamEnable => 'Turn roles on';

  @override
  String get teamEnableTitle => 'Create the first admin';

  @override
  String get teamForbidden => 'You don\'t have permission for this.';

  @override
  String get teamForgotAdmin => 'Forgot the admin PIN?';

  @override
  String get teamIntro =>
      'Roles are optional and off by default. The admin manages everything, the supervisor edits, prints and approves, the operator only prints. PINs themselves are never stored, only a salted hash, on this device only.';

  @override
  String get teamLastAdmin => 'At least one admin must remain.';

  @override
  String get teamLock => 'Lock';

  @override
  String teamLocked(String minutes) {
    return 'Too many attempts. Try again in $minutes min.';
  }

  @override
  String teamMakeRole(String role) {
    return 'Make $role';
  }

  @override
  String get teamName => 'Name';

  @override
  String get teamNameRequired => 'Enter a name.';

  @override
  String get teamNameTaken => 'The name is taken or not valid.';

  @override
  String teamNeedPermission(String permission) {
    return 'This page needs the «$permission» permission. Sign in as a user who has it.';
  }

  @override
  String get teamNewPin => 'New PIN';

  @override
  String get teamPin => 'PIN';

  @override
  String get teamPinAgain => 'PIN again';

  @override
  String get teamPinMismatch => 'The PINs don\'t match.';

  @override
  String get teamPinRule => '4 to 8 digits.';

  @override
  String get teamPinTrivial => 'Easy to guess (like 0000 or 1234). Choose another.';

  @override
  String get teamRecoverHelp =>
      'Type the recovery code shown when roles were turned on, then a new admin PIN. The code works once and a new one is shown.';

  @override
  String get teamRecoverReset => 'Reset admin PIN';

  @override
  String get teamRecoveryBody =>
      'Write this code down and keep it somewhere safe off the device. It is used once if the admin forgets the PIN and will not be shown again. There is no other back door: without it the app\'s data must be deleted.';

  @override
  String get teamRecoveryExplain => 'A new recovery code cancels the old one.';

  @override
  String get teamRecoverySaved => 'I saved it';

  @override
  String get teamRecoveryTitle => 'Recovery code';

  @override
  String get teamRenewCode => 'New recovery code';

  @override
  String get teamSettingsHelp =>
      'Optional roles with PINs, a log of who printed what and when, and library/template sync between devices.';

  @override
  String get teamSettingsSection => 'Users and sync';

  @override
  String get teamSignIn => 'Sign in';

  @override
  String teamSignedInAs(String name, String role) {
    return '$name · $role';
  }

  @override
  String get teamSwitchTitle => 'Switch user';

  @override
  String get teamUnknownUser => 'Unknown user.';

  @override
  String get teamUsers => 'Users';

  @override
  String get teamUsersTitle => 'Users and permissions';

  @override
  String get teamWhoIsUsing => 'Who is using the app?';

  @override
  String teamWrongPin(String left) {
    return 'Wrong PIN. $left attempts left.';
  }

  @override
  String get teamYou => 'you';

  @override
  String get fileErrTooLarge => 'The file is larger than allowed.';

  @override
  String get fileErrDamaged => 'The file is damaged or incomplete. Try another copy.';

  @override
  String get fileErrUnsupported => 'This file type is not supported.';

  @override
  String get fileErrNoData => 'No data was found in the file.';

  @override
  String get fileErrTooManyColumns => 'Too many columns (the limit is 200).';

  @override
  String get fileErrNewer => 'The file is from a newer app version. Update the app first.';

  @override
  String get fileErrChecksum =>
      'The file failed its integrity check: it may have changed or been damaged while copying.';

  @override
  String get crashTitle => 'Crash reports';

  @override
  String get crashIntro =>
      'When an unexpected error happens the app keeps a report on this device only (the last 20), with label contents, paths and IP addresses removed. Nothing is sent over the internet; you can save a report to a file or copy it for support if you choose.';

  @override
  String get crashNone => 'No crash reports.';

  @override
  String get crashSave => 'Save to file';

  @override
  String get crashCopy => 'Copy to share';

  @override
  String get crashCopied => 'Report copied. Paste it into a message to support.';

  @override
  String get crashClear => 'Delete all reports';

  @override
  String get crashClearConfirm => 'Delete all crash reports from this device?';

  @override
  String get crashEnabled => 'Keep crash reports on this device';

  @override
  String get crashEnabledHelp => 'No internet, no personal data. Turn off if you prefer.';

  @override
  String crashOpen(String count) {
    return 'View reports ($count)';
  }

  @override
  String get diagnosticsSection => 'Diagnostics';

  @override
  String get a11ySection => 'Accessibility';

  @override
  String get a11yHighContrast => 'High contrast';

  @override
  String get a11yHighContrastHelp => 'Stronger colours, clearer borders and bolder text.';

  @override
  String get a11yTextSize => 'Text size';

  @override
  String get a11yTextSystem => 'System';

  @override
  String get a11yTextHelp => '“System” follows the device text size up to 200%.';

  @override
  String get a11yReaderHelp =>
      'Buttons, label elements and the print queue have names for screen readers (TalkBack, Narrator).';

  @override
  String get a11yPreview => 'Preview: 58×40 price label';

  @override
  String semCanvas(String count) {
    return 'Label canvas, $count elements';
  }

  @override
  String semElement(String kind, String content) {
    return '$kind: $content';
  }

  @override
  String get semElementSelected => 'selected';

  @override
  String semQueueJob(String title, String status, String done, String total) {
    return 'Print job $title, $status, $done of $total';
  }

  @override
  String get semElemText => 'Text';

  @override
  String get semElemBarcode => 'Barcode';

  @override
  String get semElemQr => 'QR code';

  @override
  String get semElemImage => 'Image';

  @override
  String get semElemShape => 'Shape';

  @override
  String get semElemLine => 'Line';

  @override
  String get semElemOther => 'Element';

  @override
  String get semCopiesLess => 'One copy fewer';

  @override
  String get semCopiesMore => 'One copy more';
}
