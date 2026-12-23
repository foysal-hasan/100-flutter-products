import 'package:clinicly/core/core.dart';

import '../../domain/appointment.dart';
import '../../domain/doctor.dart';

/// Writes or edits the review of one visit.
class ReviewSheet extends StatefulWidget {
  const ReviewSheet({super.key, required this.visit, this.existing});

  final Appointment visit;
  final Review? existing;

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  late final _text = TextEditingController(text: widget.existing?.text);
  late int _rating = widget.existing?.rating ?? 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = context.read<AccountCubit>().state.user?.name ?? 'Patient';
    final parts = name.split(' ');
    final review = Review(
      id: widget.existing?.id ?? newId(),
      doctorId: widget.visit.doctorId,
      author: parts.length > 1 ? '${parts.first} ${parts.last[0]}.' : name,
      rating: _rating,
      text: _text.text.trim(),
      at: DateTime.now(),
      appointmentId: widget.visit.id,
    );
    final cubit = context.read<CollectionCubit<Review>>();
    context.pop<void>();
    await (widget.existing == null ? cubit.add(review) : cubit.update(review));
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text('How was your visit?', style: context.text.headlineSmall),
      const SizedBox(height: 18),
      RatingStars(
        _rating.toDouble(),
        size: 48,
        onChanged: (n) => setState(() => _rating = n),
      ),
      const SizedBox(height: 18),
      TextField(
        controller: _text,
        minLines: 3,
        maxLines: 6,
        maxLength: 400,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'What should other patients know?',
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'Shown with your first name and initial. Leave out medical details.',
        textAlign: TextAlign.center,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 16),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
        onPressed: _rating == 0 ? null : _save,
        child: Text(_rating == 0 ? 'Choose a rating' : 'Publish review'),
      ),
    ],
  );
}
