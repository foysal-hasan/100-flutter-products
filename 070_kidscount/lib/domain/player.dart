import 'package:kidscount/core/core.dart';

enum Animal {
  fox('Fox'),
  bear('Bear'),
  cat('Cat'),
  rabbit('Rabbit'),
  frog('Frog'),
  panda('Panda'),
  lion('Lion'),
  mouse('Mouse');

  const Animal(this.label);
  final String label;
}

/// A child who plays on this device.
class Player extends Entity {
  const Player({
    required this.id,
    required this.name,
    required this.animal,
    required this.age,
  });

  @override
  final String id;

  /// First name or nickname.
  final String name;
  final Animal animal;
  final int age;

  static const minAge = 3;
  static const maxAge = 8;

  @override
  List<Object?> get props => [id, name, animal, age];
}
