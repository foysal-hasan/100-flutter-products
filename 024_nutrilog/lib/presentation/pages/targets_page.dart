import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/macro_style.dart';
import 'goal_wizard_page.dart';

/// Fine-tunes macro targets; changes apply from today.
class TargetsPage extends StatefulWidget {
  const TargetsPage({super.key});

  /// Stores [macros] as the targets from today on.
  static void save(BuildContext context, Macros macros) {
    final cubit = context.read<CollectionCubit<Targets>>();
    final targets = Targets(from: DateTime.now().dateOnly, macros: macros);
    cubit.byId(targets.id) == null ? cubit.add(targets) : cubit.update(targets);
    context.toast('New targets apply from today');
  }

  @override
  State<TargetsPage> createState() => _TargetsPageState();
}

class _TargetsPageState extends State<TargetsPage> {
  Macros? _edited;

  @override
  Widget build(BuildContext context) {
    final current = context.watchDiary().targetOn(DateTime.now());
    final m = _edited ?? current;
    void set({double? protein, double? carbs, double? fat}) => setState(
      () => _edited = Macros(
        protein: protein ?? m.protein,
        carbs: carbs ?? m.carbs,
        fat: fat ?? m.fat,
      ),
    );
    final history = [...context.watch<CollectionCubit<Targets>>().items]
      ..sort((a, b) => b.from.compareTo(a.from));
    return Scaffold(
      appBar: AppBar(title: const Text('Daily targets')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(context.energy(m.calories), style: context.text.displaySmall),
          const SizedBox(height: Gap.sm),
          MacroBar(m, height: 12),
          const SizedBox(height: Gap.lg),
          AppCard(
            onTap: () => context.push<void>(const GoalWizardPage()),
            child: Row(
              children: [
                Icon(Icons.calculate_outlined, color: context.colors.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Work it out for me',
                        style: context.text.titleMedium,
                      ),
                      Text(
                        'From your body, activity and pace',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          _MacroSlider(
            label: 'Protein',
            value: m.protein,
            max: 300,
            color: proteinColor,
            onChanged: (v) => set(protein: v),
          ),
          _MacroSlider(
            label: 'Carbs',
            value: m.carbs,
            max: 500,
            color: carbsColor,
            onChanged: (v) => set(carbs: v),
          ),
          _MacroSlider(
            label: 'Fat',
            value: m.fat,
            max: 200,
            color: fatColor,
            onChanged: (v) => set(fat: v),
          ),
          FilledButton(
            onPressed: m == current
                ? null
                : () {
                    TargetsPage.save(context, m);
                    setState(() => _edited = null);
                  },
            child: const Text('Save targets'),
          ),
          const SectionHeader('Earlier targets'),
          for (final t in history)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.energy(t.macros.calories)),
              subtitle: Text(macroLine(t.macros)),
              trailing: Text('from ${Fmt.dayMonth(t.from)}'),
            ),
        ],
      ),
    );
  }
}

class _MacroSlider extends StatelessWidget {
  const _MacroSlider({
    required this.label,
    required this.value,
    required this.max,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double max;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: context.text.titleMedium)),
              Text('${value.round()} g', style: context.text.titleLarge),
            ],
          ),
          Slider(
            value: value.clamp(10, max),
            min: 10,
            max: max,
            activeColor: color,
            onChanged: (v) => onChanged(v.roundToDouble()),
          ),
        ],
      ),
    ),
  );
}
