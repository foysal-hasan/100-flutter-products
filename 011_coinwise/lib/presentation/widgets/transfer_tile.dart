import 'package:coinwise/core/core.dart';

import '../../domain/wallet.dart';
import '../books_context.dart';

/// Transfer row as seen from [walletId]. Opens details with a delete action.
class TransferTile extends StatelessWidget {
  const TransferTile({
    super.key,
    required this.transfer,
    required this.walletId,
    required this.otherName,
  });

  final Transfer transfer;
  final String walletId;
  final String otherName;

  Future<void> _open(BuildContext context) async {
    final cubit = context.read<CollectionCubit<Transfer>>();
    final delete = await context.sheet<bool>(
      (_) => _TransferSheet(transfer: transfer),
    );
    if (delete != true || !await cubit.remove(transfer.id)) return;
    if (context.mounted) {
      context.undoable('Transfer deleted', () => cubit.add(transfer));
    }
  }

  @override
  Widget build(BuildContext context) {
    final effect = transfer.effectOn(walletId);
    return InkWell(
      onTap: () => _open(context),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: context.colors.onSurface.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.swap_horiz_rounded, size: 20),
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${effect < 0 ? 'To' : 'From'} $otherName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    [
                      if (transfer.note.isNotEmpty) transfer.note,
                      Fmt.dayMonth(transfer.date),
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              context.watchPreferences().signed(effect),
              style: context.text.titleSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransferSheet extends StatelessWidget {
  const _TransferSheet({required this.transfer});

  final Transfer transfer;

  @override
  Widget build(BuildContext context) {
    final books = context.watchBooks();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.watchPreferences().money(transfer.amount),
          style: context.text.headlineMedium,
        ),
        const SizedBox(height: Gap.sm),
        Text(
          '${books.walletName(transfer.fromId)} to '
          '${books.walletName(transfer.toId)}',
          style: context.text.titleMedium,
        ),
        Text(
          [
            Fmt.date(transfer.date),
            if (transfer.note.isNotEmpty) transfer.note,
          ].join(' · '),
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.xl),
        OutlinedButton.icon(
          onPressed: () => context.pop(true),
          icon: const Icon(Icons.delete_outline_rounded),
          label: const Text('Delete transfer'),
        ),
        const SizedBox(height: 6),
        Text(
          'Both balances change back when you delete it.',
          textAlign: TextAlign.center,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
