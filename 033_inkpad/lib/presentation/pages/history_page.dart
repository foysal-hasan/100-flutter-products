import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import '../widgets/markup_view.dart';
import '../widgets/note_actions.dart';

/// Earlier states of a note.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.noteId});

  final String noteId;

  @override
  Widget build(BuildContext context) {
    final note = context.watch<CollectionCubit<Note>>().byId(noteId);
    if (note == null) return const Scaffold();
    final versions = note.versions;
    return Scaffold(
      appBar: AppBar(title: const Text('Version history')),
      body: versions.isEmpty
          ? const EmptyState(
              icon: Icons.history_rounded,
              title: 'No earlier versions',
              message:
                  'Inkpad keeps a version whenever you return to a note and '
                  'change it.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _VersionTile(
                  title: 'Current text',
                  at: note.updatedAt,
                  words: note.words,
                  change: note.words - _words(note, versions.first),
                ),
                for (final (i, version) in versions.indexed)
                  _VersionTile(
                    title: version.title.isEmpty
                        ? 'Untitled note'
                        : version.title,
                    at: version.at,
                    words: _words(note, version),
                    change: i + 1 < versions.length
                        ? _words(note, version) - _words(note, versions[i + 1])
                        : null,
                    onTap: () => context.push<void>(
                      VersionPage(noteId: noteId, version: version),
                    ),
                  ),
              ],
            ),
    );
  }

  static int _words(Note note, NoteVersion version) =>
      note.copyWith(body: version.body).words;
}

class _VersionTile extends StatelessWidget {
  const _VersionTile({
    required this.title,
    required this.at,
    required this.words,
    required this.change,
    this.onTap,
  });

  final String title;
  final DateTime at;
  final int words;

  /// Words added or removed since the version before.
  final int? change;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.sm),
    child: AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            onTap == null
                ? Icons.radio_button_checked_rounded
                : Icons.history_rounded,
            color: context.colors.primary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  '${Fmt.pattern('d MMM, HH:mm', at)}  ·  $words words',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (change != null && change != 0)
            Pill(
              '${change! > 0 ? '+' : ''}$change',
              color: change! > 0
                  ? const Color(0xFF16A34A)
                  : context.colors.error,
            ),
          if (onTap != null) const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}

class VersionPage extends StatelessWidget {
  const VersionPage({super.key, required this.noteId, required this.version});

  final String noteId;
  final NoteVersion version;

  void _restore(BuildContext context, Note note) {
    final cubit = context.read<CollectionCubit<Note>>()
      ..update(note.restored(version, DateTime.now()));
    context
      ..undoToast('Version restored', () => cubit.update(note))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final note = context.watch<CollectionCubit<Note>>().byId(noteId);
    if (note == null) return const Scaffold();
    return Scaffold(
      appBar: AppBar(title: Text(Fmt.pattern('d MMM y, HH:mm', version.at))),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(Gap.lg),
        child: FilledButton.icon(
          onPressed: () => _restore(context, note),
          icon: const Icon(Icons.restore_rounded),
          label: const Text('Restore this version'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(version.title, style: context.text.headlineSmall),
          const SizedBox(height: Gap.md),
          MarkupView(version.body),
        ],
      ),
    );
  }
}
