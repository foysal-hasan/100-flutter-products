import 'package:forkful/core/core.dart';

import '../../domain/voucher.dart';
import '../formatting.dart';

/// Ticket-shaped voucher with a perforated stub.
class VoucherCard extends StatelessWidget {
  const VoucherCard({
    super.key,
    required this.voucher,
    required this.status,
    this.actionLabel = 'Use',
    this.onUse,
    this.past = false,
  });

  final Voucher voucher;
  final String status;
  final String actionLabel;
  final VoidCallback? onUse;
  final bool past;

  @override
  Widget build(BuildContext context) {
    final tone = past
        ? context.colors.onSurfaceVariant
        : context.colors.primary;
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Opacity(
      opacity: past ? 0.6 : 1,
      child: Card(
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 74,
                color: tone.withValues(alpha: 0.12),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(8),
                child: FittedBox(
                  child: Text(switch (voucher.kind) {
                    VoucherKind.percent => '${voucher.value}%',
                    VoucherKind.fixed => usdWhole(voucher.value),
                    VoucherKind.freeDelivery => 'FREE',
                  }, style: context.text.headlineSmall?.copyWith(color: tone)),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 3,
                    children: [
                      Text(voucher.title, style: context.text.titleSmall),
                      Text(
                        [
                          voucher.code,
                          if (voucher.minSpend > 0)
                            'min ${usdWhole(voucher.minSpend)}',
                          if (!past) 'to ${Fmt.dayMonth(voucher.expiresAt)}',
                        ].join('  ·  '),
                        style: muted,
                      ),
                      Text(
                        status,
                        style: context.text.labelMedium?.copyWith(
                          color: onUse != null ? tone : null,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!past)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: TextButton(onPressed: onUse, child: Text(actionLabel)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
