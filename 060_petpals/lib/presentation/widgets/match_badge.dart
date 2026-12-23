import 'package:petpals/core/core.dart';

import '../../domain/home_match.dart';

Color matchColor(HomeMatch match) => !match.isPossible
    ? const Color(0xFF78716C)
    : match.score >= 60
    ? const Color(0xFF0F766E)
    : const Color(0xFFB45309);

/// Solid label with the fit between a pet and the user's home.
class MatchBadge extends StatelessWidget {
  const MatchBadge(this.match, {super.key});

  final HomeMatch match;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: matchColor(match),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      match.isPossible ? '${match.score}%' : match.label,
      style: context.text.labelSmall?.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
