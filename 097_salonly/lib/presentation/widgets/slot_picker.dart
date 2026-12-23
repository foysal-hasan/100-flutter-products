import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/visit.dart';
import '../salon.dart';

/// Three-week date strip and free start times, grouped by part of the day.
class SlotPicker extends StatefulWidget {
  const SlotPicker({
    super.key,
    required this.artists,
    required this.minutes,
    required this.selected,
    required this.onSelected,
    this.ignoreVisitId,
    this.initialDay,
    this.waitlistService,
  });

  final List<Artist> artists;
  final int minutes;
  final DateTime? selected;

  /// Null when the choice is cleared by changing the day.
  final void Function(DateTime? start, Artist? artist) onSelected;
  final String? ignoreVisitId;
  final DateTime? initialDay;

  /// Offers the waitlist on full days when set.
  final SalonService? waitlistService;

  @override
  State<SlotPicker> createState() => _SlotPickerState();
}

class _SlotPickerState extends State<SlotPicker> {
  static final _days = [
    for (var i = 0; i < 21; i++)
      DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day + i,
      ),
  ];

  late DateTime _day = _firstOpenDay();

  DateTime _firstOpenDay() {
    final wanted = widget.initialDay;
    if (wanted != null && _days.any((d) => d.isSameDay(wanted))) {
      return wanted.dateOnly;
    }
    final salon = Salon.read(context);
    return _days.firstWhere(
      (d) => _slots(salon, d).isNotEmpty,
      orElse: () => _days.first,
    );
  }

  Map<DateTime, Artist> _slots(Salon salon, DateTime day) => salon.slots(
    from: widget.artists,
    day: day,
    minutes: widget.minutes,
    ignoreVisitId: widget.ignoreVisitId,
  );

  void _joinWaitlist() {
    context.read<CollectionCubit<WaitlistEntry>>().add(
      WaitlistEntry(
        id: newId(),
        serviceId: widget.waitlistService!.id,
        artistId: widget.artists.length == 1 ? widget.artists.first.id : '',
        day: _day,
      ),
    );
    context.toast('You are on the list for ${Fmt.weekday(_day)}');
  }

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final slots = _slots(salon, _day);
    final waiting = salon.waitlist.any(
      (w) => w.day.isSameDay(_day) && w.serviceId == widget.waitlistService?.id,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 78,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _days.length,
            separatorBuilder: (_, _) => const SizedBox(width: Gap.sm),
            itemBuilder: (context, i) => _DayTile(
              day: _days[i],
              selected: _days[i] == _day,
              open: _slots(salon, _days[i]).isNotEmpty,
              onTap: () {
                setState(() => _day = _days[i]);
                widget.onSelected(null, null);
              },
            ),
          ),
        ),
        const SizedBox(height: Gap.lg),
        if (slots.isEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.md,
            children: [
              Text(
                widget.artists.any((a) => a.worksOn(_day))
                    ? 'Fully booked on ${Fmt.weekday(_day)}.'
                    : widget.artists.length == 1
                    ? '${widget.artists.first.name} is off that day.'
                    : 'Nobody works that day.',
                style: context.text.bodyLarge,
              ),
              if (widget.waitlistService != null)
                OutlinedButton.icon(
                  onPressed: waiting ? null : _joinWaitlist,
                  icon: const Icon(Icons.notifications_none_rounded),
                  label: Text(
                    waiting
                        ? 'You are on the waitlist'
                        : 'Tell me if one opens',
                  ),
                ),
            ],
          )
        else
          for (final (label, from, to) in const [
            ('Morning', 0, 12),
            ('Afternoon', 12, 17),
            ('Evening', 17, 24),
          ])
            if (slots.keys.any((s) => s.hour >= from && s.hour < to)) ...[
              Text(
                label,
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Gap.sm),
              Wrap(
                spacing: Gap.sm,
                runSpacing: Gap.sm,
                children: [
                  for (final MapEntry(key: slot, value: artist)
                      in slots.entries)
                    if (slot.hour >= from && slot.hour < to)
                      ChoiceChip(
                        label: Text(
                          Fmt.time(slot),
                          style: TextStyle(
                            color: slot == widget.selected
                                ? context.colors.onPrimary
                                : context.colors.onSurface,
                          ),
                        ),
                        selected: slot == widget.selected,
                        onSelected: (_) => widget.onSelected(slot, artist),
                      ),
                ],
              ),
              const SizedBox(height: Gap.lg),
            ],
      ],
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.selected,
    required this.open,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? context.colors.onPrimary
        : open
        ? context.colors.onSurface
        : context.colors.onSurfaceVariant.withValues(alpha: 0.6);
    return Semantics(
      selected: selected,
      label: '${Fmt.weekday(day)}, ${open ? 'has free times' : 'full'}',
      excludeSemantics: true,
      child: Material(
        color: selected
            ? context.colors.primary
            : context.colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected
                ? context.colors.primary
                : context.colors.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 58,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  Fmt.pattern('EEE', day),
                  style: context.text.labelSmall?.copyWith(color: color),
                ),
                Text(
                  '${day.day}',
                  style: context.text.titleLarge?.copyWith(color: color),
                ),
                Container(
                  width: 5,
                  height: 5,
                  margin: const EdgeInsets.only(top: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: !open
                        ? Colors.transparent
                        : selected
                        ? context.colors.onPrimary
                        : context.colors.tertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
