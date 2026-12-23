import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/voucher.dart';
import '../cubits/cart_cubit.dart';
import '../formatting.dart';
import '../widgets/voucher_card.dart';

class OffersPage extends StatefulWidget {
  const OffersPage({super.key});

  @override
  State<OffersPage> createState() => _OffersPageState();
}

class _OffersPageState extends State<OffersPage> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _apply(Voucher voucher) {
    final cart = context.read<CartCubit>();
    final problem = voucher.problemFor(cart.state, Clock.now());
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    cart.applyVoucher(voucher);
    context
      ..pop<void>()
      ..toast('${voucher.code} applied');
  }

  void _redeemCode() {
    final code = _code.text.trim().toUpperCase();
    final voucher = context
        .read<CollectionCubit<Voucher>>()
        .items
        .where((v) => v.code == code)
        .firstOrNull;
    if (voucher == null) {
      setState(
        () => _error = code.isEmpty ? 'Enter a code' : 'Unknown code $code',
      );
    } else {
      _apply(voucher);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartCubit>().state;
    final now = Clock.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Offers')),
      body: CollectionView<Voucher>(
        builder: (context, vouchers) {
          final active = vouchers.where((v) => v.isActive(now)).toList()
            ..sort((a, b) {
              final usable =
                  (a.problemFor(cart, now) == null ? 0 : 1) -
                  (b.problemFor(cart, now) == null ? 0 : 1);
              return usable != 0 ? usable : a.expiresAt.compareTo(b.expiresAt);
            });
          final past = vouchers.where((v) => !v.isActive(now)).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Gap.sm,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _code,
                      textCapitalization: TextCapitalization.characters,
                      onChanged: (_) => setState(() => _error = null),
                      onSubmitted: (_) => _redeemCode(),
                      decoration: InputDecoration(
                        hintText: 'Have a code?',
                        prefixIcon: const Icon(
                          Icons.confirmation_number_outlined,
                        ),
                        errorText: _error,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: _redeemCode,
                    child: const Text('Apply'),
                  ),
                ],
              ),
              const SectionHeader('Ready to use'),
              if (active.isEmpty)
                const EmptyState(
                  icon: Icons.local_offer_outlined,
                  title: 'No offers right now',
                  message: 'Redeem points in Rewards to unlock more.',
                ),
              for (final v in active)
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.md),
                  child: VoucherCard(
                    voucher: v,
                    status:
                        v.problemFor(cart, now) ??
                        (v.kind == VoucherKind.freeDelivery
                            ? 'Saves the delivery fee'
                            : 'Saves ${usd(v.discount(cart.subtotal, 0))}'),
                    actionLabel: cart.voucher?.id == v.id ? 'Applied' : 'Use',
                    onUse:
                        cart.voucher?.id == v.id ||
                            v.problemFor(cart, now) != null
                        ? null
                        : () => _apply(v),
                  ),
                ),
              if (past.isNotEmpty) const SectionHeader('Past'),
              for (final v in past)
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.md),
                  child: VoucherCard(
                    voucher: v,
                    past: true,
                    status: v.usedAt == null
                        ? 'Expired ${Fmt.dayMonth(v.expiresAt)}'
                        : 'Used ${Fmt.dayMonth(v.usedAt!)}',
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
