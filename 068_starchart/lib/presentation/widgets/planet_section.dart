import 'package:starchart/core/core.dart';

import '../../domain/planet.dart';
import '../cubits/settings_cubit.dart';
import '../pages/orrery_page.dart';
import '../sky_context.dart';
import 'fact_table.dart';

/// Figures, personal weight and age, and facts of a planet.
class PlanetSection extends StatefulWidget {
  const PlanetSection({super.key, required this.planet});

  final Planet planet;

  @override
  State<PlanetSection> createState() => _PlanetSectionState();
}

class _PlanetSectionState extends State<PlanetSection> {
  double _weight = 70;

  Future<void> _pickBirthday(DateTime? current) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      helpText: 'Your birthday',
      initialDate: current ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 120),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked == null || !mounted) return;
    final cubit = context.read<SkySettingsCubit>();
    await cubit.save(cubit.state.copyWith(birthday: picked));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.planet;
    final settings = context.settings;
    final now = DateTime.now();
    final position = p.positionAt(now);
    // The slider works in kilograms; pounds are only a display unit.
    String mass(double kg) => settings.isImperial
        ? '${(kg * 2.20462).toStringAsFixed(0)} lb'
        : '${kg.toStringAsFixed(1)} kg';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(p.howToSee, style: context.text.bodyLarge),
        ),
        const SectionHeader('Right now'),
        FactTable([
          (
            'Distance from Earth',
            '${Fmt.number(position.distance * 149.5979 * (settings.isImperial ? 0.621371 : 1))} million ${settings.isImperial ? 'mi' : 'km'}',
          ),
          (
            'Its light takes',
            '${(position.distance * 8.317).toStringAsFixed(0)} minutes',
          ),
          ('Magnitude', p.magnitudeAt(now).toStringAsFixed(1)),
        ]),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => context.push<void>(const OrreryPage()),
          icon: const Icon(Icons.blur_circular_rounded),
          label: const Text('See its orbit'),
        ),
        const SectionHeader('Planet facts'),
        FactTable([
          ('Diameter', settings.distance(p.diameterKm)),
          ('Average temperature', settings.temperature(p.temperature)),
          (
            'Noon to noon',
            p.dayHours > 48
                ? '${Fmt.number(p.dayHours / 24)} Earth days'
                : '${p.dayHours} hours',
          ),
          (
            'Year',
            p.yearDays > 800
                ? '${(p.yearDays / 365.25).toStringAsFixed(1)} Earth years'
                : '${Fmt.number(p.yearDays)} Earth days',
          ),
          ('Known moons', '${p.moons}'),
          ('Axis tilt', '${p.tilt} degrees'),
        ]),
        SectionHeader('You on ${p.name}'),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(mass(p.weightOf(_weight)), style: context.text.displaySmall),
              Text(
                'on the scale if you weigh ${mass(_weight)} on Earth',
                style: context.text.bodyMedium,
              ),
              Slider(
                value: _weight,
                min: 10,
                max: 150,
                divisions: 140,
                onChanged: (v) => setState(() => _weight = v),
              ),
              const Divider(height: 24),
              if (settings.birthday case final birth?) ...[
                Text(
                  '${p.ageOf(birth, now).toStringAsFixed(1)} years old',
                  style: context.text.headlineSmall,
                ),
                Text(
                  'Next birthday there: ${Fmt.date(p.nextBirthday(birth, now))}',
                  style: context.text.bodyMedium,
                ),
              ] else
                Text(
                  'Add your birthday to see your age in years of this planet.',
                  style: context.text.bodyMedium,
                ),
              TextButton(
                onPressed: () => _pickBirthday(settings.birthday),
                child: Text(
                  settings.birthday == null
                      ? 'Add birthday'
                      : 'Change birthday',
                ),
              ),
            ],
          ),
        ),
        const SectionHeader('Did you know'),
        for (final fact in p.facts)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome_rounded, size: 18, color: context.glow),
                const SizedBox(width: 12),
                Expanded(child: Text(fact, style: context.text.bodyLarge)),
              ],
            ),
          ),
      ],
    );
  }
}
