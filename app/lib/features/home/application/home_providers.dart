import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/design_repository.dart';

final recentDesignsProvider = StreamProvider.autoDispose<List<DesignSummary>>(
  (ref) => ref.watch(designRepositoryProvider).watchRecent(limit: 30),
);

/// One suggested template per category for the dashboard.
final featuredTemplatesProvider = Provider<List<LabelTemplate>>(
  (ref) => [for (final c in TemplateCatalog.categories) TemplateCatalog.inCategory(c.key).first],
);
