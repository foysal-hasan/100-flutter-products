import 'package:budgetbee/core/core.dart';

export 'form_kit.dart';

/// Label on the left, value on the right; tappable when [onTap] is given.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
    this.color,
    this.strong = false,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final Color? color;
  final bool strong;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        spacing: 12,
        children: [
          Text(
            label,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style:
                  (strong ? context.text.titleMedium : context.text.titleSmall)
                      ?.copyWith(color: color),
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: context.colors.onSurfaceVariant,
            ),
        ],
      ),
    ),
  );
}

/// Card whose [children] are separated by hairlines.
class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.children, this.indent = 16});

  final List<Widget> children;
  final double indent;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) Divider(indent: indent),
          child,
        ],
      ],
    ),
  );
}

class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, required this.color, this.size = 42});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(size * 0.34),
    ),
    child: Icon(icon, size: size * 0.52, color: color),
  );
}

/// Shown when a page outlives the record it displays.
class GonePage extends StatelessWidget {
  const GonePage({super.key, required this.what});

  final String what;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: EmptyState(
      icon: Icons.search_off_rounded,
      title: '$what not found',
      message: 'It may have been removed.',
      actionLabel: 'Go back',
      onAction: () => context.pop(),
    ),
  );
}

/// Explanatory strip with an icon.
class Notice extends StatelessWidget {
  const Notice(this.message, {super.key, this.icon, this.color, this.onTap});

  final String message;
  final IconData? icon;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tone = color ?? context.colors.primary;
    return Material(
      color: tone.withValues(alpha: 0.11),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            spacing: 12,
            children: [
              Icon(icon ?? Icons.info_outline_rounded, color: tone, size: 22),
              Expanded(child: Text(message, style: context.text.bodyMedium)),
              if (onTap != null) Icon(Icons.chevron_right_rounded, color: tone),
            ],
          ),
        ),
      ),
    );
  }
}
