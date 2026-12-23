import 'package:parcelo/core/core.dart';

import '../../domain/address.dart';
import '../../domain/quote.dart';
import '../../domain/shipment.dart';
import '../../domain/town.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/size_picker.dart';
import '../widgets/quote_card.dart';
import 'addresses_page.dart';
import 'label_page.dart';

/// Compares postage and creates a shipping label.
class SendPage extends StatefulWidget {
  const SendPage({super.key});

  @override
  State<SendPage> createState() => _SendPageState();
}

class _SendPageState extends State<SendPage> {
  final _form = GlobalKey<FormState>();
  final _contents = TextEditingController();
  final _value = TextEditingController();
  ParcelSize _size = SizePicker.presets[1].$2;
  String? _recipientId;
  PostService _service = PostService.standard;

  @override
  void dispose() {
    _contents.dispose();
    _value.dispose();
    super.dispose();
  }

  int get _cents => ((double.tryParse(_value.text) ?? 0) * 100).round();

  Future<void> _pickRecipient() async {
    final address = await context.push<Address>(
      const AddressesPage(isPicking: true),
    );
    if (address != null && mounted) setState(() => _recipientId = address.id);
  }

  Future<void> _buy(Address from, Address to, Quote quote) async {
    if (!_form.currentState!.validate()) return;
    final price = context.read<PrefsCubit>().state.money(quote.cents);
    final cubit = context.read<CollectionCubit<Shipment>>();
    final confirmed = await context.confirm(
      title: 'Buy this label?',
      message:
          '${quote.service.label} with ${quote.service.carrier.label} to '
          '${to.town} for $price.',
      action: 'Buy for $price',
    );
    if (!confirmed || !mounted) return;
    final now = DateTime.now();
    final shipment = Shipment(
      id: newId(),
      title: _contents.text.trim(),
      carrier: quote.service.carrier,
      code: quote.service.carrier.codeFor(now.millisecondsSinceEpoch),
      party: to.name,
      origin: from.town,
      destination: to.town,
      eta: quote.arrives.add(const Duration(hours: 18)),
      isOutgoing: true,
      valueCents: _cents,
      shippingCents: quote.cents,
      events: [
        TrackingEvent(
          status: ShipmentStatus.registered,
          place: from.town,
          time: now,
        ),
      ],
    );
    if (!await cubit.add(shipment) || !mounted) return;
    setState(() {
      _contents.clear();
      _value.clear();
      _recipientId = null;
    });
    context.push<void>(LabelPage(shipmentId: shipment.id));
  }

  @override
  Widget build(BuildContext context) {
    final addresses = context.watch<CollectionCubit<Address>>();
    final from = addresses.items.where((a) => a.isHome).firstOrNull;
    final to = _recipientId == null ? null : addresses.byId(_recipientId!);
    final problem = _size.problem;
    final quotes = from == null || to == null || problem != null
        ? const <Quote>[]
        : quotesFor(
            size: _size,
            from: townNamed(from.town),
            to: townNamed(to.town),
            valueCents: _cents,
            now: DateTime.now(),
          );
    final quote = quotes.where((q) => q.service == _service).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Send a parcel')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _RouteCard(from: from, to: to, onPick: _pickRecipient),
            const SectionHeader('Size and weight'),
            SizePicker(
              size: _size,
              onChanged: (size) => setState(() => _size = size),
            ),
            if (problem != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  problem,
                  style: TextStyle(color: context.colors.error),
                ),
              )
            else if (_size.isBilledByVolume)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Bulky parcel, billed as '
                  '${(_size.billedGrams / 1000).toStringAsFixed(1)} kg.',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            const SectionHeader('Contents'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _contents,
                    validator: Validators.required,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'What is inside?',
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _value,
                    onChanged: (_) => setState(() {}),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? null
                        : Validators.number(min: 0, max: 100000)(v),
                    decoration: const InputDecoration(labelText: 'Value'),
                  ),
                ),
              ],
            ),
            const SectionHeader('Service'),
            if (quotes.isEmpty)
              Text(
                from == null
                    ? 'Set a home address first.'
                    : to == null
                    ? 'Choose a recipient to see prices.'
                    : 'Change the size to see prices.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            for (final option in quotes)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: QuoteCard(
                  quote: option,
                  isSelected: option.service == _service,
                  onTap: () => setState(() => _service = option.service),
                ),
              ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: quote == null ? null : () => _buy(from!, to!, quote),
              child: Text(
                quote == null
                    ? 'Buy label'
                    : 'Buy label, ${context.prefs.money(quote.cents)}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({
    required this.from,
    required this.to,
    required this.onPick,
  });

  final Address? from;
  final Address? to;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        ListTile(
          leading: const Icon(Icons.home_outlined),
          title: Text(from?.name ?? 'No home address'),
          subtitle: Text(
            from == null
                ? 'Add one in the address book'
                : '${from!.street}, ${from!.town}',
          ),
          onTap: () => context.push<void>(const AddressesPage()),
        ),
        const Divider(indent: 56),
        ListTile(
          leading: Icon(
            Icons.place_outlined,
            color: to == null ? context.colors.primary : null,
          ),
          title: Text(to?.name ?? 'Choose a recipient'),
          subtitle: Text(
            to == null
                ? 'From your address book'
                : '${to!.street}, ${to!.town}',
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: onPick,
        ),
      ],
    ),
  );
}
