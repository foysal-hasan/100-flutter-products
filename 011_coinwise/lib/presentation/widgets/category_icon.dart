import 'package:coinwise/core/core.dart';

import '../../domain/category.dart';

/// Icons and colours offered when creating a category.
abstract final class CategoryPalette {
  static const icons = <String, IconData>{
    'home': Icons.home_outlined,
    'basket': Icons.shopping_basket_outlined,
    'restaurant': Icons.restaurant_rounded,
    'coffee': Icons.coffee_outlined,
    'bus': Icons.directions_bus_outlined,
    'car': Icons.directions_car_outlined,
    'bolt': Icons.bolt_rounded,
    'phone': Icons.smartphone_rounded,
    'bag': Icons.shopping_bag_outlined,
    'heart': Icons.favorite_outline_rounded,
    'movie': Icons.movie_outlined,
    'game': Icons.sports_esports_outlined,
    'flight': Icons.flight_takeoff_rounded,
    'pet': Icons.pets_rounded,
    'child': Icons.child_friendly_outlined,
    'book': Icons.menu_book_rounded,
    'tools': Icons.handyman_outlined,
    'work': Icons.work_outline_rounded,
    'laptop': Icons.laptop_mac_rounded,
    'gift': Icons.card_giftcard_rounded,
    'tag': Icons.sell_outlined,
  };

  static const colors = <int>[
    0xFF0F9D77,
    0xFF27AE60,
    0xFF14B8C4,
    0xFF2D9CDB,
    0xFF4C6FFF,
    0xFF9B51E0,
    0xFFEB5794,
    0xFFEB5757,
    0xFFF2994A,
    0xFFD9A514,
    0xFF5B7C99,
    0xFF7D8590,
  ];
}

extension CategoryStyle on Category {
  Color get tone => Color(color);
  IconData get iconData => CategoryPalette.icons[icon] ?? Icons.sell_outlined;
}

/// Tinted disc with the category icon.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon(this.category, {super.key, this.size = 42});

  final Category category;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: category.tone.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(size * 0.34),
    ),
    child: Icon(category.iconData, color: category.tone, size: size * 0.48),
  );
}
