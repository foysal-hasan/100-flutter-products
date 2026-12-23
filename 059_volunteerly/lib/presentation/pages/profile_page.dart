import 'package:volunteerly/core/core.dart';

import '../../domain/matching.dart';
import '../../domain/opportunity.dart';
import '../field_scope.dart';

/// Causes, skills and free time used to rank activities.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _save(BuildContext context, VolunteerProfile next) {
    final cubit = context.read<CollectionCubit<VolunteerProfile>>();
    cubit.items.isEmpty ? cubit.add(next) : cubit.update(next);
  }

  /// Copy of [set] with [value] flipped.
  static Set<T> _flip<T>(Set<T> set, T value) =>
      set.contains(value) ? ({...set}..remove(value)) : {...set, value};

  @override
  Widget build(BuildContext context) {
    final profile = context.watchField().profile;
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('What suits you')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(
            'We rank activities with this. Changes save themselves.',
            style: muted,
          ),
          const SectionHeader('Causes you care about'),
          _Chips<Cause>(
            values: Cause.values,
            selected: profile.causes,
            labelOf: (c) => c.label,
            onTap: (c) => _save(
              context,
              profile.copyWith(causes: _flip(profile.causes, c)),
            ),
          ),
          const SectionHeader('Skills'),
          _Chips<Skill>(
            values: Skill.values,
            selected: profile.skills,
            labelOf: (s) => s.label,
            onTap: (s) => _save(
              context,
              profile.copyWith(skills: _flip(profile.skills, s)),
            ),
          ),
          const SectionHeader('When you are free'),
          _WeekGrid(
            slots: profile.slots,
            onTap: (slot) => _save(
              context,
              profile.copyWith(slots: _flip(profile.slots, slot)),
            ),
          ),
          SectionHeader('Up to ${profile.maxDistanceKm.round()} km away'),
          Slider(
            value: profile.maxDistanceKm,
            min: 1,
            max: 30,
            divisions: 29,
            label: '${profile.maxDistanceKm.round()} km',
            onChanged: (km) =>
                _save(context, profile.copyWith(maxDistanceKm: km)),
          ),
        ],
      ),
    );
  }
}

class _Chips<T> extends StatelessWidget {
  const _Chips({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onTap,
  });

  final List<T> values;
  final Set<T> selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onTap;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Gap.sm,
    runSpacing: Gap.xs,
    children: [
      for (final v in values)
        FilterChip(
          label: Text(
            labelOf(v),
            style: TextStyle(
              color: selected.contains(v)
                  ? context.colors.onPrimary
                  : context.colors.onSurface,
            ),
          ),
          selected: selected.contains(v),
          onSelected: (_) => onTap(v),
        ),
    ],
  );
}

/// Days across, parts of the day down.
class _WeekGrid extends StatelessWidget {
  const _WeekGrid({required this.slots, required this.onTap});

  final Set<Slot> slots;
  final ValueChanged<Slot> onTap;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          const SizedBox(width: 76),
          for (final day in _days)
            Expanded(
              child: Text(
                day,
                textAlign: TextAlign.center,
                style: context.text.labelSmall,
              ),
            ),
        ],
      ),
      const SizedBox(height: 6),
      for (final part in DayPart.values)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              SizedBox(
                width: 76,
                child: Text(part.label, style: context.text.labelMedium),
              ),
              for (var day = 1; day <= 7; day++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: _SlotCell(
                      label: '${_days[day - 1]} ${part.label.toLowerCase()}',
                      isOn: slots.contains((weekday: day, part: part)),
                      onTap: () => onTap((weekday: day, part: part)),
                    ),
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}

class _SlotCell extends StatelessWidget {
  const _SlotCell({
    required this.label,
    required this.isOn,
    required this.onTap,
  });

  final String label;
  final bool isOn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: isOn,
    label: label,
    child: Material(
      color: isOn ? context.colors.primary : context.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isOn ? context.colors.primary : context.colors.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 40,
          child: isOn
              ? Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: context.colors.onPrimary,
                )
              : null,
        ),
      ),
    ),
  );
}
