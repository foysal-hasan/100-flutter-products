import 'package:amora/core/core.dart';

import '../../domain/profile.dart';
import '../cubits/people_cubit.dart';
import '../pages/match_page.dart';

/// Sends a like, and celebrates when it makes a match. With [closesPage] the
/// current page makes way for what comes next.
void likePerson(
  BuildContext context,
  Profile profile, {
  String note = '',
  bool closesPage = false,
}) {
  final navigator = Navigator.of(context);
  switch (context.read<PeopleCubit>().like(profile.id, note: note)) {
    case LikeResult.outOfLikes:
      context.toast('No likes left today. New ones arrive at midnight.');
    case LikeResult.sent:
      context.toast('${profile.firstName} will see your like');
      if (closesPage) navigator.pop();
    case LikeResult.matched:
      final route = MaterialPageRoute<void>(
        builder: (_) => MatchPage(id: profile.id),
      );
      closesPage ? navigator.pushReplacement(route) : navigator.push(route);
  }
}

/// Lets the user add a note about one answer before liking from a profile.
Future<void> likeWithNote(
  BuildContext context,
  Profile profile,
  PromptAnswer prompt,
) async {
  final note = await context.sheet<String>((_) => _NoteSheet(profile, prompt));
  if (note == null || !context.mounted) return;
  likePerson(context, profile, note: note, closesPage: true);
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet(this.profile, this.prompt);

  final Profile profile;
  final PromptAnswer prompt;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppCard(
        color: context.colors.primary.withValues(alpha: 0.08),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              widget.prompt.question,
              style: context.text.labelLarge?.copyWith(
                color: context.colors.primary,
              ),
            ),
            Text(widget.prompt.text, style: context.text.titleMedium),
          ],
        ),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _note,
        autofocus: true,
        minLines: 2,
        maxLines: 4,
        maxLength: 140,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: 'Say something to ${widget.profile.firstName}',
        ),
      ),
      const SizedBox(height: 8),
      FilledButton.icon(
        onPressed: () => context.pop(_note.text),
        icon: const Icon(Icons.favorite_rounded, size: 20),
        label: const Text('Send like'),
      ),
    ],
  );
}
