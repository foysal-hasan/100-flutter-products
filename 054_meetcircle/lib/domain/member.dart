import 'package:meetcircle/core/core.dart';

import 'meetup.dart';
import 'place.dart';

/// Identifier of the signed-in user in every collection.
const me = 'me';

class Member extends Entity {
  const Member({
    required this.id,
    required this.name,
    this.bio = '',
    this.area = Area.oldTown,
    this.interests = const [],
  });

  @override
  final String id;
  final String name;
  final String bio;
  final Area area;
  final List<Category> interests;

  Member copyWith({String? bio, Area? area, List<Category>? interests}) =>
      Member(
        id: id,
        name: name,
        bio: bio ?? this.bio,
        area: area ?? this.area,
        interests: interests ?? this.interests,
      );

  @override
  List<Object?> get props => [id, name, bio, area, interests];
}
