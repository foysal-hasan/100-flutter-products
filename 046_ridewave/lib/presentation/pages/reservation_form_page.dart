import 'package:ridewave/core/core.dart';

import '../../domain/place.dart';
import '../../domain/pricing.dart';
import '../../domain/reservation.dart';
import '../../domain/wallet.dart';
import '../actions/ride_actions.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/bits.dart';
import '../widgets/payment_sheet.dart';
import 'place_picker_page.dart';

/// Creates or edits a reservation.
class ReservationFormPage extends StatefulWidget {
  const ReservationFormPage({super.key, this.existing});

  final Reservation? existing;

  @override
  State<ReservationFormPage> createState() => _ReservationFormPageState();
}

class _ReservationFormPageState extends State<ReservationFormPage> {
  late Place _pickup = widget.existing?.pickup ?? Place.pickup;
  late Place? _destination = widget.existing?.destination;
  late RideType _type =
      widget.existing?.type ?? context.read<SettingsCubit>().state.defaultType;
  late DateTime _at = widget.existing?.at ?? _tomorrow();
  late String? _paymentId =
      widget.existing?.paymentId ?? context.defaultPayment?.id;
  late final _note = TextEditingController(text: widget.existing?.note);

  static DateTime _tomorrow() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1, 9);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickPlace({required bool pickup}) async {
    final place = await context.push<Place>(
      PlacePickerPage(
        title: pickup ? 'Pickup' : 'Where to?',
        allowCurrent: pickup,
      ),
    );
    if (place == null || !mounted) return;
    setState(() => pickup ? _pickup = place : _destination = place);
  }

  Future<void> _pickDate() async {
    final today = DateTime.now().dateOnly;
    final date = await showDatePicker(
      context: context,
      initialDate: _at.isBefore(today) ? today : _at,
      firstDate: today,
      lastDate: today.add(Reservation.horizon),
    );
    if (date == null || !mounted) return;
    setState(
      () =>
          _at = DateTime(date.year, date.month, date.day, _at.hour, _at.minute),
    );
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_at),
    );
    if (time == null || !mounted) return;
    setState(
      () =>
          _at = DateTime(_at.year, _at.month, _at.day, time.hour, time.minute),
    );
  }

  Future<void> _pay() async {
    final id = await context.sheet<String>(
      (_) => PaymentSheet(selected: _paymentId),
    );
    if (id != null && mounted) setState(() => _paymentId = id);
  }

  Future<void> _save() async {
    final cubit = context.read<CollectionCubit<Reservation>>();
    final item = Reservation(
      id: widget.existing?.id ?? newId(),
      pickup: _pickup,
      destination: _destination!,
      type: _type,
      at: _at,
      paymentId: _paymentId ?? 'cash',
      note: _note.text.trim(),
    );
    final saved = widget.existing == null
        ? await cubit.add(item)
        : await cubit.update(item);
    if (!saved || !mounted) return;
    context
      ..pop<void>()
      ..toast('Reserved for ${Fmt.weekday(_at)} at ${Fmt.time(_at)}');
  }

  @override
  Widget build(BuildContext context) {
    final destination = _destination;
    final problem =
        Reservation.validate(
          _at,
          now: DateTime.now(),
          existing: context.watch<CollectionCubit<Reservation>>().items,
          ignoreId: widget.existing?.id,
        ) ??
        (destination != null && destination.sameSpot(_pickup)
            ? 'Pickup and destination are the same'
            : null);
    final fare = destination == null
        ? null
        : Fare.quote(type: _type, km: _pickup.distanceTo(destination), at: _at);
    final payment = context.watch<CollectionCubit<PaymentMethod>>().byId(
      _paymentId ?? '',
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? 'Reserve a ride' : 'Change reservation',
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: problem == null && destination != null ? _save : null,
            child: Text(
              destination == null
                  ? 'Choose a destination'
                  : fare == null || problem != null
                  ? 'Fix the details above'
                  : 'Reserve for ${cents(fare.total)}',
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: [
                RowTile(
                  leading: const RouteDot(isStart: true),
                  title: _pickup.name,
                  subtitle: _pickup.address,
                  trailing: const Icon(Icons.edit_outlined, size: 20),
                  onTap: () => _pickPlace(pickup: true),
                ),
                const Divider(indent: 26),
                RowTile(
                  leading: const RouteDot(isStart: false),
                  title: destination?.name ?? 'Where to?',
                  subtitle: destination?.address ?? 'Choose a destination',
                  trailing: const Icon(Icons.edit_outlined, size: 20),
                  onTap: () => _pickPlace(pickup: false),
                ),
              ],
            ),
          ),
          const SectionHeader('Pickup time'),
          Row(
            spacing: 10,
            children: [
              Expanded(
                flex: 3,
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_rounded, size: 18),
                  label: Text(Fmt.weekday(_at)),
                ),
              ),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.schedule_rounded, size: 18),
                  label: Text(Fmt.time(_at)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            problem ??
                (demandAt(_at) > 1
                    ? 'Busy time: fares are '
                          '${Fmt.percent(demandAt(_at) - 1)} higher.'
                    : 'Free to cancel until ${Fmt.time(_at.subtract(const Duration(hours: 1)))}.'),
            style: context.text.bodyMedium?.copyWith(
              color: problem != null
                  ? context.colors.error
                  : context.colors.onSurfaceVariant,
            ),
          ),
          const SectionHeader('Ride type'),
          ChoiceChips<RideType>(
            values: RideType.values,
            selected: _type,
            labelOf: (t) => t.label,
            onSelected: (v) => setState(() => _type = v),
          ),
          const SizedBox(height: 8),
          Text(
            _type.pitch,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SectionHeader('Payment and note'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            onTap: _pay,
            child: RowTile(
              leading: IconBadge(
                paymentIcon(payment?.kind ?? PaymentKind.cash),
              ),
              title: payment?.label ?? 'Cash',
              subtitle: 'Charged after the ride',
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: Gap.md),
          TextField(
            controller: _note,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Note for the driver',
              hintText: 'Luggage, entrance, child seat',
            ),
          ),
        ],
      ),
    );
  }
}
