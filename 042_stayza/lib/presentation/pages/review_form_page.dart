import 'package:stayza/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/listing.dart';
import '../../domain/review.dart';
import '../stay_context.dart';
import '../widgets/listing_card.dart';

class ReviewFormPage extends StatefulWidget {
  const ReviewFormPage({
    super.key,
    required this.booking,
    required this.listing,
    this.review,
  });

  final Booking booking;
  final Listing listing;
  final Review? review;

  @override
  State<ReviewFormPage> createState() => _ReviewFormPageState();
}

class _ReviewFormPageState extends State<ReviewFormPage> {
  static const _minLength = 20;
  static const _words = ['', 'Poor', 'Not great', 'Okay', 'Good', 'Wonderful'];

  late final _text = TextEditingController(text: widget.review?.text);
  late int _rating = widget.review?.rating ?? 0;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final cubit = context.read<ReviewCubit>();
    final review = Review(
      id: widget.review?.id ?? newId(),
      listingId: widget.listing.id,
      author: context.read<AccountCubit>().state.user?.name ?? 'Guest',
      rating: _rating,
      text: _text.text.trim(),
      date: DateTime.now(),
      bookingId: widget.booking.id,
      reply: widget.review?.reply ?? '',
    );
    final saved = widget.review == null
        ? await cubit.add(review)
        : await cubit.update(review);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!saved) return;
    context
      ..toast('Thank you. Your review is live.')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final missing = _minLength - _text.text.trim().length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.review == null ? 'Write a review' : 'Edit review'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          ListingRow(widget.listing),
          const SizedBox(height: 28),
          Text(
            'How was ${widget.listing.city}?',
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 12),
          Center(
            child: RatingStars(
              _rating.toDouble(),
              size: 48,
              onChanged: (v) => setState(() => _rating = v),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _rating == 0 ? 'Tap a star' : _words[_rating],
            textAlign: TextAlign.center,
            style: context.text.titleSmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            key: const ValueKey('reviewText'),
            controller: _text,
            minLines: 5,
            maxLines: 10,
            maxLength: 600,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'What should the next guest know?',
              helperText: missing > 0 ? '$missing more characters' : 'Ready',
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _rating > 0 && missing <= 0 && !_busy ? _save : null,
            child: const Text('Publish review'),
          ),
        ],
      ),
    );
  }
}
