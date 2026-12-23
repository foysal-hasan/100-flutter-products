import 'package:velour/core/core.dart';

import '../../domain/appointment.dart';
import '../widgets/house_widgets.dart';
import '../widgets/slot_picker.dart';

/// Books an appointment, or moves [existing].
class BookingPage extends StatefulWidget {
  const BookingPage({super.key, this.stylistId, this.lookId, this.existing});

  final String? stylistId;
  final String? lookId;
  final Appointment? existing;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  late final _note = TextEditingController(text: widget.existing?.note);
  late String _stylistId =
      widget.existing?.stylistId ??
      widget.stylistId ??
      context.read<CollectionCubit<Stylist>>().items.first.id;
  late StylingService _service =
      widget.existing?.service ?? StylingService.edit;
  late MeetingPlace _place = widget.existing?.place ?? MeetingPlace.salon;
  DateTime? _slot;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _book(DateTime slot) async {
    final appointments = context.read<CollectionCubit<Appointment>>();
    final appointment = Appointment(
      id: widget.existing?.id ?? newId(),
      stylistId: _stylistId,
      service: _service,
      place: _place,
      startsAt: slot,
      note: _note.text.trim(),
      lookId: widget.existing?.lookId ?? widget.lookId,
    );
    final isSaved = widget.existing == null
        ? await appointments.add(appointment)
        : await appointments.update(appointment);
    if (!mounted || !isSaved) return;
    context
      ..pop<void>()
      ..toast('See you ${Fmt.weekday(slot)} at ${Fmt.time(slot)}');
  }

  @override
  Widget build(BuildContext context) {
    final stylists = context.watch<CollectionCubit<Stylist>>();
    final stylist = stylists.byId(_stylistId);
    final slot = _slot;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Book styling' : 'Reschedule'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          if (widget.existing == null) ...[
            const ChapterTitle('What do you need?'),
            for (final service in StylingService.values)
              OptionRow(
                title: '${service.label}, ${service.minutes} minutes',
                detail: service.detail,
                isSelected: service == _service,
                onTap: () => setState(() {
                  _service = service;
                  _slot = null;
                }),
              ),
            const ChapterTitle('With whom?'),
            ChoiceChips<String>(
              values: [for (final s in stylists.items) s.id],
              selected: _stylistId,
              labelOf: (id) => stylists.byId(id)?.name ?? '',
              onSelected: (id) => setState(() {
                _stylistId = id;
                _slot = null;
              }),
            ),
            if (stylist != null) ...[
              const SizedBox(height: Gap.sm),
              Text(
                stylist.speciality,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
          const ChapterTitle('When?'),
          if (stylist != null)
            SlotPicker(
              key: ValueKey('$_stylistId-${_service.name}'),
              stylist: stylist,
              service: _service,
              selected: slot,
              movingId: widget.existing?.id,
              onSelected: (value) => setState(() => _slot = value),
            ),
          const ChapterTitle('Where?'),
          for (final place in MeetingPlace.values)
            OptionRow(
              title: place.label,
              detail: place.detail,
              isSelected: place == _place,
              onTap: () => setState(() => _place = place),
            ),
          const SizedBox(height: Gap.sm),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            maxLength: 200,
            decoration: const InputDecoration(
              hintText: 'The event, the weather, the shoes you insist on',
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: slot == null ? null : () => _book(slot),
          child: Text(
            slot == null
                ? 'Choose a time'
                : '${widget.existing == null ? 'Book' : 'Move to'} '
                      '${Fmt.weekday(slot)}, ${Fmt.time(slot)}',
          ),
        ),
      ),
    );
  }
}
