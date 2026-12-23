import 'package:calcify/core/core.dart';

import '../../domain/maths_tools.dart';
import '../widgets/shared.dart';

class DatesPage extends StatefulWidget {
  const DatesPage({super.key});

  @override
  State<DatesPage> createState() => _DatesPageState();
}

class _DatesPageState extends State<DatesPage> with NumberInputs {
  DateTime _from = DateTime.now().dateOnly;
  late DateTime _to = DateTime(_from.year, _from.month + 3, _from.day);

  Future<DateTime?> _pick(DateTime initial) => showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(1900),
    lastDate: DateTime(2200),
  );

  @override
  void initState() {
    super.initState();
    controllerOf('add', '90');
  }

  @override
  Widget build(BuildContext context) {
    final span = dateSpan(_from, _to);
    final add = numberOf('add')?.round();
    final shifted = add == null || add.abs() > 100000
        ? null
        : DateTime(_from.year, _from.month, _from.day + add);
    return ToolScaffold(
      title: 'Dates',
      children: [
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: _DateField(
                label: 'From',
                date: _from,
                onTap: () async {
                  final date = await _pick(_from);
                  if (date != null && mounted) setState(() => _from = date);
                },
              ),
            ),
            Expanded(
              child: _DateField(
                label: 'To',
                date: _to,
                onTap: () async {
                  final date = await _pick(_to);
                  if (date != null && mounted) setState(() => _to = date);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AnswerCard(
          label: 'Between them',
          value: '${span.days} ${span.days == 1 ? 'day' : 'days'}',
          detail:
              '${span.months} ${span.months == 1 ? 'month' : 'months'} and '
              '${span.extraDays} ${span.extraDays == 1 ? 'day' : 'days'}',
        ),
        const SizedBox(height: 12),
        ResultCard([
          ResultRow('Weekdays', '${span.weekdays}'),
          ResultRow('Weekend days', '${span.days - span.weekdays}'),
          ResultRow('Weeks', context.shown(span.days / 7, decimals: 1)),
        ]),
        const SectionHeader('Add or subtract days'),
        numberField('add', 'Days from ${Fmt.dayMonth(_from)}'),
        const SizedBox(height: 12),
        if (shifted == null)
          const InputHint('Enter a whole number of days.')
        else
          ResultCard([
            ResultRow(
              'Lands on',
              '${Fmt.pattern('EEEE', shifted)}, ${Fmt.date(shifted)}',
            ),
          ]),
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.date,
    required this.onTap,
  });

  final String label;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(Fmt.date(date), style: context.text.titleMedium),
        Text(Fmt.pattern('EEEE', date), style: context.text.bodySmall),
      ],
    ),
  );
}
