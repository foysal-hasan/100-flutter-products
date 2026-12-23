import 'package:newswire/core/core.dart';

class LiveBadge extends StatelessWidget {
  const LiveBadge({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    color: isActive ? context.colors.primary : context.colors.onSurfaceVariant,
    child: Text(
      isActive ? 'LIVE' : 'ENDED',
      style: context.text.labelSmall?.copyWith(
        color: isActive ? context.colors.onPrimary : context.colors.surface,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
      ),
    ),
  );
}
