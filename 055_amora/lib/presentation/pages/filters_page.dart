import 'package:amora/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/profile.dart';
import '../cubits/amora_settings_cubit.dart';
import '../cubits/people_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/lookups.dart';

/// Who appears in Discover, with a live count.
class FiltersPage extends StatelessWidget {
  const FiltersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<AmoraSettingsCubit>();
    final p = cubit.state.preferences;
    final isMetric = cubit.state.isMetric;
    final count = deckFor(
      context.watch<PeopleCubit>().items,
      p,
      context.watchMe(),
      isBlocked: context.watch<SafetyCubit>().isBlocked,
    ).length;

    /// Toggles [value], keeping at least one choice.
    Set<T> toggle<T>(Set<T> set, T value) => set.contains(value)
        ? (set.length == 1 ? set : ({...set}..remove(value)))
        : {...set, value};

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filters'),
        actions: [
          TextButton(
            onPressed: p == const Preferences()
                ? null
                : () => cubit.setPreferences(const Preferences()),
            child: const Text('Reset'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: () => context.pop(),
            child: Text(
              count == 0
                  ? 'Nobody fits right now'
                  : count == 1
                  ? 'See 1 person'
                  : 'See $count people',
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          const SectionHeader('Show me', padding: EdgeInsets.only(bottom: 10)),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final gender in Gender.values)
                _Choice(
                  label: gender.plural,
                  isSelected: p.genders.contains(gender),
                  onTap: () => cubit.setPreferences(
                    p.copyWith(genders: toggle(p.genders, gender)),
                  ),
                ),
            ],
          ),
          SectionHeader('Age ${p.minAge} to ${p.maxAge}'),
          RangeSlider(
            values: RangeValues(p.minAge.toDouble(), p.maxAge.toDouble()),
            min: minimumAge.toDouble(),
            max: maximumAge.toDouble(),
            onChanged: (v) => cubit.setPreferences(
              p.copyWith(minAge: v.start.round(), maxAge: v.end.round()),
            ),
          ),
          SectionHeader(
            isMetric
                ? 'Within ${p.maxDistanceKm} km'
                : 'Within ${(p.maxDistanceKm / 1.609344).round()} miles',
          ),
          Slider(
            value: p.maxDistanceKm.toDouble(),
            min: 2,
            max: 80,
            onChanged: (v) =>
                cubit.setPreferences(p.copyWith(maxDistanceKm: v.round())),
          ),
          const SectionHeader('Looking for'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final intention in Intention.values)
                _Choice(
                  label: intention.label,
                  isSelected: p.intentions.contains(intention),
                  onTap: () => cubit.setPreferences(
                    p.copyWith(intentions: toggle(p.intentions, intention)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('At least one shared interest'),
            value: p.needsSharedInterest,
            onChanged: (on) =>
                cubit.setPreferences(p.copyWith(needsSharedInterest: on)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Verified people only'),
            value: p.onlyVerified,
            onChanged: (on) =>
                cubit.setPreferences(p.copyWith(onlyVerified: on)),
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(label),
    labelStyle: TextStyle(
      color: isSelected ? context.colors.onPrimary : context.colors.onSurface,
    ),
    selected: isSelected,
    onSelected: (_) => onTap(),
  );
}
