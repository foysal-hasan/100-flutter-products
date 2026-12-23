import 'package:flutter/services.dart';
import 'package:parcelo/core/core.dart';

import '../../domain/address.dart';
import '../../domain/carrier.dart';
import '../../domain/quote.dart';
import '../../domain/shipment.dart';
import '../../domain/town.dart';
import '../widgets/common.dart';

/// Starts tracking a parcel, or edits the details of [shipment].
class AddParcelPage extends StatefulWidget {
  const AddParcelPage({super.key, this.shipment});

  final Shipment? shipment;

  @override
  State<AddParcelPage> createState() => _AddParcelPageState();
}

class _AddParcelPageState extends State<AddParcelPage> {
  final _form = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.shipment?.code);
  late final _title = TextEditingController(text: widget.shipment?.title);
  late final _party = TextEditingController(text: widget.shipment?.party);
  late final _notes = TextEditingController(text: widget.shipment?.notes);
  late final _value = TextEditingController(
    text: (widget.shipment?.valueCents ?? 0) == 0
        ? ''
        : (widget.shipment!.valueCents / 100).toStringAsFixed(2),
  );
  late String _origin = widget.shipment?.origin ?? towns[1].name;
  late DateTime _due =
      widget.shipment?.eta ??
      addWorkingDays(DateTime.now(), 3).add(const Duration(hours: 18));

  bool get _isEditing => widget.shipment != null;

  @override
  void dispose() {
    for (final c in [_code, _title, _party, _notes, _value]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (!mounted) return;
    if (text == null || text.trim().isEmpty) {
      context.toast('The clipboard is empty');
      return;
    }
    setState(() => _code.text = cleanCode(text));
  }

  Future<void> _pickDue() async {
    final now = DateTime.now().dateOnly;
    final day = await showDatePicker(
      context: context,
      initialDate: _due.isBefore(now) ? now : _due,
      firstDate: now,
      lastDate: now.add(const Duration(days: 120)),
    );
    if (day != null && mounted) {
      setState(() => _due = day.add(const Duration(hours: 18)));
    }
  }

  String? _codeError(String? input) {
    if (_isEditing) return null;
    final warning = codeWarning(input ?? '');
    if (warning != null) return warning;
    if (detectCarrier(input ?? '') == null) {
      return 'Use 8 to 20 letters and digits';
    }
    final isKnown = context.read<CollectionCubit<Shipment>>().items.any(
      (s) => s.code == cleanCode(input!),
    );
    return isKnown ? 'You already track this parcel' : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Shipment>>();
    final cents = ((double.tryParse(_value.text) ?? 0) * 100).round();
    final party = _party.text.trim();
    if (widget.shipment case final shipment?) {
      cubit.update(
        shipment.copyWith(
          title: _title.text.trim(),
          party: party,
          notes: _notes.text.trim(),
          valueCents: cents,
          eta: _due,
        ),
      );
    } else {
      final home = context
          .read<CollectionCubit<Address>>()
          .items
          .where((a) => a.isHome)
          .firstOrNull;
      cubit.add(
        Shipment(
          id: newId(),
          title: _title.text.trim(),
          carrier: detectCarrier(_code.text)!,
          code: cleanCode(_code.text),
          party: party,
          origin: _origin,
          destination: home?.town ?? towns.first.name,
          eta: _due,
          valueCents: cents,
          notes: _notes.text.trim(),
          events: [
            TrackingEvent(
              status: ShipmentStatus.registered,
              place: _origin,
              time: DateTime.now(),
            ),
          ],
        ),
      );
    }
    context
      ..pop<void>()
      ..toast(_isEditing ? 'Parcel updated' : 'Tracking started');
  }

  @override
  Widget build(BuildContext context) {
    final carrier = detectCarrier(_code.text);
    final warning = codeWarning(_code.text);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit parcel' : 'Track a parcel'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextFormField(
              controller: _code,
              enabled: !_isEditing,
              autofocus: !_isEditing,
              validator: _codeError,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: 'Tracking code',
                hintText: 'SW 482 103 374',
                suffixIcon: _isEditing
                    ? null
                    : IconButton(
                        tooltip: 'Paste',
                        onPressed: _paste,
                        icon: const Icon(Icons.content_paste_rounded),
                      ),
              ),
            ),
            if (_code.text.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  if (carrier != null) ...[
                    CarrierMark(carrier, size: 28),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      warning ??
                          (carrier == null
                              ? 'Keep typing, codes have 8 to 20 characters'
                              : carrier == Carrier.other
                              ? 'Unknown format, tracked as another carrier'
                              : '${carrier.label}, code checked'),
                      style: context.text.bodyMedium?.copyWith(
                        color: warning == null
                            ? context.colors.onSurfaceVariant
                            : context.colors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            TextFormField(
              controller: _title,
              validator: Validators.required,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'What is inside?'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _party,
              validator: Validators.required,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: widget.shipment?.isOutgoing ?? false
                    ? 'Recipient'
                    : 'Shop or sender',
              ),
            ),
            const SizedBox(height: 14),
            if (!_isEditing) ...[
              DropdownButtonFormField<String>(
                initialValue: _origin,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Sent from'),
                items: [
                  for (final town in towns)
                    DropdownMenuItem(value: town.name, child: Text(town.name)),
                ],
                onChanged: (name) => setState(() => _origin = name!),
              ),
              const SizedBox(height: 14),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickDue,
                    borderRadius: BorderRadius.circular(8),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Due',
                        suffixIcon: Icon(
                          Icons.calendar_today_rounded,
                          size: 19,
                        ),
                      ),
                      child: Text(Fmt.weekday(_due), maxLines: 1),
                    ),
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _value,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? null
                        : Validators.number(min: 0, max: 1000000)(v),
                    decoration: const InputDecoration(
                      labelText: 'Value',
                      helperText: 'Needed for claims',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notes,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: FilledButton(
          onPressed: _save,
          child: Text(_isEditing ? 'Save changes' : 'Start tracking'),
        ),
      ),
    );
  }
}
