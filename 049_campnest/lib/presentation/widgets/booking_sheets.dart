import 'package:campnest/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/site.dart';
import '../../domain/stay.dart';
import 'bits.dart';

/// Shows what comes back under the site's policy before cancelling.
class CancelSheet extends StatelessWidget {
  const CancelSheet({super.key, required this.booking, required this.site});

  final Booking booking;
  final Campsite site;

  Future<void> _cancel(BuildContext context, int refund) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = await context.read<CollectionCubit<Booking>>().update(
      booking.cancel(refund),
    );
    if (!saved) return;
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          refund == 0
              ? 'Booking cancelled'
              : 'Booking cancelled, ${cents(refund)} on its way',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final refund = booking.refund(site.policy, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Cancel your stay?', style: context.text.titleLarge),
        const SizedBox(height: 4),
        Text(
          site.policy.summary,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.lg),
        AppCard(
          child: Column(
            children: [
              InfoRow('Paid', cents(booking.paidCents)),
              InfoRow('Days until check-in', '${booking.daysUntil(now)}'),
              InfoRow('Not refunded', cents(booking.paidCents - refund)),
              const Divider(height: 20),
              InfoRow('You get back', cents(refund), strong: true),
            ],
          ),
        ),
        const SizedBox(height: Gap.lg),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: context.colors.error,
            foregroundColor: context.colors.onError,
          ),
          onPressed: () => _cancel(context, refund),
          child: const Text('Cancel booking'),
        ),
        TextButton(
          onPressed: () => context.pop<void>(),
          child: const Text('Keep it'),
        ),
      ],
    );
  }
}

/// One review per completed stay.
class ReviewSheet extends StatefulWidget {
  const ReviewSheet({super.key, required this.booking});

  final Booking booking;

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();
  int _stars = 5;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<CollectionCubit<SiteReview>>().add(
      SiteReview(
        id: newId(),
        siteId: widget.booking.siteId,
        author: context.read<AccountCubit>().state.user?.name ?? 'Camper',
        stars: _stars,
        text: _text.text.trim(),
        date: DateTime.now(),
        bookingId: widget.booking.id,
      ),
    );
    context
      ..pop<void>()
      ..toast('Thanks, your review is live');
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Text(
          'How was ${widget.booking.siteName}?',
          style: context.text.titleLarge,
        ),
        Center(
          child: RatingStars(
            _stars.toDouble(),
            size: 42,
            onChanged: (v) => setState(() => _stars = v),
          ),
        ),
        TextFormField(
          controller: _text,
          maxLines: 3,
          maxLength: 300,
          textCapitalization: TextCapitalization.sentences,
          validator: (v) =>
              (v ?? '').trim().length < 10 ? 'Write a few more words' : null,
          decoration: const InputDecoration(
            hintText: 'The plot, the noise, the showers',
          ),
        ),
        FilledButton(onPressed: _save, child: const Text('Post review')),
      ],
    ),
  );
}

/// Review prompt after a stay, or the review once written.
class ReviewAction extends StatelessWidget {
  const ReviewAction({super.key, required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final mine = context
        .watch<CollectionCubit<SiteReview>>()
        .items
        .where((r) => r.bookingId == booking.id)
        .firstOrNull;
    if (mine == null) {
      return FilledButton(
        onPressed: () =>
            context.sheet<void>((_) => ReviewSheet(booking: booking)),
        child: const Text('Review this stay'),
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text('Your review', style: context.text.titleSmall),
          RatingStars(mine.stars.toDouble(), size: 20),
          Text(mine.text),
        ],
      ),
    );
  }
}
