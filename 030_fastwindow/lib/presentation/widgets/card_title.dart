import 'package:fastwindow/core/core.dart';

import 'layout.dart';

/// Icon, title, detail and an optional control on top of a card.
class CardTitle extends StatelessWidget {
  const CardTitle({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.color,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color? color;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      TintedIcon(icon, color: color),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleMedium,
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      ?trailing,
    ],
  );
}
