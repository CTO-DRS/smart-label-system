import 'suggestion.dart';

/// Arabic and English text for every advisor code. `{x}` = params['x'].
const Map<String, (String, String)> _messages = {
  'label.too_wide': (
    'الملصق أعرض من رأس الطباعة ({max} مم).',
    'Label is wider than the print head ({max} mm).',
  ),
  'label.memory': (
    'حجم الملصق يحتاج {need} KB من ذاكرة الطابعة، والمتاح {have} KB.',
    'Label needs {need} KB of printer image memory; {have} KB configured.',
  ),
  'label.tiny': (
    'الملصق صغير جداً ({w}×{h} مم)؛ تحقق من المقاس.',
    'Label is very small ({w}×{h} mm); check the size.',
  ),
  'label.huge': (
    'طول الملصق {h} مم يتجاوز الحد المعتاد 279 مم للطابعة.',
    'Label length {h} mm exceeds the usual 279 mm limit.',
  ),
  'element.outside': (
    'العنصر يخرج عن حدود الملصق وسيُقص.',
    'Element extends outside the label and will be cut.',
  ),
  'element.near_edge': (
    'العنصر أقرب من {mm} مم للحافة؛ قد ينقص بسبب انزياح الورق.',
    'Element is closer than {mm} mm to the edge; media drift may clip it.',
  ),
  'text.overflow': (
    'النص لا يتسع في إطاره ({lines} أسطر مطلوبة).',
    'Text does not fit its frame ({lines} lines needed).',
  ),
  'text.too_small': (
    'حجم الخط {pt}pt صغير للطباعة الحرارية 203dpi؛ الأدنى المقترح {min}pt.',
    'Font size {pt}pt is small for 203 dpi; suggested minimum {min}pt.',
  ),
  'text.arabic_font': (
    'الخط "{font}" قد لا يحتوي حروفاً عربية؛ سيُستخدم الخط الافتراضي.',
    'Font "{font}" may lack Arabic glyphs; the default font will be used.',
  ),
  'text.arabic_ltr': (
    'نص عربي باتجاه LTR إجباري؛ استخدم الاتجاه التلقائي.',
    'Arabic text forced LTR; use automatic direction.',
  ),
  'text.raster': (
    'النص العربي يُطبع صورةً (الطابعة لا تدعم العربية داخلياً).',
    'Arabic text prints as a bitmap (the printer has no Arabic fonts).',
  ),
  'text.empty': ('عنصر نص فارغ.', 'Empty text element.'),
  'color.light': (
    'اللون فاتح؛ الطابعة الحرارية تطبع الأسود فقط وقد يختفي العنصر.',
    'Light colour: thermal printers print black only; the element may vanish.',
  ),
  'contrast.dark_on_dark': (
    'نص داكن فوق مساحة سوداء؛ لن يُقرأ.',
    'Dark text over a black fill will not be readable.',
  ),
  'overlap.text': ('نصان متداخلان.', 'Two text elements overlap.'),
  'barcode.invalid': (
    'بيانات الباركود غير صالحة ({reason}).',
    'Bar code data is invalid ({reason}).',
  ),
  'barcode.too_dense': (
    'الباركود لا يتسع: يحتاج {need} مم عرضاً على الأقل.',
    'Bar code does not fit: needs at least {need} mm width.',
  ),
  'barcode.module_small': (
    'عرض الوحدة {mm} مم ({dots} نقطة) أقل من الموصى به {min} مم؛ قد يصعب مسحه.',
    'Module {mm} mm ({dots} dots) is below the recommended {min} mm; may not scan.',
  ),
  'barcode.quiet_zone': (
    'المنطقة الهادئة {side} للباركود {have} مم والمطلوب {need} مم.',
    'Bar code {side} quiet zone is {have} mm; {need} mm required.',
  ),
  'barcode.short': (
    'ارتفاع الأعمدة {mm} مم قصير؛ يُفضّل {min} مم على الأقل.',
    'Bar height {mm} mm is short; prefer at least {min} mm.',
  ),
  'qr.module_small': (
    'وحدة QR {dots} نقطة؛ يُفضّل 3 نقاط (0.375 مم) على الأقل.',
    'QR module is {dots} dots; prefer at least 3 dots (0.375 mm).',
  ),
  'qr.too_dense': ('رمز QR لا يتسع في إطاره.', 'QR code does not fit its frame.'),
  'qr.quiet_zone': (
    'رمز QR يحتاج هامشاً 4 وحدات ({need} مم).',
    'QR code needs a 4-module margin ({need} mm).',
  ),
  'binding.sample_missing': (
    'الحقل "{field}" غير موجود في البيانات.',
    'Field "{field}" is not in the data.',
  ),
};

/// The message for [s] in Arabic (default) or English.
String adviceMessage(Suggestion s, {bool arabic = true}) {
  final pair = _messages[s.code];
  if (pair == null) return s.code;
  var t = arabic ? pair.$1 : pair.$2;
  s.params.forEach((k, v) => t = t.replaceAll('{$k}', '$v'));
  return t;
}

/// All codes with messages (for tests).
Iterable<String> get adviceCodes => _messages.keys;
