import 'dart:math';

import 'package:mathsprint/core/core.dart';

import '../../domain/preset.dart';
import '../../domain/skill.dart';
import '../train_context.dart';
import '../widgets/style.dart';

/// Builds or edits a mix with a live preview.
class PresetPage extends StatefulWidget {
  const PresetPage({super.key, this.preset});

  final Preset? preset;

  @override
  State<PresetPage> createState() => _PresetPageState();
}

class _PresetPageState extends State<PresetPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.preset?.name);
  late Set<Skill> _skills =
      widget.preset?.skills ?? const {Skill.addition, Skill.subtraction};
  late int _level = widget.preset?.level ?? 1;
  late bool _isTimed = widget.preset?.isTimed ?? true;
  late int _seconds = widget.preset?.isTimed ?? false
      ? widget.preset!.seconds
      : 60;
  late int _count = widget.preset?.isTimed ?? true ? 20 : widget.preset!.count;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Preset _build() => Preset(
    id: widget.preset?.id ?? newId(),
    name: _name.text.trim(),
    skills: _skills,
    level: _level,
    seconds: _isTimed ? _seconds : 0,
    count: _isTimed ? 0 : _count,
  );

  void _toggle(Skill skill) => setState(
    () => _skills = _skills.contains(skill)
        ? _skills.difference({skill})
        : {..._skills, skill},
  );

  void _save() {
    if (!_form.currentState!.validate()) return;
    final presets = context.read<CollectionCubit<Preset>>();
    widget.preset == null ? presets.add(_build()) : presets.update(_build());
    context.pop<void>();
  }

  void _delete(Preset preset) {
    final presets = context.read<CollectionCubit<Preset>>()..remove(preset.id);
    showUndo(context, '${preset.name} deleted', () => presets.add(preset));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final random = Random(_level);
    final factory = ProblemFactory(random);
    final preset = widget.preset;
    return Scaffold(
      appBar: AppBar(
        title: Text(preset == null ? 'New mix' : 'Edit mix'),
        actions: [
          if (preset != null)
            IconButton(
              tooltip: 'Delete mix',
              onPressed: () => _delete(preset),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            TextFormField(
              controller: _name,
              maxLength: 24,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SectionHeader(
              'Skills',
              padding: EdgeInsets.only(top: 6, bottom: 10),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final skill in Skill.values)
                  FilterChip(
                    showCheckmark: false,
                    avatar: Text(
                      skill.symbol,
                      style: context.text.labelLarge?.copyWith(
                        color: _skills.contains(skill)
                            ? context.colors.onPrimary
                            : skillColor(skill),
                      ),
                    ),
                    label: Text(
                      skill.label,
                      style: TextStyle(
                        color: _skills.contains(skill)
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                    ),
                    selected: _skills.contains(skill),
                    onSelected: (_) => _toggle(skill),
                  ),
              ],
            ),
            SectionHeader('Level $_level'),
            Slider(
              value: _level.toDouble(),
              min: 1,
              max: maxLevel.toDouble(),
              divisions: maxLevel - 1,
              label: '$_level',
              onChanged: (v) => setState(() => _level = v.round()),
            ),
            const SectionHeader('Ends after'),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: true, label: Text('Time')),
                ButtonSegment(value: false, label: Text('Problems')),
              ],
              selected: {_isTimed},
              onSelectionChanged: (v) => setState(() => _isTimed = v.first),
            ),
            const SizedBox(height: 12),
            if (_isTimed)
              ChoiceChips<int>(
                values: const [30, 60, 120, 180],
                selected: _seconds,
                labelOf: (s) => '$s s',
                onSelected: (s) => setState(() => _seconds = s),
              )
            else
              ChoiceChips<int>(
                values: const [10, 15, 20, 30, 50],
                selected: _count,
                onSelected: (n) => setState(() => _count = n),
              ),
            const SectionHeader('Looks like this'),
            if (_skills.isEmpty)
              Text(
                'Choose at least one skill.',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.error,
                ),
              )
            else
              Wrap(
                spacing: 18,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < 6; i++)
                    Text(
                      _build().next(factory, random).text,
                      style: context.text.titleMedium,
                    ),
                ],
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: _skills.isEmpty ? null : _save,
          child: const Text('Save mix'),
        ),
      ),
    );
  }
}
