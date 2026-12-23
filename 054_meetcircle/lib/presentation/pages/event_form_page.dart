import 'package:meetcircle/core/core.dart';

import '../../domain/venues.dart';
import '../../domain/attendance.dart';
import '../../domain/meetup.dart';
import '../../domain/member.dart';
import '../../domain/place.dart';
import '../cubits/events_cubit.dart';
import '../widgets/bring_editor.dart';
import '../widgets/cover_art.dart';
import '../widgets/lookups.dart';
import '../widgets/schedule_card.dart';
import 'event_page.dart';

/// Creates an event, edits [event], or starts from a copy of [copyOf].
class EventFormPage extends StatefulWidget {
  const EventFormPage({super.key, this.event, this.copyOf, this.circleId});

  final Meetup? event;
  final Meetup? copyOf;
  final String? circleId;

  @override
  State<EventFormPage> createState() => _EventFormPageState();
}

class _EventFormPageState extends State<EventFormPage> {
  final _form = GlobalKey<FormState>();
  late final Meetup? _source = widget.event ?? widget.copyOf;
  late final _title = TextEditingController(text: _source?.title);
  late final _about = TextEditingController(text: _source?.about);
  late final _price = TextEditingController(
    text: _source == null || _source.priceCents == 0
        ? ''
        : (_source.priceCents / 100).toStringAsFixed(2),
  );
  late var _category = _source?.category ?? Category.music;
  late Place _place = _source?.place ?? venues.first;
  late var _capacity = _source?.capacity ?? 12;
  late var _closes = _source?.closesHoursBefore ?? 0;
  late String? _circleId = _source?.circleId ?? widget.circleId;
  late DateTime _start = widget.event?.startsAt ?? _nextEvening();
  late Duration _length = _source == null
      ? const Duration(hours: 2)
      : _source.endsAt.difference(_source.startsAt);
  late List<String> _items = [
    for (final i in _source?.items ?? const <BringItem>[]) i.label,
  ];
  String? _error;

  /// A week from now at the hour of the copied event, or 19:00.
  DateTime _nextEvening() {
    final now = DateTime.now();
    final time = widget.copyOf?.startsAt;
    return DateTime(
      now.year,
      now.month,
      now.day + 7,
      time?.hour ?? 19,
      time?.minute ?? 0,
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _about.dispose();
    _price.dispose();
    super.dispose();
  }

  int get _minimumSeats => widget.event?.seatsTaken ?? 2;

  Future<void> _save() async {
    final isValid = _form.currentState!.validate();
    final error = validateSchedule(
      startsAt: _start,
      endsAt: _start.add(_length),
      now: DateTime.now(),
      closesHoursBefore: _closes,
    );
    setState(() => _error = error);
    if (!isValid || error != null) return;
    final now = DateTime.now();
    final base =
        widget.event ??
        Meetup(
          id: newId(),
          title: '',
          about: '',
          category: _category,
          place: _place,
          startsAt: _start,
          endsAt: _start,
          hostId: me,
          capacity: _capacity,
          rsvps: [Rsvp(memberId: me, status: RsvpStatus.going, at: now)],
        );
    final event = base.copyWith(
      title: _title.text.trim(),
      about: _about.text.trim(),
      category: _category,
      place: _place,
      startsAt: _start,
      endsAt: _start.add(_length),
      capacity: _capacity,
      circleId: () => _circleId,
      priceCents: _price.text.trim().isEmpty
          ? 0
          : (double.parse(_price.text.trim()) * 100).round(),
      closesHoursBefore: _closes,
      items: [
        for (final label in _items)
          base.items.where((i) => i.label == label).firstOrNull ??
              BringItem(id: newId(), label: label),
      ],
    );
    final cubit = context.read<EventsCubit>();
    final navigator = Navigator.of(context)..pop();
    if (widget.event == null) {
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => EventPage(id: event.id)),
      );
    }
    await cubit.saveDetails(event);
  }

  @override
  Widget build(BuildContext context) {
    final circles = context
        .watch<CirclesCubit>()
        .items
        .where((c) => c.isMember)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.event == null ? 'Host an event' : 'Edit event'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: _save,
            child: Text(widget.event == null ? 'Publish' : 'Save changes'),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            SizedBox(
              height: 130,
              child: CoverArt(
                category: _category,
                seed: _title.text.codeUnits.fold(
                  7,
                  (a, b) => (a * 31 + b) % 99991,
                ),
                radius: 24,
              ),
            ),
            const SizedBox(height: 14),
            ChoiceChips<Category>(
              values: Category.values,
              selected: _category,
              labelOf: (c) => c.label,
              onSelected: (c) => setState(() => _category = c),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              maxLength: 50,
              validator: Validators.required,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _about,
              maxLength: 400,
              minLines: 3,
              maxLines: 7,
              validator: Validators.required,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'What happens?',
                alignLabelWithHint: true,
              ),
            ),
            const SectionHeader('When and where'),
            ScheduleCard(
              start: _start,
              length: _length,
              place: _place,
              onStart: (v) => setState(() => _start = v),
              onLength: (v) => setState(() => _length = v),
              onPlace: (v) => setState(() => _place = v),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 4),
                child: Text(
                  _error!,
                  style: TextStyle(color: context.colors.error),
                ),
              ),
            const SectionHeader('Seats and answers'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Seats, including you'),
              subtitle: widget.event == null
                  ? null
                  : Text('$_minimumSeats already taken'),
              trailing: QuantityStepper(
                value: _capacity,
                min: _minimumSeats,
                max: 200,
                onChanged: (v) => setState(() => _capacity = v),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Answers close'),
              trailing: DropdownButton<int>(
                value: _closes,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('At the start')),
                  DropdownMenuItem(value: 12, child: Text('12 hours before')),
                  DropdownMenuItem(value: 24, child: Text('1 day before')),
                  DropdownMenuItem(value: 72, child: Text('3 days before')),
                ],
                onChanged: (v) => setState(() => _closes = v!),
              ),
            ),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) => (v ?? '').trim().isEmpty
                  ? null
                  : Validators.number(min: 0, max: 500)(v),
              decoration: const InputDecoration(
                labelText: 'Price per person (empty for free)',
                prefixText: r'$ ',
                helperText: 'You collect it at the door',
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              initialValue: circles.any((c) => c.id == _circleId)
                  ? _circleId
                  : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Circle'),
              items: [
                const DropdownMenuItem(child: Text('Open to everyone')),
                for (final c in circles)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => _circleId = v,
            ),
            BringEditor(
              items: _items,
              onChanged: (items) => setState(() => _items = items),
            ),
          ],
        ),
      ),
    );
  }
}
