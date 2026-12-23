import 'package:newswire/core/core.dart';

/// A member of the newsroom. The name doubles as the identity that articles
/// refer to.
class Reporter extends Entity {
  const Reporter({
    required this.id,
    required this.role,
    required this.base,
    required this.bio,
  });

  @override
  final String id;
  final String role;
  final String base;
  final String bio;

  String get name => id;

  @override
  List<Object?> get props => [id, role, base, bio];
}
