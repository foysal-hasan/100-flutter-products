import 'package:amora/core/core.dart';

import '../../domain/compatibility.dart';
import '../../domain/profile.dart';
import '../cubits/people_cubit.dart';
import '../safety/report_page.dart';
import '../safety/safety_cubit.dart';
import '../widgets/like_flow.dart';
import '../widgets/lookups.dart';
import '../widgets/portrait_view.dart';
import '../widgets/score_badge.dart';
import '../widgets/swipe_card.dart';
import 'quiz_page.dart';

/// Full profile of [id], or a [preview] of the user's own.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required String this.id}) : preview = null;

  const ProfilePage.preview(Profile this.preview, {super.key}) : id = null;

  final String? id;
  final Profile? preview;

  @override
  Widget build(BuildContext context) {
    final person =
        preview ?? context.select((PeopleCubit c) => c.byId(id ?? ''));
    if (person == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'This profile is no longer available',
        ),
      );
    }
    final isPreview = preview != null;
    final blocked = context.watch<SafetyCubit>().isBlocked(person.id);
    final isOpen = !isPreview && !blocked && person.decision == Decision.none;

    return Scaffold(
      appBar: AppBar(
        title: Text(isPreview ? 'How others see you' : person.firstName),
        actions: [if (!isPreview) _Menu(person), const SizedBox(width: 8)],
      ),
      bottomNavigationBar: isOpen
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          context.read<PeopleCubit>().pass(person.id);
                          context.pop();
                        },
                        child: const Text('Pass'),
                      ),
                    ),
                    Expanded(
                      child: FilledButton(
                        onPressed: () =>
                            likePerson(context, person, closesPage: true),
                        child: const Text('Like'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          _Photo(person, shot: 0),
          const SizedBox(height: 18),
          NameLine(person, style: context.text.headlineMedium),
          const SizedBox(height: 2),
          Text(
            [
              if (person.job.isNotEmpty) person.job,
              if (person.home.isNotEmpty) person.home,
              if (!isPreview) context.distanceOf(person),
            ].join('  ·  '),
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          _Fact(Icons.favorite_outline_rounded, person.intention.label),
          _Fact(Icons.person_outline_rounded, person.gender.label),
          if (person.likedYouNote.isNotEmpty && !person.isMatch) ...[
            const SizedBox(height: 10),
            _TheirNote(person),
          ],
          if (!isPreview) ...[
            const SizedBox(height: 14),
            ReasonsCard(
              match: compatibility(context.watchMe(), person),
              onTakeQuiz: () => context.push<void>(const QuizPage()),
            ),
          ],
          for (final (i, prompt) in person.prompts.indexed) ...[
            const SizedBox(height: 14),
            _PromptCard(
              prompt: prompt,
              onLike: isOpen
                  ? () => likeWithNote(context, person, prompt)
                  : null,
            ),
            if (i < 2) ...[
              const SizedBox(height: 14),
              _Photo(person, shot: i + 1),
            ],
          ],
          if (person.interests.isNotEmpty) ...[
            const SectionHeader('Into'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final interest in person.interests)
                  Chip(label: Text(interest)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo(this.person, {required this.shot});

  final Profile person;
  final int shot;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(30),
    child: AspectRatio(
      aspectRatio: shot == 0 ? 0.95 : 1.15,
      child: PortraitView(
        person.portrait,
        shot: shot,
        label: 'Portrait of ${person.firstName}',
      ),
    ),
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      spacing: 10,
      children: [
        Icon(icon, size: 20, color: context.colors.primary),
        Expanded(child: Text(text, style: context.text.bodyLarge)),
      ],
    ),
  );
}

class _TheirNote extends StatelessWidget {
  const _TheirNote(this.person);

  final Profile person;

  @override
  Widget build(BuildContext context) => AppCard(
    color: context.colors.primary.withValues(alpha: 0.09),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          person.likedYourPrompt == null
              ? '${person.firstName} likes you'
              : '${person.firstName} about "${person.likedYourPrompt}"',
          style: context.text.labelLarge?.copyWith(
            color: context.colors.primary,
          ),
        ),
        Text(person.likedYouNote, style: context.text.titleMedium),
      ],
    ),
  );
}

class _PromptCard extends StatelessWidget {
  const _PromptCard({required this.prompt, required this.onLike});

  final PromptAnswer prompt;
  final VoidCallback? onLike;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(20, 20, 14, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          prompt.question,
          style: context.text.labelLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Text(prompt.text, style: context.text.headlineSmall),
        SizedBox(height: onLike == null ? 8 : 0),
        if (onLike != null)
          Align(
            alignment: Alignment.centerRight,
            child: IconButton.filledTonal(
              tooltip: 'Like this answer',
              onPressed: onLike,
              icon: Icon(Icons.favorite_rounded, color: context.colors.primary),
            ),
          ),
      ],
    ),
  );
}

class _Menu extends StatelessWidget {
  const _Menu(this.person);

  final Profile person;

  @override
  Widget build(BuildContext context) => PopupMenuButton<VoidCallback>(
    tooltip: 'Safety options',
    onSelected: (run) => run(),
    itemBuilder: (_) => [
      if (person.isMatch)
        PopupMenuItem(
          value: () => unmatchPerson(context, person),
          child: const Text('Unmatch'),
        ),
      PopupMenuItem(
        value: () => context.push<void>(
          ReportPage(
            targetId: person.id,
            targetName: person.firstName,
            blockId: person.id,
            blockName: person.firstName,
          ),
        ),
        child: const Text('Report'),
      ),
      PopupMenuItem(
        value: () async {
          final navigator = Navigator.of(context);
          if (await blockPerson(context, person)) navigator.pop();
        },
        child: const Text('Block'),
      ),
    ],
    icon: const Icon(Icons.more_horiz_rounded),
  );
}
