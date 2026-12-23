import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../cubits/career_desk.dart';
import '../cubits/preferences_cubit.dart';
import 'blocks.dart';
import 'form_fields.dart';

class OfferCard extends StatelessWidget {
  const OfferCard({super.key, required this.application});

  final Application application;

  @override
  Widget build(BuildContext context) {
    final offer = application.offer!;
    final symbol = context.watch<PreferencesCubit>().state.currency.symbol;
    final expired = offer.isExpired(DateTime.now());
    return RowGroup(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Fmt.money(
                        offer.total * 1000,
                        symbol: symbol,
                        decimals: 0,
                      ),
                      style: context.text.headlineSmall?.copyWith(
                        color: const Color(0xFF059669),
                      ),
                    ),
                    const Muted('a year, bonus included'),
                  ],
                ),
              ),
              if (application.status.isActive)
                IconButton(
                  tooltip: 'Edit offer',
                  onPressed: () =>
                      context.sheet<void>((_) => OfferForm(application)),
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
          ),
        ),
        DetailRow('Base salary', '$symbol${offer.base}k'),
        DetailRow('Bonus', '${offer.bonusPercent}%'),
        DetailRow('Holidays', '${offer.holidays} days'),
        DetailRow('Office days a week', '${offer.officeDays}'),
        DetailRow(
          expired ? 'Expired' : 'Reply by',
          Fmt.date(offer.replyBy),
          color: expired ? context.colors.error : null,
        ),
      ],
    );
  }
}

class OfferForm extends StatefulWidget {
  const OfferForm(this.application, {super.key});

  final Application application;

  @override
  State<OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends State<OfferForm> {
  final _form = GlobalKey<FormState>();
  late final _old = widget.application.offer;
  late final _base = TextEditingController(text: _old?.base.toString());
  late final _bonus = TextEditingController(text: '${_old?.bonusPercent ?? 0}');
  late final _holidays = TextEditingController(text: '${_old?.holidays ?? 25}');
  late var _office = _old?.officeDays ?? 2;
  late var _replyBy =
      _old?.replyBy ?? DateTime.now().add(const Duration(days: 7));

  @override
  void dispose() {
    _base.dispose();
    _bonus.dispose();
    _holidays.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    CareerDesk.of(context).saveOffer(
      widget.application,
      Offer(
        base: int.parse(_base.text.trim()),
        bonusPercent: int.parse(_bonus.text.trim()),
        holidays: int.parse(_holidays.text.trim()),
        officeDays: _office,
        replyBy: _replyBy,
      ),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Offer details', style: context.text.titleLarge),
        CountField(
          controller: _base,
          label: 'Base salary, thousands a year',
          min: 1,
          max: 2000,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: CountField(controller: _bonus, label: 'Bonus %', max: 200),
            ),
            Expanded(
              child: CountField(
                controller: _holidays,
                label: 'Holidays',
                max: 100,
              ),
            ),
          ],
        ),
        Text('Office days a week', style: context.text.titleSmall),
        WrapChips<int>(
          values: const [0, 1, 2, 3, 4, 5],
          selected: _office,
          labelOf: (d) => '$d',
          onSelected: (d) => setState(() => _office = d),
        ),
        DateField(
          label: 'Reply by',
          value: _replyBy,
          onChanged: (d) => setState(() => _replyBy = d),
        ),
        FilledButton(onPressed: _save, child: const Text('Save offer')),
      ],
    ),
  );
}
