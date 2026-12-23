import 'package:petpals/core/core.dart';

import '../../domain/care.dart';
import '../../domain/pet.dart';
import '../../domain/pet_view.dart';
import '../cubits/settings_cubit.dart';
import '../pet_actions.dart';

/// Weight chart, trend and history of one pet.
class WeightSection extends StatelessWidget {
  const WeightSection({super.key, required this.pet, required this.view});

  final Pet pet;
  final PetView view;

  Future<void> _add(BuildContext context) async {
    final cubit = context.read<CollectionCubit<WeighIn>>();
    final unit = context.read<SettingsCubit>().state.unit;
    final kilos = await context.sheet<double>((_) => _WeightForm(unit: unit));
    if (kilos == null) return;
    await cubit.add(
      WeighIn(id: newId(), petId: pet.id, kilos: kilos, date: DateTime.now()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = context.select((SettingsCubit c) => c.state.unit);
    final items = view.weightsOf(pet.id);
    final latest = items.lastOrNull;
    final target = pet.targetWeight;
    final (trendText, trendColor) = switch (weightTrend(items)) {
      WeightTrend.unknown => ('Weigh twice to see a trend', null),
      WeightTrend.steady => ('Steady', const Color(0xFF0F766E)),
      WeightTrend.gaining => ('Gaining', const Color(0xFFB45309)),
      WeightTrend.losing => ('Losing', const Color(0xFFB45309)),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (latest == null)
          EmptyState(
            icon: Icons.monitor_weight_rounded,
            title: 'No weight yet',
            message: 'Weigh ${pet.name} once a month to spot changes early.',
          )
        else
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      unit.format(latest.kilos),
                      style: context.text.headlineMedium,
                    ),
                    const SizedBox(width: Gap.md),
                    Expanded(
                      child: Text(
                        trendText,
                        style: context.text.titleSmall?.copyWith(
                          color: trendColor,
                        ),
                      ),
                    ),
                  ],
                ),
                if (target != null)
                  Text(
                    (latest.kilos - target).abs() < 0.05
                        ? 'Exactly on target'
                        : '${unit.format((latest.kilos - target).abs())} ${latest.kilos > target ? 'above' : 'below'} the target of ${unit.format(target)}',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                if (items.length > 1) ...[
                  const SizedBox(height: Gap.lg),
                  LineChart(
                    height: 120,
                    color: context.colors.tertiary,
                    values: [for (final w in items) w.kilos * unit.perKilo],
                    labels: [
                      Fmt.dayMonth(items.first.date),
                      Fmt.dayMonth(items.last.date),
                    ],
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: Gap.md),
        FilledButton.icon(
          onPressed: () => _add(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add weigh-in'),
        ),
        const SizedBox(height: Gap.sm),
        for (final w in items.reversed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(unit.format(w.kilos)),
            subtitle: Text(Fmt.date(w.date)),
            trailing: IconButton(
              tooltip: 'Delete weigh-in',
              onPressed: () => context.deleteWeight(w),
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ),
      ],
    );
  }
}

class _WeightForm extends StatefulWidget {
  const _WeightForm({required this.unit});

  final WeightUnit unit;

  @override
  State<_WeightForm> createState() => _WeightFormState();
}

class _WeightFormState extends State<_WeightForm> {
  final _form = GlobalKey<FormState>();
  final _value = TextEditingController();

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.pop(double.parse(_value.text.trim()) / widget.unit.perKilo);
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Today on the scale', style: context.text.headlineSmall),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _value,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: context.text.headlineSmall,
          decoration: InputDecoration(
            labelText: 'Weight',
            suffixText: widget.unit.label,
          ),
          validator: Validators.number(min: 0.1, max: 250),
          onFieldSubmitted: (_) => _save(),
        ),
        const SizedBox(height: Gap.lg),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    ),
  );
}
