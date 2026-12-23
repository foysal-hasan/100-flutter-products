import 'package:worldclock/core/core.dart';

import '../../domain/timing.dart';

/// Result of [TimerSheet].
class TimerDraft {
  const TimerDraft({
    required this.label,
    required this.seconds,
    this.isSaved = false,
    this.isDeleted = false,
  });

  final String label;
  final int seconds;

  /// Also keep it as a preset.
  final bool isSaved;
  final bool isDeleted;
}

/// Starts a custom timer, or edits [preset] when given.
class TimerSheet extends StatefulWidget {
  const TimerSheet({super.key, this.preset});

  final TimerPreset? preset;

  @override
  State<TimerSheet> createState() => _TimerSheetState();
}

class _TimerSheetState extends State<TimerSheet> {
  late final _label = TextEditingController(text: widget.preset?.label);
  late int _seconds = widget.preset?.seconds ?? 300;
  bool _isSaved = false;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  void _submit() => context.pop(
    TimerDraft(
      label: _label.text.trim().isEmpty ? 'Timer' : _label.text.trim(),
      seconds: _seconds,
      isSaved: _isSaved,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.preset != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isEditing ? 'Edit preset' : 'New timer',
                style: context.text.titleLarge,
              ),
            ),
            if (isEditing)
              IconButton(
                tooltip: 'Delete preset',
                onPressed: () => context.pop(
                  const TimerDraft(label: '', seconds: 0, isDeleted: true),
                ),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          spacing: 10,
          children: [
            for (final (label, unit, max) in const [
              ('Hours', 3600, 23),
              ('Minutes', 60, 59),
              ('Seconds', 1, 59),
            ])
              Expanded(
                child: _UnitWheel(
                  label: label,
                  value: _seconds ~/ unit % (max + 1),
                  max: max,
                  onChanged: (value) => setState(
                    () => _seconds +=
                        (value - _seconds ~/ unit % (max + 1)) * unit,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _label,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Rice, stretch, meeting',
          ),
        ),
        if (!isEditing)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Keep as a preset'),
            value: _isSaved,
            onChanged: (value) => setState(() => _isSaved = value),
          ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _seconds == 0 ? null : _submit,
          child: Text(isEditing ? 'Save preset' : 'Start timer'),
        ),
      ],
    );
  }
}

class _UnitWheel extends StatefulWidget {
  const _UnitWheel({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  State<_UnitWheel> createState() => _UnitWheelState();
}

class _UnitWheelState extends State<_UnitWheel> {
  late final _controller = FixedExtentScrollController(
    initialItem: widget.value,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        height: 132,
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.colors.outlineVariant),
        ),
        child: ListWheelScrollView.useDelegate(
          controller: _controller,
          itemExtent: 42,
          physics: const FixedExtentScrollPhysics(),
          overAndUnderCenterOpacity: 0.3,
          onSelectedItemChanged: widget.onChanged,
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: widget.max + 1,
            builder: (context, i) => Center(
              child: Text(
                i.toString().padLeft(2, '0'),
                style: context.text.headlineMedium,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(widget.label, style: context.text.labelMedium),
    ],
  );
}
