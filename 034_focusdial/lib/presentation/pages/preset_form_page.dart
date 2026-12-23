import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../cubits/timer_cubit.dart';
import '../widgets/visuals.dart';
import 'presets_page.dart';

class PresetFormPage extends StatefulWidget {
  const PresetFormPage({super.key, this.preset});

  final TimerPreset? preset;

  @override
  State<PresetFormPage> createState() => _PresetFormPageState();
}

class _PresetFormPageState extends State<PresetFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.preset?.name);
  late int _focus = widget.preset?.focus ?? 30;
  late int _short = widget.preset?.shortBreak ?? 5;
  late int _long = widget.preset?.longBreak ?? 20;
  late int _rounds = widget.preset?.rounds ?? 4;
  late bool _openEnded = widget.preset?.openEnded ?? false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  TimerPreset get _preset => TimerPreset(
    id: widget.preset?.id ?? newId(),
    name: _name.text.trim(),
    focus: _focus,
    shortBreak: _short,
    longBreak: _long,
    rounds: _rounds,
    openEnded: _openEnded,
  );

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<TimerPreset>>();
    final timer = context.read<TimerCubit>();
    final preset = _preset;
    if (widget.preset == null) {
      cubit.add(preset);
      if (timer.state.untouched) timer.selectPreset(preset);
    } else {
      cubit.update(preset);
      // A phase in progress keeps the lengths it was started with.
      if (timer.state.preset.id == preset.id && timer.state.untouched) {
        timer.selectPreset(preset);
      }
    }
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final cycle = _preset.lengthOf(_rounds) + _long;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.preset == null ? 'New rhythm' : 'Edit rhythm'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(Gap.lg),
        child: FilledButton(onPressed: _save, child: const Text('Save rhythm')),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            TextFormField(
              controller: _name,
              maxLength: 20,
              validator: Validators.required,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Count up'),
              subtitle: const Text(
                'Work until you stop, then rest a fifth of the time',
              ),
              value: _openEnded,
              onChanged: (v) => setState(() => _openEnded = v),
            ),
            if (!_openEnded) ...[
              const SizedBox(height: Gap.sm),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'One cycle takes ${formatMinutes(cycle)}',
                      style: context.text.titleMedium,
                    ),
                    const SizedBox(height: Gap.md),
                    CycleBar(preset: _preset),
                  ],
                ),
              ),
              const SizedBox(height: Gap.lg),
              _MinuteSlider(
                label: 'Focus',
                value: _focus,
                min: 5,
                max: 120,
                step: 5,
                color: context.colors.primary,
                onChanged: (v) => setState(() => _focus = v),
              ),
              _MinuteSlider(
                label: 'Short break',
                value: _short,
                min: 1,
                max: 30,
                step: 1,
                color: restColor,
                onChanged: (v) => setState(() => _short = v),
              ),
              _MinuteSlider(
                label: 'Long break',
                value: _long,
                min: 5,
                max: 60,
                step: 5,
                color: restColor,
                onChanged: (v) => setState(() => _long = v),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Rounds before the long break',
                      style: context.text.bodyLarge,
                    ),
                  ),
                  QuantityStepper(
                    value: _rounds,
                    min: 2,
                    max: 8,
                    onChanged: (v) => setState(() => _rounds = v),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MinuteSlider extends StatelessWidget {
  const _MinuteSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final Color color;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(child: Text(label, style: context.text.bodyLarge)),
          Text('$value min', style: context.text.titleLarge),
        ],
      ),
      Slider(
        value: value.clamp(min, max).toDouble(),
        min: min.toDouble(),
        max: max.toDouble(),
        divisions: (max - min) ~/ step,
        activeColor: color,
        label: '$value min',
        semanticFormatterCallback: (v) => '${v.round()} minutes',
        onChanged: (v) => onChanged(v.round()),
      ),
      const SizedBox(height: Gap.sm),
    ],
  );
}
