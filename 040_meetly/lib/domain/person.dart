import 'package:meetly/core/core.dart' show Entity;

/// Id under which the signed-in user takes part in meetings.
const myId = 'me';

class Person extends Entity {
  const Person({
    required this.id,
    required this.name,
    this.role = '',
    this.email = '',
  });

  @override
  final String id;
  final String name;
  final String role;
  final String email;

  @override
  List<Object?> get props => [id, name, role, email];
}
