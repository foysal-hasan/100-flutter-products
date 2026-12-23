import 'package:calendo/core/core.dart';

import '../../domain/event.dart';

const _palette = [
  0xFF2563EB,
  0xFFF97316,
  0xFF10B981,
  0xFFDB2777,
  0xFF7C3AED,
  0xFF0891B2,
  0xFFCA8A04,
  0xFF64748B,
];

/// Sheet that creates a calendar, or renames and recolours [calendar].
class CalendarForm extends StatefulWidget {
  const CalendarForm({super.key, this.calendar});

  final EventCalendar? calendar;

  @override
  State<CalendarForm> createState() => _CalendarFormState();
}

class _CalendarFormState extends State<CalendarForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.calendar?.name);
  late int _color = widget.calendar?.color ?? _palette[5];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final taken = context.read<CollectionCubit<EventCalendar>>().items.any(
      (c) =>
          c.id != widget.calendar?.id &&
          c.name.toLowerCase() == value?.trim().toLowerCase(),
    );
    return Validators.required(value) ??
        (taken ? 'You already have this calendar' : null);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<EventCalendar>>();
    final name = _name.text.trim();
    final existing = widget.calendar;
    existing == null
        ? cubit.add(EventCalendar(id: newId(), name: name, color: _color))
        : cubit.update(existing.copyWith(name: name, color: _color));
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(
          widget.calendar == null ? 'New calendar' : 'Edit calendar',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          maxLength: 24,
          validator: _validate,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        Wrap(
          children: [
            for (final (i, color) in _palette.indexed)
              IconButton(
                tooltip: 'Colour ${i + 1}',
                onPressed: () => setState(() => _color = color),
                icon: Icon(
                  color == _color ? Icons.check_circle_rounded : Icons.circle,
                  color: Color(color),
                  size: 32,
                ),
              ),
          ],
        ),
        FilledButton(onPressed: _save, child: const Text('Save calendar')),
      ],
    ),
  );
}
