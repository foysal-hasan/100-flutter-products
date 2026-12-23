import 'package:calcify/core/core.dart';

import '../../domain/finance.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/shared.dart';

class TipPage extends StatefulWidget {
  const TipPage({super.key});

  @override
  State<TipPage> createState() => _TipPageState();
}

class _TipPageState extends State<TipPage> with NumberInputs {
  double _tip = 12;
  int _people = 3;
  bool _roundsUp = false;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    controllerOf('bill', '86.40');
    final bill = centsOf('bill');
    final split = bill == null || bill == 0
        ? null
        : TipSplit.of(
            billCents: bill,
            tipPercent: _tip,
            people: _people,
            roundsUp: _roundsUp,
          );
    return ToolScaffold(
      title: 'Tip and split',
      children: [
        numberField('bill', 'Bill', prefix: '${settings.currency} '),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: Text('Tip', style: context.text.titleSmall)),
            Text('${_tip.round()}%', style: context.text.titleLarge),
          ],
        ),
        Slider(
          value: _tip,
          max: 30,
          divisions: 30,
          onChanged: (v) => setState(() => _tip = v),
        ),
        Row(
          children: [
            Expanded(child: Text('People', style: context.text.titleSmall)),
            QuantityStepper(
              value: _people,
              max: 30,
              onChanged: (v) => setState(() => _people = v),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Round each share up'),
          subtitle: const Text('The extra goes to the tip'),
          value: _roundsUp,
          onChanged: (v) => setState(() => _roundsUp = v),
        ),
        const SizedBox(height: 12),
        if (split == null)
          const InputHint('Enter the bill to see the shares.')
        else ...[
          AnswerCard(
            label: _people == 1 ? 'You pay' : 'Each person pays',
            value: settings.money(split.shares.last),
            detail: _shareNote(split, settings),
          ),
          const SizedBox(height: 12),
          ResultCard([
            ResultRow('Tip', settings.money(split.tip)),
            ResultRow('Total', settings.money(split.total)),
          ]),
        ],
      ],
    );
  }

  String? _shareNote(TipSplit split, CalcSettings settings) {
    final more = split.shares.where((s) => s > split.shares.last).length;
    if (more == 0) return null;
    final amount = settings.money(split.shares.first);
    return more == 1 ? 'One person pays $amount' : '$more people pay $amount';
  }
}
