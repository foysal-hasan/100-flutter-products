import 'package:solemate/core/core.dart';

import '../../domain/review.dart';
import '../../domain/shoe_size.dart';
import '../../domain/sneaker.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/product_thumb.dart';

/// Creates a review, or edits [existing].
class ReviewFormPage extends StatefulWidget {
  const ReviewFormPage({
    super.key,
    required this.shoeId,
    required this.size,
    this.existing,
  });

  final String shoeId;

  /// The EU size the shopper owns.
  final int size;
  final Review? existing;

  @override
  State<ReviewFormPage> createState() => _ReviewFormPageState();
}

class _ReviewFormPageState extends State<ReviewFormPage> {
  final _form = GlobalKey<FormState>();
  late final _body = TextEditingController(text: widget.existing?.body);
  late int _rating = widget.existing?.rating ?? 0;
  late ShoeFit _fit = widget.existing?.fit ?? ShoeFit.trueToSize;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _rating == 0) return;
    final user = context.read<AccountCubit>().state.user;
    if (user == null) return;
    final review = Review(
      id: widget.existing?.id ?? newId(),
      sneakerId: widget.shoeId,
      authorId: user.id,
      author: user.name,
      rating: _rating,
      body: _body.text.trim(),
      fit: _fit,
      size: widget.size,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );
    final reviews = context.read<CollectionCubit<Review>>();
    final isSaved = widget.existing == null
        ? await reviews.add(review)
        : await reviews.update(review);
    if (!mounted || !isSaved) return;
    context
      ..pop<void>()
      ..toast(widget.existing == null ? 'Review published' : 'Review updated');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.existing == null ? 'Write a review' : 'Edit review'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            spacing: Gap.md,
            children: [
              ProductThumb(productId: widget.shoeId),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context
                              .read<CollectionCubit<Sneaker>>()
                              .byId(widget.shoeId)
                              ?.name ??
                          '',
                      style: context.text.titleMedium,
                    ),
                    Text(
                      'You own ${context.sizes.format(widget.size)}',
                      style: context.text.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SectionHeader('Your rating'),
          RatingStars(
            _rating.toDouble(),
            size: 42,
            onChanged: (rating) => setState(() => _rating = rating),
          ),
          const SectionHeader('How do they fit?'),
          ChoiceChips<ShoeFit>(
            values: ShoeFit.values,
            selected: _fit,
            labelOf: (fit) => fit.label,
            onSelected: (fit) => setState(() => _fit = fit),
          ),
          const SectionHeader('In your words'),
          TextFormField(
            controller: _body,
            minLines: 4,
            maxLines: 8,
            maxLength: 400,
            textCapitalization: TextCapitalization.sentences,
            validator: (value) => (value ?? '').trim().length < Review.minLength
                ? 'Write at least ${Review.minLength} characters'
                : null,
            decoration: const InputDecoration(
              hintText: 'Comfort, grip, how they held up',
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: FilledButton(
        onPressed: _rating == 0 ? null : _save,
        child: Text(
          _rating == 0
              ? 'Tap a star to rate'
              : widget.existing == null
              ? 'Publish review'
              : 'Save changes',
        ),
      ),
    ),
  );
}
