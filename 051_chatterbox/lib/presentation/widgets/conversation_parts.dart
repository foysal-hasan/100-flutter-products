import 'package:chatterbox/core/core.dart';

import '../../domain/message.dart';

/// Pinned message under the app bar; tapping it scrolls there.
class PinnedBanner extends StatelessWidget {
  const PinnedBanner({super.key, required this.message, required this.onTap});

  final Message message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceContainerLowest,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
        child: Row(
          spacing: 12,
          children: [
            Icon(
              Icons.push_pin_rounded,
              size: 18,
              color: context.colors.primary,
            ),
            Expanded(
              child: Text(
                message.preview,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class DayLabel extends StatelessWidget {
  const DayLabel(this.day, {super.key});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final label = day.isSameDay(now)
        ? 'Today'
        : day.isSameDay(DateTime(now.year, now.month, now.day - 1))
        ? 'Yesterday'
        : Fmt.weekday(day);
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 4),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: context.text.labelMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
