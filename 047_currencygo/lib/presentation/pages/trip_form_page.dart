import 'package:currencygo/core/core.dart';

import '../../domain/trip.dart';
import '../travel_context.dart';
import '../widgets/bits.dart';
import '../widgets/currency_badge.dart';
import 'currency_picker_page.dart';

/// Creates or edits a trip. The budget is entered in the home currency.
class TripFormPage extends StatefulWidget {
  const TripFormPage({super.key, this.existing});

  final Trip? existing;

  @override
  State<TripFormPage> createState() => _TripFormPageState();
}

class _TripFormPageState extends State<TripFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _budget = TextEditingController(
    text: (widget.existing?.budgetUsd ?? 0) == 0
        ? ''
        : (widget.existing!.budgetUsd * context.home.rate).toStringAsFixed(0),
  );
  late String _code = widget.existing?.code ?? 'EUR';
  late int _travellers = widget.existing?.travellers ?? 1;
  late DateTimeRange _dates = widget.existing == null
      ? DateTimeRange(
          start: DateTime.now().dateOnly,
          end: DateTime.now().dateOnly.add(const Duration(days: 6)),
        )
      : DateTimeRange(start: widget.existing!.start, end: widget.existing!.end);

  @override
  void dispose() {
    _name.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      initialDateRange: _dates,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 3),
    );
    if (range != null && mounted) setState(() => _dates = range);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Trip>>();
    final budget = double.tryParse(_budget.text.trim()) ?? 0;
    final trip = Trip(
      id: widget.existing?.id ?? newId(),
      name: _name.text.trim(),
      code: _code,
      start: _dates.start,
      end: _dates.end,
      budgetUsd: budget / context.home.rate,
      travellers: _travellers,
    );
    final saved = widget.existing == null
        ? await cubit.add(trip)
        : await cubit.update(trip);
    if (saved && mounted) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    context.watchCurrencies();
    final currency = context.currency(_code);
    final days = _dates.duration.inDays + 1;
    final budget = double.tryParse(_budget.text.trim()) ?? 0;
    final home = context.watchHome();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New trip' : 'Edit trip'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            TextFormField(
              controller: _name,
              maxLength: 30,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(
                labelText: 'Trip name',
                hintText: 'Lisbon in spring',
              ),
            ),
            const SizedBox(height: Gap.sm),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [
                    if (currency != null)
                      RowTile(
                        leading: CurrencyBadge(currency),
                        title: currency.name,
                        subtitle: 'Local currency',
                        trailing: const Icon(Icons.expand_more_rounded),
                        onTap: () => pickCurrency(
                          context,
                          title: 'Local currency',
                          selected: _code,
                          onPicked: (v) => setState(() => _code = v),
                        ),
                      ),
                    const Divider(indent: 58),
                    RowTile(
                      leading: const IconBadge(Icons.date_range_rounded),
                      title:
                          '${Fmt.dayMonth(_dates.start)} to '
                          '${Fmt.dayMonth(_dates.end)}',
                      subtitle: '$days day${days == 1 ? '' : 's'}',
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: _pickDates,
                    ),
                    const Divider(indent: 58),
                    RowTile(
                      leading: const IconBadge(Icons.group_outlined),
                      title: 'Travellers',
                      subtitle: 'For the cost per person',
                      trailing: QuantityStepper(
                        value: _travellers,
                        max: 12,
                        onChanged: (v) => setState(() => _travellers = v),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Gap.xl),
            TextFormField(
              controller: _budget,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              validator: (v) => (v ?? '').trim().isEmpty
                  ? null
                  : Validators.number(min: 0, max: 100000000)(v),
              decoration: InputDecoration(
                labelText: 'Total budget, optional',
                suffixText: home.id,
                helperText: budget > 0
                    ? 'About ${home.format(budget / days)} a day'
                    : 'Leave empty to only track spending',
              ),
            ),
            const SizedBox(height: Gap.xl),
            FilledButton(onPressed: _save, child: const Text('Save trip')),
          ],
        ),
      ),
    );
  }
}
