import 'package:nestling/core/core.dart';

import '../../domain/floor_plan.dart';
import '../../domain/furniture.dart';
import 'floor_plan_view.dart';
import 'room_scene.dart';

Furniture _piece(
  String id,
  FurnitureKind kind,
  int width,
  int depth,
  int height,
  String hex,
) => Furniture(
  id: id,
  name: id,
  room: '',
  kind: kind,
  price: 0,
  material: '',
  finishes: {'only': hex},
  widthCm: width,
  depthCm: depth,
  heightCm: height,
  weightKg: 0,
  leadDays: 0,
  assemblyMinutes: 0,
  parcels: const [],
  description: '',
);

/// The same corner as a scene and as a floor plan.
class IntroArt extends StatelessWidget {
  const IntroArt({super.key});

  static final _pieces = [
    _piece('rug', FurnitureKind.rug, 240, 170, 2, 'D8C9B2'),
    _piece('chair', FurnitureKind.armchair, 78, 80, 92, 'CC8B3C'),
    _piece('sofa', FurnitureKind.sofa, 212, 92, 80, '6B7F5E'),
    _piece('lamp', FurnitureKind.floorLamp, 110, 34, 178, 'C9A24B'),
  ];

  static const _plan = RoomPlan(
    id: 'intro',
    name: '',
    widthCm: 420,
    depthCm: 300,
    budget: 0,
    door: Opening(wall: Wall.bottom, offsetCm: 20, widthCm: 80),
    window: Opening(wall: Wall.top, offsetCm: 110, widthCm: 170),
    placements: [
      Placement(id: 'a', furnitureId: 'rug', finish: 'only', x: 250, y: 160),
      Placement(id: 'b', furnitureId: 'sofa', finish: 'only', x: 240, y: 46),
      Placement(
        id: 'c',
        furnitureId: 'chair',
        finish: 'only',
        x: 372,
        y: 190,
        quarterTurns: 1,
      ),
      Placement(id: 'd', furnitureId: 'lamp', finish: 'only', x: 62, y: 24),
    ],
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: RoomScene(_pieces, radius: 28)),
        if (box.maxHeight > 300) ...[
          const SizedBox(height: Gap.lg),
          Expanded(
            child: FloorPlanView(
              plan: _plan,
              catalog: {for (final piece in _pieces) piece.id: piece},
              sizeLabel: (cm) => '$cm cm',
            ),
          ),
        ],
      ],
    ),
  );
}
