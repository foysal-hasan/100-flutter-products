import 'package:calendo/core/core.dart';

import '../../domain/recurrence.dart';
import '../calendar_context.dart';

enum _End { never, onDate, afterCount }

/// Edits a repeat rule and previews its next dates. Pops with the new rule.
class RepeatPage extends StatefulWidget {
  const RepeatPage({super.key, required this.rule, required this.start});

  final Recurrence rule;
  final DateTime start;

  @override
  State<RepeatPage> createState() => _RepeatPageState();
}

class _RepeatPageState extends State<RepeatPage> {
  late Frequency _frequency = widget.rule.frequency;
  late int _interval = widget.rule.interval;
  late Set<int> _weekdays = widget.rule.weekdays.isEmpty
      ? {widget.start.weekday}
      : widget.rule.weekdays;
  late _End _end = widget.rule.until != null
      ? _End.onDate
      : widget.rule.count != null
      ? _End.afterCount
      : _End.never;
  late DateTime _until =
      widget.rule.until ?? addDays(widget.start.dateOnly, 90);
  late int _count = widget.rule.count ?? 10;

  Recurrence get _rule => _frequency == Frequency.never
      ? Recurrence.never
      : Recurrence(
          frequency: _frequency,
          interval: _interval,
          weekdays: _frequency == Frequency.weekly ? _weekdays : const {},
          until: _end == _End.onDate ? _until : null,
          count: _end == _End.afterCount ? _count : null,
        );

  Future<void> _pickUntil() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _until,
      firstDate: widget.start.dateOnly,
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) setState(() => _until = date);
  }

  void _toggle(int weekday, bool on) => setState(
    () => _weekdays = on
        ? {..._weekdays, weekday}
        : (_weekdays.length == 1
              ? _weekdays
              : ({..._weekdays}..remove(weekday))),
  );

  @override
  Widget build(BuildContext context) {
    final rule = _rule;
    return Scaffold(
      appBar: AppBar(title: const Text('Repeat')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () => context.pop(rule),
          child: const Text('Use this schedule'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in Frequency.values)
                ChoiceChip(
                  label: Text(
                    f == Frequency.never ? 'Never' : f.label,
                    style: TextStyle(
                      color: f == _frequency
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: f == _frequency,
                  onSelected: (_) => setState(() => _frequency = f),
                ),
            ],
          ),
          if (rule.repeats) ...[
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _interval == 1
                              ? 'Every ${_frequency.unit}'
                              : 'Every $_interval ${_frequency.unit}s',
                          style: context.text.titleMedium,
                        ),
                      ),
                      QuantityStepper(
                        value: _interval,
                        max: 30,
                        onChanged: (v) => setState(() => _interval = v),
                      ),
                    ],
                  ),
                  if (_frequency == Frequency.weekly) ...[
                    const Divider(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var day = 1; day <= 7; day++)
                          _WeekdayToggle(
                            weekday: day,
                            selected: _weekdays.contains(day),
                            onChanged: (on) => _toggle(day, on),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SectionHeader('Ends'),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: RadioGroup<_End>(
                groupValue: _end,
                onChanged: (v) => setState(() => _end = v!),
                child: Column(
                  children: [
                    const RadioListTile(
                      value: _End.never,
                      title: Text('Never'),
                    ),
                    RadioListTile(
                      value: _End.onDate,
                      title: const Text('On a date'),
                      secondary: TextButton(
                        onPressed: _end == _End.onDate ? _pickUntil : null,
                        child: Text(Fmt.date(_until)),
                      ),
                    ),
                    RadioListTile(
                      value: _End.afterCount,
                      title: const Text('After'),
                      secondary: _end == _End.afterCount
                          ? QuantityStepper(
                              value: _count,
                              onChanged: (v) => setState(() => _count = v),
                            )
                          : Text('$_count times'),
                    ),
                  ],
                ),
              ),
            ),
            const SectionHeader('Next dates'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rule.describe(widget.start),
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final date in rule.starts(widget.start).take(6))
                        Pill(Fmt.weekday(date)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WeekdayToggle extends StatelessWidget {
  const _WeekdayToggle({
    required this.weekday,
    required this.selected,
    required this.onChanged,
  });

  final int weekday;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: weekdayNames[weekday - 1],
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: () => onChanged(!selected),
      child: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? context.colors.primary : null,
          border: selected
              ? null
              : Border.all(color: context.colors.outlineVariant),
        ),
        child: ExcludeSemantics(
          child: Text(
            weekdayNames[weekday - 1][0],
            style: context.text.titleSmall?.copyWith(
              color: selected ? context.colors.onPrimary : null,
            ),
          ),
        ),
      ),
    ),
  );
}
