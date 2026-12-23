import 'package:moodlight/core/core.dart';

enum ActivityGroup {
  people('People'),
  body('Body'),
  mind('Mind'),
  day('Day');

  const ActivityGroup(this.label);

  final String label;
}

/// Something the user did that may shape a mood.
class Activity extends Entity {
  const Activity({
    required this.id,
    required this.name,
    required this.icon,
    required this.group,
    this.isArchived = false,
  });

  @override
  final String id;
  final String name;

  /// Key of an icon known to the presentation layer.
  final String icon;
  final ActivityGroup group;

  /// Hidden from new check-ins but kept in old ones.
  final bool isArchived;

  Activity withArchived({required bool isArchived}) => Activity(
    id: id,
    name: name,
    icon: icon,
    group: group,
    isArchived: isArchived,
  );

  @override
  List<Object?> get props => [id, name, icon, group, isArchived];
}

/// Do an activity on a number of days each week.
class Goal extends Entity {
  const Goal({
    required this.id,
    required this.activityId,
    required this.perWeek,
    required this.createdAt,
  });

  @override
  final String id;
  final String activityId;

  /// Days per week, 1 to 7.
  final int perWeek;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, activityId, perWeek, createdAt];
}
