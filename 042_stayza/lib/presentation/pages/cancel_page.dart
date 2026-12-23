import 'package:stayza/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/listing.dart';
import '../stay_context.dart';
import '../widgets/listing_card.dart';

/// Shows what a cancellation returns before it happens.
class CancelPage extends StatefulWidget {
  const CancelPage({super.key, required this.booking, required this.listing});

  final Booking booking;
  final Listing listing;

  @override
  State<CancelPage> createState() => _CancelPageState();
}

class _CancelPageState extends State<CancelPage> {
  bool _busy = false;

  Future<void> _cancel() async {
    setState(() => _busy = true);
    final refund = await context.cancelStay(widget.booking, widget.listing);
    if (!mounted) return;
    setState(() => _busy = false);
    if (refund == null) return;
    context
      ..toast(
        refund == 0
            ? 'Stay cancelled'
            : 'Stay cancelled, ${exact(refund / 100)} is on its way',
      )
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final now = DateTime.now();
    final paid = booking.paidCents ?? booking.totalCents;
    final refund = booking.refundIfCancelled(widget.listing.policy, now);
    final deadline = widget.listing.policy.fullRefundUntil(
      checkIn: booking.checkIn,
      bookedAt: booking.bookedAt ?? booking.checkIn,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Cancel stay')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          ListingRow(widget.listing),
          const SizedBox(height: 28),
          Center(
            child: ProgressRing(
              value: paid == 0 ? 0 : refund / paid,
              size: 170,
              thickness: 14,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(exact(refund / 100), style: context.text.headlineSmall),
                  const Text('comes back'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          AppCard(
            child: Column(
              spacing: 10,
              children: [
                for (final (label, value) in [
                  ('You paid', exact(paid / 100)),
                  ('Kept by the host', exact((paid - refund) / 100)),
                  ('Refund', exact(refund / 100)),
                ])
                  Row(
                    children: [
                      Expanded(child: Text(label)),
                      Text(value, style: context.text.titleSmall),
                    ],
                  ),
              ],
            ),
          ),
          SectionHeader('${widget.listing.policy.label} policy'),
          Text(widget.listing.policy.summary, style: context.text.bodyLarge),
          const SizedBox(height: 8),
          Text(
            now.isAfter(deadline)
                ? 'The full refund ended ${Fmt.weekday(deadline)}.'
                : 'Full refund until ${Fmt.weekday(deadline)}, '
                      '${Fmt.time(deadline)}.',
            style: context.text.titleSmall,
          ),
          const SizedBox(height: 28),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.error,
              foregroundColor: context.colors.onError,
            ),
            onPressed: _busy ? null : _cancel,
            child: const Text('Cancel this stay'),
          ),
          TextButton(onPressed: context.pop, child: const Text('Keep my stay')),
        ],
      ),
    );
  }
}
