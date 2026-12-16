import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

RectElement rect(
  String id,
  int x,
  int y, {
  int w = 1000,
  int h = 500,
  int z = 0,
  bool locked = false,
  String? group,
}) => RectElement(
  ElementCommon(
    id: id,
    frame: Frame(x: x, y: y, width: w, height: h),
    zIndex: z,
    locked: locked,
    groupId: group,
  ),
);

LabelDocument docWith(List<LabelElement> els, {List<ElementGroup> groups = const []}) =>
    LabelDocument(
      id: 'd',
      name: 'doc',
      canvas: const LabelCanvas(width: 10000, height: 5000),
      elements: els,
      groups: groups,
    );

EditorEngine engineWith(
  List<LabelElement> els, {
  List<ElementGroup> groups = const [],
  int limit = 100,
}) => EditorEngine(
  docWith(els, groups: groups),
  ids: SequentialIdGenerator(),
  historyLimit: limit,
);

Frame f(EditorEngine e, String id) => e.document.elementById(id)!.frame;
