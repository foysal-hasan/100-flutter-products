import 'package:velour/core/core.dart';

import '../../domain/garment.dart';
import '../../domain/measurements.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/house_widgets.dart';

class MeasurementsPage extends StatefulWidget {
  const MeasurementsPage({super.key});

  @override
  State<MeasurementsPage> createState() => _MeasurementsPageState();
}

class _MeasurementsPageState extends State<MeasurementsPage> {
  late Measurements _body =
      context.read<CollectionCubit<Measurements>>().items.firstOrNull ??
      const Measurements(bust: 88, waist: 70, hip: 96, shoe: 39);

  void _edit({int? bust, int? waist, int? hip, int? shoe}) => setState(
    () => _body = Measurements(
      id: _body.id,
      bust: bust ?? _body.bust,
      waist: waist ?? _body.waist,
      hip: hip ?? _body.hip,
      shoe: shoe ?? _body.shoe,
    ),
  );

  Future<void> _save() async {
    final all = context.read<CollectionCubit<Measurements>>();
    final isSaved = all.items.isEmpty
        ? await all.add(_body)
        : await all.update(_body);
    if (!mounted || !isSaved) return;
    context
      ..pop<void>()
      ..toast('Measurements saved');
  }

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Your measurements')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            'Hold the tape level and breathe out. We use these for sizes and '
            'for tailoring.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          for (final (label, value, min, max, onChanged) in [
            ('Bust', _body.bust, 74, 116, (int v) => _edit(bust: v)),
            ('Waist', _body.waist, 56, 98, (int v) => _edit(waist: v)),
            ('Hip', _body.hip, 80, 124, (int v) => _edit(hip: v)),
          ]) ...[
            const SizedBox(height: Gap.xl),
            Row(
              children: [
                Expanded(child: Text(label, style: context.text.titleMedium)),
                Text(preferences.length(value), style: context.text.titleLarge),
              ],
            ),
            Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              onChanged: (v) => onChanged(v.round()),
            ),
          ],
          const SizedBox(height: Gap.lg),
          Text('Shoe, EU', style: context.text.titleMedium),
          const SizedBox(height: Gap.sm),
          ChoiceChips<int>(
            values: const [36, 37, 38, 39, 40, 41, 42],
            selected: _body.shoe,
            onSelected: (shoe) => _edit(shoe: shoe),
          ),
          const ChapterTitle('Your sizes at Velour'),
          for (final (label, cut) in [
            ('Coats, jackets and tops', GarmentCut.coat),
            ('Trousers and skirts', GarmentCut.trousers),
            ('Dresses', GarmentCut.dress),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(child: Text(label, style: context.text.bodyLarge)),
                  Text(
                    _body.sizeFor(cut) ?? 'Made to measure',
                    style: context.text.titleMedium,
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _save,
          child: const Text('Save measurements'),
        ),
      ),
    );
  }
}
