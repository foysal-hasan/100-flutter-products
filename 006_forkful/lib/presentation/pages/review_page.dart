import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/food_order.dart';
import '../../domain/review.dart';
import '../widgets/food_art.dart';

/// Writes a review for [order], or edits [existing].
class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key, required this.order, this.existing});

  final FoodOrder order;
  final Review? existing;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  late int _stars = widget.existing?.stars ?? 0;
  late final Set<String> _tags = {...?widget.existing?.tags};
  late final _comment = TextEditingController(text: widget.existing?.comment);

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cubit = context.read<CollectionCubit<Review>>();
    final existing = widget.existing;
    final choices = _stars >= 4 ? Review.praise : Review.complaints;
    final review = Review(
      id: existing?.id ?? newId(),
      restaurantId: widget.order.restaurantId,
      orderId: widget.order.id,
      author: context.read<AccountCubit>().state.user?.name ?? 'You',
      stars: _stars,
      comment: _comment.text.trim(),
      tags: choices.where(_tags.contains).toList(),
      createdAt: Clock.now(),
    );
    context
      ..pop<void>()
      ..toast('Thanks for the review');
    await (existing == null ? cubit.add(review) : cubit.update(review));
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Rate order' : 'Edit review'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          Center(
            child: SizedBox.square(
              dimension: 128,
              child: FoodArt(
                order.items.first.art,
                color: Color(order.color),
                radius: 64,
                scale: 0.74,
              ),
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            'How was ${order.restaurantName}?',
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: Gap.lg),
          Center(
            child: RatingStars(
              _stars.toDouble(),
              size: 46,
              onChanged: (v) => setState(() => _stars = v),
            ),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            const [
              'Tap a star',
              'Bad',
              'Not great',
              'Okay',
              'Good',
              'Excellent',
            ][_stars],
            textAlign: TextAlign.center,
            style: context.text.titleSmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (_stars > 0) ...[
            SectionHeader(_stars >= 4 ? 'What stood out?' : 'What went wrong?'),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final tag
                    in _stars >= 4 ? Review.praise : Review.complaints)
                  FilterChip(
                    label: Text(
                      tag,
                      style: TextStyle(
                        color: _tags.contains(tag)
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                    ),
                    selected: _tags.contains(tag),
                    onSelected: (on) =>
                        setState(() => on ? _tags.add(tag) : _tags.remove(tag)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: Gap.xl),
          TextField(
            controller: _comment,
            minLines: 3,
            maxLines: 6,
            maxLength: 280,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Tell other people about the food',
            ),
          ),
          const SizedBox(height: Gap.md),
          FilledButton(
            onPressed: _stars == 0 ? null : _save,
            child: const Text('Publish review'),
          ),
        ],
      ),
    );
  }
}
