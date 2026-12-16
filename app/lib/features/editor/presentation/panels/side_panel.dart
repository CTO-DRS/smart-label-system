import 'package:flutter/material.dart';

import '../../../../designsystem/tokens.dart';
import '../../../../shared/l10n/gen/app_localizations.dart';
import '../../../assistant/presentation/review_panel.dart';
import 'inspector_panel.dart';

enum SidePanelTab { properties, review }

/// Wide-screen end panel: properties of the selection or the assistant's
/// review, switched by a segmented control.
class EditorSidePanel extends StatelessWidget {
  const EditorSidePanel({
    super.key,
    required this.designId,
    required this.tab,
    required this.onTab,
  });
  final String designId;
  final SidePanelTab tab;
  final ValueChanged<SidePanelTab> onTab;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(SlsSpace.md, SlsSpace.md, SlsSpace.md, SlsSpace.xs),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<SidePanelTab>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: SidePanelTab.properties,
                    icon: const Icon(Icons.tune_rounded, key: Key('tab-properties')),
                    label: Text(l.properties),
                  ),
                  ButtonSegment(
                    value: SidePanelTab.review,
                    icon: const Icon(Icons.auto_awesome_rounded, key: Key('tab-review')),
                    label: Text(l.review),
                  ),
                ],
                selected: {tab},
                onSelectionChanged: (s) => onTab(s.single),
              ),
            ),
          ),
          Expanded(
            child: switch (tab) {
              SidePanelTab.properties => InspectorPanel(designId: designId),
              SidePanelTab.review => ReviewPanel(designId: designId),
            },
          ),
        ],
      ),
    );
  }
}
