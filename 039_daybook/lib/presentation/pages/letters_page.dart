import 'package:daybook/core/core.dart';

import '../../domain/letter.dart';
import '../diary_context.dart';
import 'letter_form_page.dart';
import 'letter_page.dart';

/// Letters to the future self: ready to open, sealed and read.
class LettersPage extends StatelessWidget {
  const LettersPage({super.key});

  void _open(BuildContext context, Letter letter) {
    final now = DateTime.now();
    if (!letter.canOpen(now)) {
      context.toast(
        'Sealed for ${countLabel(letter.daysLeft(now), 'more day', 'more days')}',
      );
      return;
    }
    if (letter.openedAt == null) {
      context.read<CollectionCubit<Letter>>().update(letter.opened(now));
    }
    context.push<void>(LetterPage(letterId: letter.id));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Letters')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'letter',
      onPressed: () => context.push<void>(const LetterFormPage()),
      icon: const Icon(Icons.edit_rounded),
      label: const Text('Write a letter'),
    ),
    body: CollectionView<Letter>(
      empty: const EmptyState(
        icon: Icons.mail_outline_rounded,
        title: 'No letters yet',
        message: 'Write to yourself and choose the day it can be read.',
      ),
      builder: (context, letters) {
        final now = DateTime.now();
        final sorted = [...letters]
          ..sort((a, b) => a.opensOn.compareTo(b.opensOn));
        final groups = [
          ('Ready to open', waitingLetters(sorted, now)),
          ('Sealed', sorted.where((l) => !l.canOpen(now)).toList()),
          ('Read', sorted.where((l) => l.openedAt != null).toList()),
        ];
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
          children: [
            for (final (title, group) in groups)
              if (group.isNotEmpty) ...[
                SectionHeader(
                  title,
                  padding: const EdgeInsets.only(top: 18, bottom: 10),
                ),
                for (final letter in group)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _Envelope(
                      letter: letter,
                      onTap: () => _open(context, letter),
                    ),
                  ),
              ],
          ],
        );
      },
    ),
  );
}

class _Envelope extends StatelessWidget {
  const _Envelope({required this.letter, required this.onTap});

  final Letter letter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final sealed = !letter.canOpen(now);
    final isNew = !sealed && letter.openedAt == null;
    return AppCard(
      onTap: onTap,
      color: isNew ? context.colors.primary.withValues(alpha: 0.12) : null,
      child: Row(
        children: [
          Icon(
            sealed
                ? Icons.lock_clock_outlined
                : isNew
                ? Icons.mark_email_unread_rounded
                : Icons.drafts_outlined,
            size: 30,
            color: context.colors.primary,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  letter.title,
                  style: context.text.titleLarge?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 2),
                Text(
                  sealed
                      ? 'Opens ${Fmt.date(letter.opensOn)}, in '
                            '${countLabel(letter.daysLeft(now), 'day')}'
                      : 'Written ${Fmt.date(letter.writtenAt)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
