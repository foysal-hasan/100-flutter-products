import 'package:splitly/core/core.dart';

/// Id of the signed-in user in every group.
const me = 'me';

class Person extends Entity {
  const Person({required this.id, required this.name, this.contact = ''});

  @override
  final String id;
  final String name;

  /// Email or phone number, only for the user's own reference.
  final String contact;

  String get firstName => name.split(' ').first;

  @override
  List<Object?> get props => [id, name, contact];
}

enum GroupKind {
  trip('Trip'),
  home('Home'),
  event('Event'),
  club('Club'),
  other('Other');

  const GroupKind(this.label);

  final String label;
}
