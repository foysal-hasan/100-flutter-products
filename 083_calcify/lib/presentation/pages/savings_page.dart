import 'package:calcify/core/core.dart';

import '../../domain/finance.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/shared.dart';

class SavingsPage extends StatefulWidget {
  const SavingsPage({super.key});

  @override
  State<SavingsPage> createState() => _SavingsPageState();
}

class _SavingsPageState extends State<SavingsPage> with NumberInputs {
  int _years = 15;

  @override
  void initState() {
    super.initState();
    controllerOf('start', '2,000');
    controllerOf('monthly', '250');
    controllerOf('rate', '5');
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final start = centsOf('start') ?? 0;
    final monthly = centsOf('monthly') ?? 0;
    final rate = numberOf('rate') ?? 0;
    final isValid = start + monthly > 0 && rate >= 0 && rate <= 50;
    final growth = isValid
        ? savingsGrowth(
            startCents: start,
            monthlyCents: monthly,
            yearlyRate: rate,
            years: _years,
          )
        : const <int>[];
    final paidIn = start + monthly * 12 * _years;
    return ToolScaffold(
      title: 'Savings',
      children: [
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: numberField(
                'start',
                'Start with',
                prefix: '${settings.currency} ',
              ),
            ),
            Expanded(
              child: numberField(
                'monthly',
                'Each month',
                prefix: '${settings.currency} ',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        numberField('rate', 'Yearly return', suffix: '%'),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: Text('Time', style: context.text.titleSmall)),
            Text(
              '$_years ${_years == 1 ? 'year' : 'years'}',
              style: context.text.titleLarge,
            ),
          ],
        ),
        Slider(
          value: _years.toDouble(),
          min: 1,
          max: 50,
          divisions: 49,
          onChanged: (v) => setState(() => _years = v.round()),
        ),
        const SizedBox(height: 8),
        if (!isValid)
          const InputHint('Enter an amount and a return between 0 and 50%.')
        else ...[
          AnswerCard(
            label: 'You will have',
            value: settings.money(growth.last),
            detail:
                'Returns make up '
                '${Fmt.percent((growth.last - paidIn) / growth.last)} of it',
          ),
          const SizedBox(height: 12),
          AppCard(child: YearBars(growth)),
          const SizedBox(height: 12),
          ResultCard([
            ResultRow('You put in', settings.money(paidIn)),
            ResultRow('Returns', settings.money(growth.last - paidIn)),
          ]),
          const SizedBox(height: 12),
          Text(
            'Assumes the same return every month and no fees or tax.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
