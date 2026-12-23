import 'package:threadly/core/core.dart';

import '../cubits/notes_cubit.dart';

/// Every wording of an edited note, newest first.
class NoteHistoryPage extends StatelessWidget {
  const NoteHistoryPage({super.key, required this.noteId});

  final String noteId;

  @override
  Widget build(BuildContext context) {
    final note = context.select((NotesCubit c) => c.byId(noteId));
    final versions = [
      if (note != null) ('Current', note.body),
      if (note != null)
        for (final r in note.revisions.reversed)
          (Fmt.pattern('HH:mm, d MMM', r.at), r.body),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Edit history')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: versions.length,
        separatorBuilder: (_, _) => const Divider(height: 32),
        itemBuilder: (context, i) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(
              versions[i].$1,
              style: context.text.labelLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            Text(versions[i].$2, style: context.text.bodyLarge),
          ],
        ),
      ),
    );
  }
}
