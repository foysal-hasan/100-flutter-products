import 'package:snapgrid/core/core.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.name,
    required this.bio,
    required this.home,
    required this.stats,
  });

  final String name;
  final String bio;
  final String home;

  /// Label, value and optional tap handler.
  final List<(String, int, VoidCallback?)> stats;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Avatar(name, size: 84),
          const SizedBox(width: 12),
          for (final (label, value, onTap) in stats)
            Expanded(
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      Text(Fmt.compact(value), style: context.text.titleLarge),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 14),
      Text(name, style: context.text.titleLarge),
      if (bio.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(bio, style: context.text.bodyLarge),
        ),
      if (home.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            spacing: 4,
            children: [
              Icon(
                Icons.place_outlined,
                size: 16,
                color: context.colors.onSurfaceVariant,
              ),
              Text(
                home,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
