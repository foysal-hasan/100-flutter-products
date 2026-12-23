import 'package:nestling/core/core.dart';

import '../../domain/floor_plan.dart';
import '../../domain/furniture.dart';
import '../cubits/preferences_cubit.dart';
import '../home_desk.dart';
import '../widgets/floor_plan_view.dart';
import 'room_editor_page.dart';

/// Measures a new room, or edits [existing]. The preview updates live.
class RoomFormPage extends StatefulWidget {
  const RoomFormPage({super.key, this.existing});

  final RoomPlan? existing;

  @override
  State<RoomFormPage> createState() => _RoomFormPageState();
}

class _RoomFormPageState extends State<RoomFormPage> {
  final _form = GlobalKey<FormState>();
  late RoomPlan _plan =
      widget.existing ??
      RoomPlan(
        id: newId(),
        name: '',
        widthCm: 400,
        depthCm: 350,
        budget: 1500,
        door: const Opening(wall: Wall.bottom, offsetCm: 20, widthCm: 80),
        window: const Opening(wall: Wall.top, offsetCm: 120, widthCm: 160),
      );
  late final _name = TextEditingController(text: _plan.name);
  late final _budget = TextEditingController(
    text: _plan.budget.toStringAsFixed(0),
  );

  @override
  void dispose() {
    _name.dispose();
    _budget.dispose();
    super.dispose();
  }

  double _wallLength(Wall wall) =>
      (wall.isHorizontal ? _plan.widthCm : _plan.depthCm).toDouble();

  /// Keeps an opening on its wall after a change of size or side.
  Opening _fit(Opening opening, RoomPlan plan) {
    final wall = (opening.wall.isHorizontal ? plan.widthCm : plan.depthCm)
        .toDouble();
    final width = opening.widthCm.clamp(40.0, wall);
    return Opening(
      wall: opening.wall,
      widthCm: width,
      offsetCm: opening.offsetCm.clamp(0, wall - width),
    );
  }

  void _resize({int? width, int? depth}) {
    final plan = _plan.copyWith(widthCm: width, depthCm: depth);
    setState(
      () => _plan = plan.copyWith(
        door: _fit(plan.door, plan),
        window: _fit(plan.window, plan),
      ),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final plans = context.read<CollectionCubit<RoomPlan>>();
    final catalog = {
      for (final piece in context.read<CollectionCubit<Furniture>>().items)
        piece.id: piece,
    };
    final plan = _plan.copyWith(
      name: _name.text.trim(),
      budget: double.parse(_budget.text.trim()),
      // Walls may have moved: keep furniture inside.
      placements: [
        for (final item in _plan.placements)
          if (catalog[item.furnitureId] case final piece?)
            _plan.settle(item, piece, snaps: false)
          else
            item,
      ],
    );
    final isNew = widget.existing == null;
    final isSaved = isNew ? await plans.add(plan) : await plans.update(plan);
    if (!mounted || !isSaved) return;
    if (isNew) {
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute(builder: (_) => RoomEditorPage(planId: plan.id)),
      );
    } else {
      context.pop<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final units = context.watch<PreferencesCubit>().state;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Measure a room' : 'Edit room'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            SizedBox(
              height: 230,
              child: FloorPlanView(
                plan: _plan,
                catalog: watchCatalog(context),
                sizeLabel: units.length,
              ),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              key: const ValueKey('room_name'),
              controller: _name,
              validator: Validators.required,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'Guest room',
              ),
            ),
            for (final (label, value, onChanged) in [
              ('Width', _plan.widthCm, (int v) => _resize(width: v)),
              ('Depth', _plan.depthCm, (int v) => _resize(depth: v)),
            ])
              _Measure(
                label: label,
                value: units.length(value),
                position: value.toDouble(),
                min: RoomPlan.minSide.toDouble(),
                max: 800,
                onChanged: (v) => onChanged((v / 5).round() * 5),
              ),
            for (final (label, opening, onChanged) in [
              (
                'Door',
                _plan.door,
                (Opening o) => setState(
                  () => _plan = _plan.copyWith(door: _fit(o, _plan)),
                ),
              ),
              (
                'Window',
                _plan.window,
                (Opening o) => setState(
                  () => _plan = _plan.copyWith(window: _fit(o, _plan)),
                ),
              ),
            ]) ...[
              SectionHeader(label),
              ChoiceChips<Wall>(
                values: Wall.values,
                selected: opening.wall,
                labelOf: (wall) => wall.label,
                onSelected: (wall) => onChanged(
                  Opening(
                    wall: wall,
                    offsetCm: opening.offsetCm,
                    widthCm: opening.widthCm,
                  ),
                ),
              ),
              _Measure(
                label: 'From the corner',
                value: units.length(opening.offsetCm),
                position: opening.offsetCm,
                min: 0,
                max: _wallLength(opening.wall) - opening.widthCm,
                onChanged: (v) => onChanged(
                  Opening(
                    wall: opening.wall,
                    offsetCm: (v / 5).round() * 5,
                    widthCm: opening.widthCm,
                  ),
                ),
              ),
            ],
            const SizedBox(height: Gap.md),
            TextFormField(
              key: const ValueKey('budget'),
              controller: _budget,
              keyboardType: TextInputType.number,
              validator: Validators.number(min: 0, max: 100000),
              decoration: const InputDecoration(
                labelText: 'Budget',
                prefixText: r'$ ',
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _save,
          child: Text(
            widget.existing == null ? 'Start furnishing' : 'Save room',
          ),
        ),
      ),
    );
  }
}

class _Measure extends StatelessWidget {
  const _Measure({
    required this.label,
    required this.value,
    required this.position,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String value;
  final double position;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.lg),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: context.text.bodyLarge)),
            Text(value, style: context.text.titleMedium),
          ],
        ),
        Slider(
          value: position.clamp(min, max <= min ? min + 1 : max),
          min: min,
          max: max <= min ? min + 1 : max,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          onChanged: max <= min ? null : onChanged,
        ),
      ],
    ),
  );
}
