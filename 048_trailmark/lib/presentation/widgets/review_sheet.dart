import 'package:trailmark/core/core.dart';

import '../../domain/community.dart';

class ReviewSheet extends StatefulWidget {
  const ReviewSheet({super.key, required this.trailId});

  final String trailId;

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
    context.read<CollectionCubit<Review>>().add(
      Review(
        id: newId(),
        trailId: widget.trailId,
        author: context.read<AccountCubit>().state.user?.name ?? 'Hiker',
        stars: _stars,
        text: _text.text.trim(),
        date: DateTime.now(),
        mine: true,
      ),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Text('Your review', style: context.text.titleLarge),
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
          decoration: const InputDecoration(
            hintText: 'Views, terrain, tips for others',
          ),
          validator: (v) =>
              (v ?? '').trim().length < 5 ? 'Write a few words' : null,
        ),
        FilledButton(onPressed: _save, child: const Text('Post review')),
      ],
    ),
  );
}
