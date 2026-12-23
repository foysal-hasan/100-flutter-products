import 'package:threadly/core/core.dart';

import '../../domain/note.dart';
import '../cubits/notes_cubit.dart';
import '../cubits/reading_cubit.dart';
import '../widgets/lookups.dart';

/// Words that keep a note out of feeds and activity.
class MutedWordsPage extends StatefulWidget {
  const MutedWordsPage({super.key});

  @override
  State<MutedWordsPage> createState() => _MutedWordsPageState();
}

class _MutedWordsPageState extends State<MutedWordsPage> {
  final _word = TextEditingController();

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  void _add() {
    if (_word.text.trim().isEmpty) return;
    if (!context.read<ReadingCubit>().addMutedWord(_word.text)) {
      context.toast('Already muted');
    }
    _word.clear();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ReadingCubit>();
    final words = cubit.state.mutedWords;
    final rules = context.watchRules();
    final List<Note> notes = context.watch<NotesCubit>().items;
    final hidden = notes.where(rules.hasMutedWord).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Muted words')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _word,
            maxLength: 40,
            onSubmitted: (_) => _add(),
            decoration: InputDecoration(
              hintText: 'Word, phrase or #tag',
              counterText: '',
              suffixIcon: IconButton(
                tooltip: 'Mute word',
                onPressed: _add,
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Whole words only, in feeds and activity. Search still finds '
            'them. ${hidden == 1 ? '1 note is' : '$hidden notes are'} hidden '
            'right now.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (words.isEmpty)
            const EmptyState(
              icon: Icons.volume_up_outlined,
              title: 'No muted words',
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final word in words)
                  InputChip(
                    label: Text(word),
                    deleteButtonTooltipMessage: 'Unmute $word',
                    onDeleted: () => cubit.removeMutedWord(word),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
