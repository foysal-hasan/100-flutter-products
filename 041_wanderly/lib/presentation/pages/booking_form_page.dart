import 'package:wanderly/core/core.dart';

import '../../domain/booking.dart';
import '../travel_context.dart';
import '../widgets/form_fields.dart';
import '../widgets/kinds.dart';

/// Adds a booking, preset to [tripId], or edits [booking].
class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key, this.tripId, this.booking});

  final String? tripId;
  final Booking? booking;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.booking?.title);
  late final _provider = TextEditingController(text: widget.booking?.provider);
  late final _code = TextEditingController(text: widget.booking?.code);
  late final _address = TextEditingController(text: widget.booking?.address);
  late final _note = TextEditingController(text: widget.booking?.note);
  late final _cost = TextEditingController(
    text: widget.booking?.cost.toStringAsFixed(2),
  );
  late BookingKind _kind = widget.booking?.kind ?? BookingKind.stay;
  late String _tripId =
      widget.booking?.tripId ?? widget.tripId ?? _nextTripId();
  late DateTime _start = widget.booking?.start ?? _defaultStart();
  late DateTime _end =
      widget.booking?.end ?? _start.add(const Duration(hours: 20));
  late DateTime? _cancelBy = widget.booking?.cancelBy;

  @override
  void dispose() {
    for (final c in [_title, _provider, _code, _address, _note, _cost]) {
      c.dispose();
    }
    super.dispose();
  }

  String _nextTripId() {
    final now = DateTime.now();
    final trips = [...context.read<TripCubit>().items]
      ..sort((a, b) => a.start.compareTo(b.start));
    return (trips.where((t) => !t.isPast(now)).firstOrNull ?? trips.first).id;
  }

  DateTime _defaultStart() {
    final day = context.read<TripCubit>().byId(_tripId)!.start;
    return DateTime(day.year, day.month, day.day, 15);
  }

  Future<void> _pickStart() async {
    final picked = await pickDateTime(context, _start);
    if (picked == null || !mounted) return;
    setState(() {
      final length = _end.difference(_start);
      _start = picked;
      _end = picked.add(length);
    });
  }

  Future<void> _pickEnd() async {
    final picked = await pickDateTime(context, _end);
    if (picked != null && mounted) setState(() => _end = picked);
  }

  Future<void> _pickDeadline() async {
    final picked = await pickDateTime(context, _cancelBy ?? _start);
    if (picked != null && mounted) setState(() => _cancelBy = picked);
  }

  String? get _dateError {
    if (!_end.isAfter(_start)) return 'The end must be after the start.';
    if (_cancelBy != null && _cancelBy!.isAfter(_start)) {
      return 'Free cancellation must end before the booking starts.';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _dateError != null) return;
    final cubit = context.read<BookingCubit>();
    final expenses = context.read<ExpenseCubit>();
    final booking = Booking(
      id: widget.booking?.id ?? newId(),
      tripId: _tripId,
      kind: _kind,
      title: _title.text.trim(),
      provider: _provider.text.trim(),
      code: _code.text.trim().toUpperCase(),
      start: _start,
      end: _end,
      cost: double.parse(_cost.text.replaceAll(',', '')),
      cancelBy: _cancelBy,
      paid: widget.booking?.paid ?? false,
      address: _address.text.trim(),
      note: _note.text.trim(),
    );
    final trip = context.read<TripCubit>().byId(_tripId)!;
    final saved = widget.booking == null
        ? await cubit.add(booking)
        : await cubit.update(booking);
    if (!saved) return;
    final linked = expenses.byId(booking.expenseId);
    if (linked != null) {
      await expenses.update(booking.toExpense(trip, linked.date));
    }
    if (!mounted) return;
    context
      ..toast('Booking saved')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final trips = context.watch<TripCubit>();
    final currency = trips.byId(_tripId)?.currency ?? 'USD';
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.booking == null ? 'Add booking' : 'Edit booking'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            ChoiceChips<BookingKind>(
              values: BookingKind.values,
              selected: _kind,
              labelOf: (k) => k.label,
              onSelected: (k) => setState(() => _kind = k),
            ),
            const SizedBox(height: 16),
            _Fields(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _tripId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Trip'),
                  items: [
                    for (final t in trips.items)
                      DropdownMenuItem(value: t.id, child: Text(t.title)),
                  ],
                  onChanged: (id) => setState(() => _tripId = id ?? _tripId),
                ),
                TextFormField(
                  key: const ValueKey('bookingTitle'),
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  validator: Validators.required,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                TextFormField(
                  key: const ValueKey('bookingProvider'),
                  controller: _provider,
                  textCapitalization: TextCapitalization.words,
                  validator: Validators.required,
                  decoration: const InputDecoration(labelText: 'Booked with'),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('bookingCode'),
                        controller: _code,
                        textCapitalization: TextCapitalization.characters,
                        validator: Validators.required,
                        decoration: const InputDecoration(labelText: 'Code'),
                      ),
                    ),
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('bookingCost'),
                        controller: _cost,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: Validators.number(min: 0, max: 10000000),
                        decoration: InputDecoration(
                          labelText: 'Total',
                          suffixText: currency,
                        ),
                      ),
                    ),
                  ],
                ),
                PickerField(
                  icon: Icons.login_rounded,
                  label: 'Starts',
                  value: '${Fmt.weekday(_start)}, ${Fmt.time(_start)}',
                  onTap: _pickStart,
                ),
                PickerField(
                  icon: Icons.logout_rounded,
                  label: 'Ends',
                  value: '${Fmt.weekday(_end)}, ${Fmt.time(_end)}',
                  onTap: _pickEnd,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Free cancellation'),
                  subtitle: const Text('You are reminded before it ends'),
                  value: _cancelBy != null,
                  onChanged: (on) => setState(
                    () => _cancelBy = on
                        ? _start.subtract(const Duration(days: 2))
                        : null,
                  ),
                ),
                if (_cancelBy != null)
                  PickerField(
                    icon: Icons.event_busy_outlined,
                    label: 'Cancel free until',
                    value:
                        '${Fmt.weekday(_cancelBy!)}, '
                        '${Fmt.time(_cancelBy!)}',
                    onTap: _pickDeadline,
                  ),
                if (_dateError != null)
                  Text(
                    _dateError!,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                TextFormField(
                  controller: _address,
                  decoration: const InputDecoration(
                    labelText: 'Address, gate or platform (optional)',
                  ),
                ),
                TextFormField(
                  controller: _note,
                  minLines: 1,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                  ),
                ),
                const SizedBox(height: 6),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Save booking'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Fields extends StatelessWidget {
  const _Fields({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: children,
  );
}
