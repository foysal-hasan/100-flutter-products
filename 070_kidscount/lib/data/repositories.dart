import 'package:kidscount/core/core.dart';

import '../domain/level.dart';
import '../domain/player.dart';
import '../domain/session.dart';
import '../domain/skill.dart';
import '../domain/sticker.dart';

RestRepository<Player> playerRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/players',
  fromJson: (json) => Player(
    id: json['id'] as String,
    name: json['name'] as String,
    animal: Animal.values.byName(json['animal'] as String),
    age: json['age'] as int,
  ),
  toJson: (p) => {
    'id': p.id,
    'name': p.name,
    'animal': p.animal.name,
    'age': p.age,
  },
);

RestRepository<Level> levelRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/levels',
  fromJson: (json) => Level(
    id: json['id'] as String,
    number: json['number'] as int,
    world: World.values.byName(json['world'] as String),
    skill: Skill.values.byName(json['skill'] as String),
    max: json['max'] as int,
    variant: json['variant'] as int? ?? 0,
  ),
  toJson: (l) => {
    'id': l.id,
    'number': l.number,
    'world': l.world.name,
    'skill': l.skill.name,
    'max': l.max,
    'variant': l.variant,
  },
);

RestRepository<Session> sessionRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/sessions',
  fromJson: (json) => Session(
    id: json['id'] as String,
    playerId: json['playerId'] as String,
    levelId: json['levelId'] as String?,
    skill: Skill.values.byName(json['skill'] as String),
    correct: json['correct'] as int,
    total: json['total'] as int,
    seconds: json['seconds'] as int,
    playedAt: DateTime.parse(json['playedAt'] as String),
    mistakes: (json['mistakes'] as List<dynamic>? ?? const []).cast<String>(),
  ),
  toJson: (s) => {
    'id': s.id,
    'playerId': s.playerId,
    'levelId': s.levelId,
    'skill': s.skill.name,
    'correct': s.correct,
    'total': s.total,
    'seconds': s.seconds,
    'playedAt': s.playedAt.toIso8601String(),
    'mistakes': s.mistakes,
  },
);

RestRepository<OwnedSticker> stickerRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/stickers',
  fromJson: (json) => OwnedSticker(
    id: json['id'] as String,
    playerId: json['playerId'] as String,
    stickerId: json['stickerId'] as String,
    x: (json['x'] as num?)?.toDouble(),
    y: (json['y'] as num?)?.toDouble(),
    scale: (json['scale'] as num?)?.toDouble() ?? 1,
  ),
  toJson: (s) => {
    'id': s.id,
    'playerId': s.playerId,
    'stickerId': s.stickerId,
    'x': s.x,
    'y': s.y,
    'scale': s.scale,
  },
);
