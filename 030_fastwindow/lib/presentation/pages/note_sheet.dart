import 'package:fastwindow/core/core.dart';

import '../../domain/fast.dart';
import '../widgets/fast_context.dart';

/// Records how the running fast feels right now.
class NoteSheet extends StatefulWidget {
  const NoteSheet({super.key, required this.fast});

  final Fast fast;

  @override
  State<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<NoteSheet> {
  final _text = TextEditingController();
  Feeling? _feeling;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save(Feeling feeling) {
    context.read<CollectionCubit<FastNote>>().add(
      FastNote(
        id: newId(),
        fastId: widget.fast.id,
        at: DateTime.now(),
        feeling: feeling,
        text: _text.text.trim(),
      ),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final feeling = _feeling;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('How does it feel?', style: context.text.headlineSmall),
        Text(
          '${formatHours(widget.fast.elapsed(DateTime.now()))} into the fast',
        ),
        const SizedBox(height: 18),
        FeelingPicker(
          selected: feeling,
          onSelected: (f) => setState(() => _feeling = f),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _text,
          minLines: 2,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Hunger, energy, what helps',
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: feeling == null ? null : () => _save(feeling),
          child: Text(feeling == null ? 'Choose a face' : 'Save note'),
        ),
      ],
    );
  }
}
