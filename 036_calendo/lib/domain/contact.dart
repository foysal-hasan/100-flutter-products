import 'package:calendo/core/core.dart' show Entity, Equatable;

/// A weekly recurring commitment of a contact, in minutes from midnight.
class BusyBlock extends Equatable {
  const BusyBlock(this.weekday, this.from, this.to);

  final int weekday;
  final int from;
  final int to;

  @override
  List<Object?> get props => [weekday, from, to];
}

class Contact extends Entity {
  const Contact({
    required this.id,
    required this.name,
    required this.email,
    this.role = '',
    this.busy = const [],
  });

  @override
  final String id;
  final String name;
  final String email;
  final String role;
  final List<BusyBlock> busy;

  @override
  List<Object?> get props => [id, name, email, role, busy];
}
