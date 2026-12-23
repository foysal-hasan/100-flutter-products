import 'package:stockroom/core/core.dart';

import 'tone_pill.dart';

export 'setting_rows.dart';

/// `1 item`, `3 items`.
String plural(int count, String one, [String? many]) =>
    '${Fmt.number(count)} ${count == 1 ? one : many ?? '${one}s'}';

/// Card of rows separated by hairlines.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const Divider(),
          child,
        ],
      ],
    ),
  );
}

class DetailRow extends StatelessWidget {
  const DetailRow(
    this.label,
    this.value, {
    super.key,
    this.strong = false,
    this.color,
  });

  final String label;
  final String value;
  final bool strong;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(
      spacing: 12,
      children: [
        Text(
          label,
          style: context.text.bodyMedium?.copyWith(
            color: strong ? null : context.colors.onSurfaceVariant,
            fontWeight: strong ? FontWeight.w700 : null,
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (strong ? context.text.titleMedium : context.text.titleSmall)
                ?.copyWith(
                  color: color,
                  fontWeight: strong ? FontWeight.w700 : null,
                ),
          ),
        ),
      ],
    ),
  );
}

/// Secondary text.
class Muted extends StatelessWidget {
  const Muted(this.text, {super.key, this.maxLines, this.center = false});

  final String text;
  final int? maxLines;
  final bool center;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    textAlign: center ? TextAlign.center : null,
    style: context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );
}

/// Dense list row with a title, a subtitle and trailing content.
class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.subtitleColor,
    this.titleLines = 1,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? subtitleColor;
  final int titleLines;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: titleLines,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: subtitleColor ?? context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 10), trailing!],
          ],
        ),
      ),
    ),
  );
}

/// Rounded square icon used at the start of rows.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.color, this.size = 38});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tone = context.legible(color ?? context.colors.primary);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.26),
      ),
      child: Icon(icon, size: size * 0.53, color: tone),
    );
  }
}

/// Label, value and proportional bar.
class ShareRow extends StatelessWidget {
  const ShareRow({
    super.key,
    required this.label,
    required this.value,
    required this.share,
    this.color,
  });

  final String label;
  final String value;
  final double share;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tone = context.legible(color ?? context.colors.primary);
    return Column(
      spacing: 6,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium,
              ),
            ),
            Text(value, style: context.text.titleSmall),
          ],
        ),
        LinearProgressIndicator(
          value: share.clamp(0.0, 1.0),
          minHeight: 7,
          borderRadius: BorderRadius.circular(4),
          color: tone,
          backgroundColor: tone.withValues(alpha: 0.14),
        ),
      ],
    );
  }
}

class Legend extends StatelessWidget {
  const Legend(this.label, this.color, {super.key});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      Text(label, style: context.text.bodySmall),
    ],
  );
}

/// Tinted message with an icon.
class Callout extends StatelessWidget {
  const Callout(this.text, {super.key, required this.icon, this.color});

  final String text;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tone = context.legible(color ?? context.colors.primary);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Icon(icon, size: 20, color: tone),
          Expanded(child: Text(text, style: context.text.bodyMedium)),
        ],
      ),
    );
  }
}
