import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../cubits/booking_cubit.dart';
import 'office_view.dart';

/// Applies one promo code or one reward to the current booking.
class DiscountSection extends StatefulWidget {
  const DiscountSection({super.key, required this.balance});

  final int balance;

  @override
  State<DiscountSection> createState() => _DiscountSectionState();
}

class _DiscountSectionState extends State<DiscountSection> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _apply() {
    final booking = context.read<BookingCubit>();
    final subtotal = booking.state
        .quote(SeatMap(booking.state.screening, const []))
        .subtotalCents;
    final promo = context.read<CollectionCubit<PromoCode>>().byId(
      _code.text.trim().toUpperCase(),
    );
    final problem = promo == null
        ? 'We do not know this code'
        : promo.problem(subtotal, DateTime.now());
    setState(() => _error = problem);
    if (problem == null) {
      booking.usePromo(promo);
      FocusScope.of(context).unfocus();
    }
  }

  void _useReward(Reward reward) {
    final booking = context.read<BookingCubit>();
    if (booking.state.reward == reward) {
      booking.useReward(null);
      return;
    }
    if (reward.snackId case final snackId?) {
      final snack = context.read<CollectionCubit<Snack>>().byId(snackId);
      if (snack != null && !booking.state.snacks.containsKey(snack)) {
        booking.setSnack(snack, 1);
        context.toast('${snack.name} added to your order');
      }
    }
    setState(() => _error = null);
    booking.useReward(reward);
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingCubit>();
    final promo = booking.state.promo;
    final affordable = context
        .watch<CollectionCubit<Reward>>()
        .items
        .where((r) => r.points <= widget.balance)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (promo != null)
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
            child: Row(
              children: [
                Icon(Icons.local_offer_rounded, color: context.amber),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${promo.id}: ${promo.detail}',
                    style: context.text.titleSmall,
                  ),
                ),
                IconButton(
                  tooltip: 'Remove code',
                  onPressed: () => booking.usePromo(null),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          )
        else
          TextField(
            controller: _code,
            textCapitalization: TextCapitalization.characters,
            onSubmitted: (_) => _apply(),
            decoration: InputDecoration(
              hintText: 'Promo code',
              errorText: _error,
              suffixIcon: TextButton(
                onPressed: _apply,
                child: const Text('Apply'),
              ),
            ),
          ),
        if (affordable.isNotEmpty) ...[
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                for (final reward in affordable)
                  FilterChip(
                    label: Text(
                      '${reward.name}, ${reward.points} pts',
                      style: TextStyle(
                        color: booking.state.reward == reward
                            ? context.colors.onPrimary
                            : null,
                      ),
                    ),
                    selected: booking.state.reward == reward,
                    onSelected: (_) => _useReward(reward),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
