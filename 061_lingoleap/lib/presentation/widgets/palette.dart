import 'package:lingoleap/core/core.dart';

import '../../domain/word.dart';

const gemColor = Color(0xFF2F9BFF);

/// Course units cycle through these colours.
const _unitColors = [
  Color(0xFF22C55E),
  Color(0xFF3B82F6),
  Color(0xFF9A6BFF),
  Color(0xFFFF7A59),
  Color(0xFF14B8A6),
];

Color unitColor(int number) => _unitColors[(number - 1) % _unitColors.length];

/// Text colour with enough contrast on [background].
Color inkOn(Color background) => background.computeLuminance() > 0.30
    ? const Color(0xFF10241A)
    : Colors.white;

Color strengthColor(BuildContext context, Strength strength) =>
    switch (strength) {
      Strength.unseen => context.colors.onSurfaceVariant,
      Strength.learning => context.colors.tertiary,
      Strength.familiar => const Color(0xFF84B816),
      Strength.strong => context.colors.primary,
      Strength.mastered => gemColor,
    };

IconData courseIcon(String name) => switch (name) {
  'wave' => Icons.waving_hand_rounded,
  'people' => Icons.people_rounded,
  'food' => Icons.bakery_dining_rounded,
  'pets' => Icons.pets_rounded,
  'city' => Icons.location_city_rounded,
  'train' => Icons.train_rounded,
  'coffee' => Icons.coffee_rounded,
  'bag' => Icons.shopping_bag_rounded,
  'home' => Icons.family_restroom_rounded,
  'clock' => Icons.schedule_rounded,
  'sun' => Icons.wb_sunny_rounded,
  'music' => Icons.music_note_rounded,
  'house' => Icons.cottage_rounded,
  'palette' => Icons.palette_rounded,
  'routine' => Icons.self_improvement_rounded,
  'health' => Icons.favorite_rounded,
  'map' => Icons.signpost_rounded,
  'hotel' => Icons.luggage_rounded,
  'restaurant' => Icons.restaurant_rounded,
  'plane' => Icons.flight_takeoff_rounded,
  _ => Icons.star_rounded,
};
