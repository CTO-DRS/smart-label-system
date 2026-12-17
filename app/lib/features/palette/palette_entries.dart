import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../files/recent_files.dart';
import '../library/application/library_providers.dart';

/// Built-in commands (`act:` ids run code, `go:` ids open a route).
const paletteCommands = [
  PaletteEntry(
    id: 'act:new',
    titleAr: 'ملصق جديد',
    titleEn: 'New label',
    shortcut: 'Ctrl+N',
    keywords: ['فارغ', 'blank', 'create', 'انشاء', 'تصميم'],
  ),
  PaletteEntry(
    id: 'go:${Routes.create}',
    titleAr: 'إنشاء ذكي',
    titleEn: 'Smart create',
    keywords: ['معالج', 'wizard', 'اسئله', 'questions'],
  ),
  PaletteEntry(
    id: 'act:open',
    titleAr: 'افتح ملفاً',
    titleEn: 'Open a file',
    shortcut: 'Ctrl+O',
    keywords: ['slabel', 'excel', 'csv', 'استيراد', 'import'],
  ),
  PaletteEntry(
    id: 'act:printLast',
    titleAr: 'اطبع آخر ملصق',
    titleEn: 'Print last label',
    shortcut: 'Ctrl+P',
    keywords: ['طباعه', 'print', 'اخير', 'last'],
  ),
  PaletteEntry(
    id: 'act:addProduct',
    titleAr: 'أضف منتجاً',
    titleEn: 'Add product',
    keywords: ['منتج', 'صنف', 'product', 'item', 'مكتبه'],
  ),
  PaletteEntry(
    id: 'go:/printers/add',
    titleAr: 'أضف طابعة',
    titleEn: 'Add printer',
    keywords: ['طابعه', 'printer', 'تعريف'],
  ),
  PaletteEntry(
    id: 'go:${Routes.data}',
    titleAr: 'استورد بيانات',
    titleEn: 'Import data',
    keywords: ['excel', 'csv', 'بيانات', 'data', 'دفعه', 'batch'],
  ),
  PaletteEntry(
    id: 'go:${Routes.home}',
    titleAr: 'الرئيسية',
    titleEn: 'Home',
    kind: PaletteKind.route,
  ),
  PaletteEntry(
    id: 'go:${Routes.templates}',
    titleAr: 'القوالب',
    titleEn: 'Templates',
    kind: PaletteKind.route,
    keywords: ['قوالبي', 'my templates'],
  ),
  PaletteEntry(
    id: 'go:${Routes.library}',
    titleAr: 'مكتبة المنتجات',
    titleEn: 'Product library',
    kind: PaletteKind.route,
    keywords: ['منتجات', 'اصناف', 'products', 'library', 'باركود'],
  ),
  PaletteEntry(
    id: 'go:${Routes.data}',
    titleAr: 'البيانات',
    titleEn: 'Data',
    kind: PaletteKind.route,
  ),
  PaletteEntry(
    id: 'go:${Routes.printers}',
    titleAr: 'الطابعات',
    titleEn: 'Printers',
    kind: PaletteKind.route,
  ),
  PaletteEntry(
    id: 'go:/printers/jobs',
    titleAr: 'سجل الطباعة',
    titleEn: 'Print history',
    kind: PaletteKind.route,
    keywords: ['jobs', 'مهام', 'سجل'],
  ),
  PaletteEntry(
    id: 'go:${Routes.settings}',
    titleAr: 'الإعدادات',
    titleEn: 'Settings',
    kind: PaletteKind.route,
    keywords: ['لغه', 'language', 'theme', 'مظهر', 'وحده', 'units', 'نسخ احتياطي', 'backup'],
  ),
  PaletteEntry(
    id: 'go:${Routes.help}',
    titleAr: 'المساعدة',
    titleEn: 'Help',
    kind: PaletteKind.route,
    keywords: ['اختصارات', 'shortcuts', 'شرح'],
  ),
  PaletteEntry(
    id: 'go:${Routes.assistant}',
    titleAr: 'المساعد',
    titleEn: 'Assistant',
    kind: PaletteKind.route,
    keywords: ['اكتب', 'describe'],
  ),
];

/// Commands plus recent files, designs and products (newest first).
Future<List<PaletteEntry>> paletteEntries(WidgetRef ref) async {
  final files = ref.read(recentFilesProvider).value ?? const <RecentFile>[];
  final designs = await ref.read(designRepositoryProvider).watchRecent(limit: 30).first;
  final products = await ref.read(productRepositoryProvider).all();
  return [
    ...paletteCommands,
    for (final f in files)
      PaletteEntry(
        id: 'file:${f.path}',
        titleAr: f.name,
        titleEn: f.name,
        kind: PaletteKind.file,
        subtitle: f.path,
        keywords: [f.path],
        boost: 3,
      ),
    for (final d in designs)
      PaletteEntry(
        id: 'design:${d.id}',
        titleAr: d.name,
        titleEn: d.name,
        kind: PaletteKind.design,
        boost: 1,
      ),
    for (final p in products.take(200))
      PaletteEntry(
        id: 'product:${p.id}',
        titleAr: p.name,
        titleEn: p.name,
        kind: PaletteKind.product,
        subtitle: p.barcode,
        keywords: [?p.barcode, p.sku],
      ),
  ];
}
