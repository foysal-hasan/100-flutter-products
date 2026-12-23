import 'package:keysafe/core/core.dart';

import '../../domain/item.dart';

/// Drawing of the card with everything secret left out.
class PaymentCard extends StatelessWidget {
  const PaymentCard({super.key, required this.item});

  final VaultItem item;

  @override
  Widget build(BuildContext context) {
    final expiry = parseExpiry(item.fields[FieldKey.expiry] ?? '');
    final isExpired = expiry != null && expiry.isBefore(DateTime.now());
    TextStyle? white(TextStyle? style) => style?.copyWith(color: Colors.white);
    return AspectRatio(
      aspectRatio: 1.7,
      child: ArtTile(
        color: isExpired ? const Color(0xFF57606F) : const Color(0xFF14406B),
        seed: item.id.codeUnits.fold(0, (a, b) => a + b),
        radius: 18,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: white(context.text.titleMedium),
                    ),
                  ),
                  const Icon(Icons.contactless_rounded, color: Colors.white),
                ],
              ),
              const Spacer(),
              Container(
                width: 42,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8C77A),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 14),
              FittedBox(
                child: Text(
                  '••••  ••••  ••••  '
                  '${lastDigits(item.fields[FieldKey.cardNumber] ?? '')}',
                  style: white(context.text.headlineSmall),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.fields[FieldKey.cardholder] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: white(context.text.titleSmall),
                    ),
                  ),
                  Text(
                    isExpired ? 'Expired' : item.fields[FieldKey.expiry] ?? '',
                    style: white(context.text.titleSmall),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
