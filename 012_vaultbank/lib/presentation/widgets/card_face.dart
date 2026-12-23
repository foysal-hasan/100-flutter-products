import 'package:vaultbank/core/core.dart';

import '../../domain/bank_card.dart';

/// Payment card in its real-world proportions.
class CardFace extends StatelessWidget {
  const CardFace(this.card, {super.key, this.showNumber = false});

  final BankCard card;
  final bool showNumber;

  @override
  Widget build(BuildContext context) {
    final expiry = Fmt.pattern('MM/yy', card.expiry);
    final spaced = [
      for (var i = 0; i < 16; i += 4)
        showNumber || i == 12 ? card.number.substring(i, i + 4) : '••••',
    ].join('  ');
    final status = card.isCancelled
        ? 'Cancelled'
        : card.isFrozen
        ? 'Frozen'
        : card.isVirtual
        ? 'Virtual'
        : null;
    return AspectRatio(
      aspectRatio: 1.62,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ArtTile(
            color: Color(card.color),
            seed: card.last4.hashCode,
            radius: 20,
          ),
          if (card.isFrozen || card.isCancelled)
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF8FA3C4).withValues(alpha: 0.42),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          card.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (status != null) Pill(status, color: Colors.white),
                      const SizedBox(width: Gap.sm),
                      Icon(
                        card.isFrozen
                            ? Icons.ac_unit_rounded
                            : Icons.contactless_outlined,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: Gap.lg),
                  const _Chip(),
                  const Spacer(),
                  FittedBox(
                    child: Text(
                      spaced,
                      style: context.text.titleLarge?.copyWith(
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(child: Text('Valid until $expiry')),
                      Text(
                        'VaultBank',
                        style: context.text.labelLarge?.copyWith(
                          color: const Color(0xFFFCA311),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip();

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 28,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(6),
      gradient: const LinearGradient(
        colors: [Color(0xFFF7D588), Color(0xFFD29A2E)],
      ),
    ),
    child: const Icon(
      Icons.grid_3x3_rounded,
      size: 18,
      color: Color(0x66503A0C),
    ),
  );
}
