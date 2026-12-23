import 'package:worldclock/core/core.dart';

import '../../domain/city.dart';
import '../../domain/meeting.dart';
import '../../domain/person.dart';
import 'common.dart';

/// Ranked start times with one dot per attendee.
class SlotSuggestions extends StatelessWidget {
  const SlotSuggestions({
    super.key,
    required this.slots,
    required this.home,
    required this.selected,
    required this.clock,
    required this.onSelected,
  });

  final List<SlotScore> slots;
  final City home;
  final DateTime selected;
  final String Function(DateTime wall) clock;
  final ValueChanged<DateTime> onSelected;

  static String _summary(SlotScore slot) {
    if (slot.working == slot.fits.length) return 'All at work';
    if (slot.asleep > 0) return '${slot.asleep} asleep';
    return '${slot.working} of ${slot.fits.length} at work';
  }

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return Text(
        'No time left on this day. Choose a later date.',
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        spacing: 10,
        children: [
          for (final slot in slots)
            _SlotCard(
              time: clock(home.timeAt(slot.start)),
              summary: _summary(slot),
              fits: slot.fits,
              isSelected: slot.start == selected,
              onTap: () => onSelected(slot.start),
            ),
        ],
      ),
    );
  }
}

class _SlotCard extends StatelessWidget {
  const _SlotCard({
    required this.time,
    required this.summary,
    required this.fits,
    required this.isSelected,
    required this.onTap,
  });

  final String time;
  final String summary;
  final List<Availability> fits;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: Ink(
      width: 124,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected
              ? context.colors.tertiary
              : context.colors.outlineVariant,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(time, style: context.text.titleLarge),
          const SizedBox(height: 2),
          Text(
            summary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            spacing: 4,
            children: [
              for (final fit in fits.take(8))
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: availabilityColor(fit),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
