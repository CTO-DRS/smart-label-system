import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/queue_providers.dart';

/// The number of unfinished print-queue jobs on top of [child].
class QueueBadge extends ConsumerWidget {
  const QueueBadge({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(queueOpenCountProvider);
    return Badge(
      key: n > 0 ? const Key('queue-badge') : null,
      isLabelVisible: n > 0,
      label: Text('$n'),
      child: child,
    );
  }
}
