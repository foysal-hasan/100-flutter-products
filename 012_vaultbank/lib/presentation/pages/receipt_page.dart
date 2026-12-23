import 'package:vaultbank/core/core.dart';

import '../bank_context.dart';
import '../widgets/fields.dart';
import 'transaction_page.dart';

/// Confirmation after money moved.
class ReceiptPage extends StatelessWidget {
  const ReceiptPage({super.key, required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context) {
    final bank = context.watchBank();
    final t = bank.transaction(transactionId);
    final account = bank.account(t?.accountId);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 56, 16, 24),
          children: [
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.4, end: 1),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutBack,
                builder: (_, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: const CircleAvatar(
                  radius: 44,
                  backgroundColor: Color(0xFF1F9D61),
                  child: Icon(
                    Icons.check_rounded,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: Gap.xl),
            Text(
              t == null ? 'Done' : '${Fmt.money(-t.amount)} sent',
              textAlign: TextAlign.center,
              style: context.text.headlineMedium,
            ),
            if (t != null) ...[
              Text(
                t.title,
                textAlign: TextAlign.center,
                style: context.text.titleMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Gap.xl),
              DetailCard(
                rows: [
                  DetailRow('Sent', '${Fmt.date(t.date)}, ${Fmt.time(t.date)}'),
                  DetailRow('From', account?.name ?? ''),
                  if (account != null)
                    DetailRow('New balance', Fmt.money(account.balance)),
                  DetailRow('Reference', t.reference),
                ],
              ),
            ],
            const SizedBox(height: Gap.xl),
            FilledButton(
              onPressed: () => context.pop<void>(),
              child: const Text('Done'),
            ),
            if (t != null)
              TextButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => TransactionPage(transactionId: t.id),
                  ),
                ),
                child: const Text('View details'),
              ),
          ],
        ),
      ),
    );
  }
}
