import 'package:petpals/core/core.dart';

import '../../domain/home_match.dart';
import '../../domain/pet.dart';
import '../pet_scope.dart';

/// Questions about the household. Used for matching and applications.
class HomeProfilePage extends StatefulWidget {
  const HomeProfilePage({super.key});

  @override
  State<HomeProfilePage> createState() => _HomeProfilePageState();
}

class _HomeProfilePageState extends State<HomeProfilePage> {
  late HomeProfile _home = context.readPets().home;

  void _save() {
    final cubit = context.read<CollectionCubit<HomeProfile>>();
    final done = _home.copyWith(isComplete: true);
    cubit.items.isEmpty ? cubit.add(done) : cubit.update(done);
    context
      ..pop<void>()
      ..toast('Matches updated');
  }

  @override
  Widget build(BuildContext context) {
    Widget toggle(
      String title,
      bool value,
      HomeProfile Function(bool on) change,
    ) => SwitchListTile(
      title: Text(title),
      value: value,
      onChanged: (on) => setState(() => _home = change(on)),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Your home')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(
            'Honest answers find the right pet. Shelters see them with your application.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SectionHeader('You live in a'),
          Row(
            spacing: Gap.sm,
            children: [
              for (final type in HomeType.values)
                Expanded(
                  child: _HomeTile(
                    type: type,
                    isSelected: type == _home.type,
                    onTap: () =>
                        setState(() => _home = _home.copyWith(type: type)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Card(
            child: Column(
              children: [
                toggle(
                  'Fenced garden',
                  _home.hasGarden,
                  (on) => _home.copyWith(hasGarden: on),
                ),
                const Divider(indent: 16),
                toggle(
                  'Children at home',
                  _home.hasKids,
                  (on) => _home.copyWith(hasKids: on),
                ),
                const Divider(indent: 16),
                toggle(
                  'You have a dog',
                  _home.hasDogs,
                  (on) => _home.copyWith(hasDogs: on),
                ),
                const Divider(indent: 16),
                toggle(
                  'You have a cat',
                  _home.hasCats,
                  (on) => _home.copyWith(hasCats: on),
                ),
                const Divider(indent: 16),
                toggle(
                  'You have cared for a pet before',
                  _home.isExperienced,
                  (on) => _home.copyWith(isExperienced: on),
                ),
              ],
            ),
          ),
          SectionHeader(
            'Home alone: ${_home.hoursAlone} ${_home.hoursAlone == 1 ? 'hour' : 'hours'} at most',
          ),
          Slider(
            value: _home.hoursAlone.toDouble(),
            max: 12,
            divisions: 12,
            label: '${_home.hoursAlone} h',
            onChanged: (v) =>
                setState(() => _home = _home.copyWith(hoursAlone: v.round())),
          ),
          const SectionHeader('Your days are'),
          SegmentedButton<Energy>(
            showSelectedIcon: false,
            segments: [
              for (final e in Energy.values)
                ButtonSegment(value: e, label: Text(e.label)),
            ],
            selected: {_home.activity},
            onSelectionChanged: (s) =>
                setState(() => _home = _home.copyWith(activity: s.first)),
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}

class _HomeTile extends StatelessWidget {
  const _HomeTile({
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  final HomeType type;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    child: AppCard(
      color: isSelected ? context.colors.primary.withValues(alpha: 0.14) : null,
      padding: const EdgeInsets.symmetric(vertical: 18),
      onTap: onTap,
      child: Center(
        child: Column(
          children: [
            Icon(
              type.icon,
              size: 32,
              color: isSelected
                  ? context.colors.primary
                  : context.colors.onSurfaceVariant,
            ),
            const SizedBox(height: Gap.sm),
            Text(type.label, style: context.text.titleSmall),
          ],
        ),
      ),
    ),
  );
}
