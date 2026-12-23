import 'package:nestling/core/core.dart';

import '../domain/floor_plan.dart';

Opening _openingFromJson(Json json) => Opening(
  wall: Wall.values.byName(json['wall'] as String),
  offsetCm: (json['offsetCm'] as num).toDouble(),
  widthCm: (json['widthCm'] as num).toDouble(),
);

Json _openingToJson(Opening opening) => {
  'wall': opening.wall.name,
  'offsetCm': opening.offsetCm,
  'widthCm': opening.widthCm,
};

RoomPlan roomPlanFromJson(Json json) => RoomPlan(
  id: json['id'] as String,
  name: json['name'] as String,
  widthCm: (json['widthCm'] as num).toInt(),
  depthCm: (json['depthCm'] as num).toInt(),
  budget: (json['budget'] as num).toDouble(),
  door: _openingFromJson(json['door'] as Json),
  window: _openingFromJson(json['window'] as Json),
  placements: [
    for (final item in (json['placements'] as List<dynamic>).cast<Json>())
      Placement(
        id: item['id'] as String,
        furnitureId: item['furnitureId'] as String,
        finish: item['finish'] as String,
        x: (item['x'] as num).toDouble(),
        y: (item['y'] as num).toDouble(),
        quarterTurns: (item['quarterTurns'] as num).toInt(),
      ),
  ],
);

Json roomPlanToJson(RoomPlan plan) => {
  'id': plan.id,
  'name': plan.name,
  'widthCm': plan.widthCm,
  'depthCm': plan.depthCm,
  'budget': plan.budget,
  'door': _openingToJson(plan.door),
  'window': _openingToJson(plan.window),
  'placements': [
    for (final item in plan.placements)
      {
        'id': item.id,
        'furnitureId': item.furnitureId,
        'finish': item.finish,
        'x': item.x,
        'y': item.y,
        'quarterTurns': item.quarterTurns,
      },
  ],
};
