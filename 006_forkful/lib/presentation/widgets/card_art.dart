import 'package:forkful/core/core.dart';

/// Picture of a bank card.
class CardArt extends StatelessWidget {
  const CardArt({
    super.key,
    required this.network,
    required this.number,
    required this.holder,
    required this.expiry,
    this.dimmed = false,
  });

  final String network;
  final String number;
  final String holder;
  final String expiry;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    const white = Colors.white;
    final small = context.text.labelSmall?.copyWith(
      color: white.withValues(alpha: 0.75),
    );
    return Opacity(
      opacity: dimmed ? 0.5 : 1,
      child: Container(
        height: 176,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: switch (network) {
              'Visa' => const [Color(0xFFE23E3E), Color(0xFF8E1F2F)],
              'Mastercard' => const [Color(0xFF3A3F4B), Color(0xFF15171D)],
              'Amex' => const [Color(0xFF1F7A8C), Color(0xFF0B3C49)],
              _ => const [Color(0xFF7D6E66), Color(0xFF473D38)],
            },
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.contactless_rounded, color: white),
                const Spacer(),
                Text(
                  network,
                  style: context.text.titleLarge?.copyWith(color: white),
                ),
              ],
            ),
            const Spacer(),
            FittedBox(
              child: Text(
                number,
                style: context.text.titleLarge?.copyWith(
                  color: white,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Card holder', style: small),
                      Text(
                        holder,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelLarge?.copyWith(color: white),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Expires', style: small),
                    Text(
                      expiry,
                      style: context.text.labelLarge?.copyWith(color: white),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
