import 'package:hirely/core/core.dart';

import '../../domain/company.dart';
import '../widgets/form_fields.dart';

/// Writes or edits the user's review of a company.
class ReviewFormPage extends StatefulWidget {
  const ReviewFormPage({super.key, required this.company, this.review});

  final Company company;
  final Review? review;

  @override
  State<ReviewFormPage> createState() => _ReviewFormPageState();
}

class _ReviewFormPageState extends State<ReviewFormPage> {
  final _form = GlobalKey<FormState>();
  late final _role = TextEditingController(text: widget.review?.role);
  late final _pros = TextEditingController(text: widget.review?.pros);
  late final _cons = TextEditingController(text: widget.review?.cons);
  late var _rating = widget.review?.rating ?? 0;

  @override
  void dispose() {
    _role.dispose();
    _pros.dispose();
    _cons.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Review>>();
    final review = Review(
      id: widget.review?.id ?? newId(),
      companyId: widget.company.id,
      role: _role.text.trim(),
      rating: _rating,
      pros: _pros.text.trim(),
      cons: _cons.text.trim(),
      at: DateTime.now(),
      isMine: true,
    );
    widget.review == null ? cubit.add(review) : cubit.update(review);
    context
      ..pop<void>()
      ..toast('Thank you. Your review is anonymous.');
  }

  void _delete() {
    final review = widget.review!;
    final cubit = context.read<CollectionCubit<Review>>()..remove(review.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Review deleted'),
        persist: false,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => cubit.add(review),
        ),
      ),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: 'Review ${widget.company.name}',
    formKey: _form,
    submitLabel: 'Publish review',
    onSubmit: _rating == 0 ? null : _save,
    actions: [
      if (widget.review != null)
        IconButton(
          tooltip: 'Delete review',
          onPressed: _delete,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
    ],
    children: [
      Center(
        child: RatingStars(
          _rating.toDouble(),
          size: 44,
          onChanged: (r) => setState(() => _rating = r),
        ),
      ),
      TextFormField(
        controller: _role,
        decoration: const InputDecoration(labelText: 'Your role there'),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _pros,
        minLines: 3,
        maxLines: 6,
        decoration: const InputDecoration(labelText: 'What is good?'),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _cons,
        minLines: 3,
        maxLines: 6,
        decoration: const InputDecoration(labelText: 'What could be better?'),
        validator: Validators.required,
      ),
    ],
  );
}
