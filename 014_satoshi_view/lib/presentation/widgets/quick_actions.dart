import 'package:satoshi_view/core/core.dart';

import '../../domain/transaction.dart';
import '../pages/tx_form_page.dart';
import 'tx_tile.dart';

/// One-tap entry points for the common transactions.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final type in const [
        TxType.buy,
        TxType.sell,
        TxType.transfer,
        TxType.reward,
      ])
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.push<void>(TxFormPage(type: type)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: type == TxType.buy
                        ? context.colors.primary
                        : context.colors.primary.withValues(alpha: 0.16),
                    child: Icon(
                      type.icon,
                      size: 22,
                      color: type == TxType.buy
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(type.label, style: context.text.labelMedium),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}
