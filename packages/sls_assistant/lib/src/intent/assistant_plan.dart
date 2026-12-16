import 'package:meta/meta.dart';

import 'intent.dart';
import 'intent_parser.dart';

enum PlanStepKind {
  createDesign,
  chooseDesign,
  importData,
  mapColumns,
  previewBatch,
  print,
  review,
}

@immutable
class PlanStep {
  const PlanStep(this.kind, this.ar, this.en);
  final PlanStepKind kind;
  final String ar, en;
}

/// The assistant's answer: what it understood and the steps it will take.
/// Nothing is executed here; printing always stops at a preview the user
/// confirms (Phase 0 gate: "preview before execution").
@immutable
class AssistantPlan {
  const AssistantPlan(this.intent, this.steps, this.confidence, {this.questions = const []});
  final AssistantIntent intent;
  final List<PlanStep> steps;
  final double confidence;

  /// What the user must still answer (Arabic).
  final List<String> questions;

  bool get understood => steps.isNotEmpty && confidence >= 0.4;
}

abstract final class AssistantPlanner {
  static AssistantPlan plan(String request, {bool hasOpenDesign = false, bool hasData = false}) {
    final (i, words) = IntentParser.parseWithStats(request);
    final steps = <PlanStep>[];
    final q = <String>[];
    final size = i.hasSize ? '${_n(i.widthMm!)}×${_n(i.heightMm!)} مم' : '50×25 مم (افتراضي)';
    final creates =
        i.actions.contains(IntentAction.create) || (i.contents.isNotEmpty && !hasOpenDesign);
    if (creates) {
      final what =
          (i.contents.isEmpty
                  ? {ContentKind.name, ContentKind.price, ContentKind.barcode}
                  : i.contents)
              .map(_ar)
              .join('، ');
      steps.add(
        PlanStep(
          PlanStepKind.createDesign,
          'إنشاء ملصق $size يحتوي: $what',
          'Create a $size label',
        ),
      );
    } else if (i.actions.contains(IntentAction.print) && !hasOpenDesign) {
      steps.add(
        const PlanStep(
          PlanStepKind.chooseDesign,
          'اختيار التصميم المراد طباعته',
          'Choose the design to print',
        ),
      );
    }
    final wantsData = i.source != null || i.copiesFromQuantity || (i.count ?? 0) > 1;
    if (wantsData) {
      if (!hasData) {
        final src = switch (i.source) {
          DataSourceKind.xlsx => 'ملف Excel',
          DataSourceKind.csv => 'ملف CSV',
          DataSourceKind.json => 'ملف JSON',
          _ => 'ملف بيانات (Excel أو CSV)',
        };
        steps.add(PlanStep(PlanStepKind.importData, 'استيراد $src', 'Import data'));
      }
      steps.add(
        const PlanStep(
          PlanStepKind.mapColumns,
          'ربط أعمدة الملف بحقول الملصق تلقائياً ومراجعتها',
          'Map columns',
        ),
      );
    }
    if (i.actions.contains(IntentAction.print)) {
      final copies = i.copiesFromQuantity ? 'حسب عمود الكمية' : '${i.copies ?? 1} نسخة لكل سجل';
      final n = i.count == null ? 'كل السجلات' : '${i.count} سجل';
      steps.add(
        PlanStep(PlanStepKind.previewBatch, 'معاينة $n × $copies مع فحص كل سجل', 'Preview batch'),
      );
      steps.add(
        const PlanStep(PlanStepKind.print, 'الطباعة بعد تأكيدك فقط', 'Print after you confirm'),
      );
      if (i.count != null && i.count! > 1 && !hasData && i.source == null) {
        q.add('من أين تأتي بيانات السجلات؟');
      }
    }
    if (i.actions.contains(IntentAction.review)) {
      steps.add(
        const PlanStep(PlanStepKind.review, 'فحص التصميم واقتراح إصلاحات', 'Review the design'),
      );
    }
    if (steps.isEmpty) {
      q.add('لم أفهم الطلب. جرّب مثلاً: «اطبع 100 ملصق من ملف الإكسل بمقاس 50×25»');
    }
    return AssistantPlan(i, steps, i.confidence(words), questions: q);
  }

  static String _n(double v) => v == v.truncateToDouble() ? v.toInt().toString() : v.toString();

  static String _ar(ContentKind k) => switch (k) {
    ContentKind.name => 'اسم المنتج',
    ContentKind.nameEn => 'الاسم الإنجليزي',
    ContentKind.price => 'السعر',
    ContentKind.barcode => 'باركود',
    ContentKind.qr => 'رمز QR',
    ContentKind.expiry => 'تاريخ الانتهاء',
    ContentKind.production => 'تاريخ الإنتاج',
    ContentKind.serial => 'رقم تسلسلي',
    ContentKind.sku => 'رمز الصنف',
    ContentKind.unit => 'الوحدة',
    ContentKind.today => 'تاريخ اليوم',
  };
}
