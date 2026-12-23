import 'package:parkspot/core/core.dart';

import '../../domain/pricing.dart';
import '../cubits/parking_desk.dart';

class TopUpSheet extends StatefulWidget {
  const TopUpSheet({super.key});

  @override
  State<TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends State<TopUpSheet> {
  static const _amounts = [1000, 2500, 5000, 10000];

  int _cents = 2500;
  bool _isBusy = false;

  Future<void> _confirm() async {
    setState(() => _isBusy = true);
    final isDone = await ParkingDesk.of(context).topUp(_cents);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (!isDone) return;
    context
      ..pop<void>()
      ..toast('${money(_cents)} added to your wallet');
  }

  @override
  Widget build(BuildContext context) {
    final desk = ParkingDesk.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Top up', style: context.text.titleLarge),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.6,
          children: [
            for (final cents in _amounts)
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => _cents = cents),
                child: Ink(
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: cents == _cents
                          ? context.colors.primary
                          : context.colors.outlineVariant,
                      width: cents == _cents ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      Fmt.money(cents / 100, decimals: 0),
                      style: context.text.titleLarge,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'From ${desk.card?.label ?? 'your card'}. '
          'New balance ${money(desk.balance + _cents)}.',
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _isBusy ? null : _confirm,
          child: Text('Add ${money(_cents)}'),
        ),
      ],
    );
  }
}
