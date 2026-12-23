import 'package:quizarena/core/core.dart';

import '../../domain/question.dart';

const coinColor = Color(0xFFFACC15);
const goodColor = Color(0xFF22C55E);
const badColor = Color(0xFFEF4444);
const arenaPurple = Color(0xFF7E22CE);

extension CategoryStyle on QuizCategory {
  Color get color => switch (this) {
    QuizCategory.science => const Color(0xFF0D9488),
    QuizCategory.geography => const Color(0xFF2563EB),
    QuizCategory.history => const Color(0xFFB45309),
    QuizCategory.arts => const Color(0xFFDB2777),
    QuizCategory.sports => const Color(0xFFDC2626),
    QuizCategory.technology => const Color(0xFF6D28D9),
  };

  IconData get icon => switch (this) {
    QuizCategory.science => Icons.science_rounded,
    QuizCategory.geography => Icons.public_rounded,
    QuizCategory.history => Icons.account_balance_rounded,
    QuizCategory.arts => Icons.palette_rounded,
    QuizCategory.sports => Icons.sports_basketball_rounded,
    QuizCategory.technology => Icons.memory_rounded,
  };
}

/// Colour and icon of a category, or of a mixed round.
Color categoryColor(QuizCategory? category) => category?.color ?? arenaPurple;
IconData categoryIcon(QuizCategory? category) =>
    category?.icon ?? Icons.shuffle_rounded;

/// Accent that stays readable on dark and light surfaces.
Color readable(BuildContext context, Color color) =>
    context.colors.brightness == Brightness.dark
    ? Color.lerp(color, Colors.white, 0.42)!
    : color.computeLuminance() > 0.25
    ? Color.lerp(color, Colors.black, 0.42)!
    : color;

class CategoryBadge extends StatelessWidget {
  const CategoryBadge(this.category, {super.key, this.size = 44});

  final QuizCategory? category;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: categoryColor(category),
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: Icon(categoryIcon(category), color: Colors.white, size: size * 0.54),
  );
}
