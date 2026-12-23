import 'package:fastwindow/core/core.dart';

import '../../domain/challenge.dart';
import '../../domain/fast.dart';
import '../../domain/intake.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/challenges_page.dart';
import '../pages/note_sheet.dart';
import 'card_title.dart';
import 'fast_context.dart';
import 'layout.dart';

/// Today's water with one-tap amounts.
class WaterCard extends StatelessWidget {
  const WaterCard({super.key, this.day});

  /// Shown day; today when null.
  final DateTime? day;

  static const _amounts = [150, 250, 500];

  Future<void> _add(BuildContext context, int ml) async {
    final now = DateTime.now();
    final on = day ?? now;
    final drink = Drink(
      id: newId(),
      at: DateTime(on.year, on.month, on.day, now.hour, now.minute),
      ml: ml,
    );
    final cubit = context.read<CollectionCubit<Drink>>();
    final label = context.read<PrefsCubit>().state.waterUnit.format(ml);
    context.toastWithUndo('$label added', () => cubit.remove(drink.id));
    await cubit.add(drink);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final total = waterOn(day ?? DateTime.now(), context.drinks);
    final share = prefs.waterGoal == 0 ? 0.0 : total / prefs.waterGoal;
    return AppCard(
      child: Column(
        children: [
          CardTitle(
            icon: Icons.water_drop_rounded,
            color: waterColor,
            title: prefs.waterUnit.format(total),
            subtitle: total >= prefs.waterGoal
                ? 'Your goal is reached'
                : 'of ${prefs.waterUnit.format(prefs.waterGoal)}',
            trailing: Text(
              Fmt.percent(share.clamp(0.0, 9.99)),
              style: context.text.titleMedium?.copyWith(color: waterColor),
            ),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: share.clamp(0.0, 1.0),
            minHeight: 10,
            color: waterColor,
            backgroundColor: waterColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              for (final ml in _amounts)
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: EdgeInsets.zero,
                      foregroundColor: waterColor,
                    ),
                    onPressed: () => _add(context, ml),
                    child: FittedBox(
                      child: Text('+${prefs.waterUnit.format(ml)}'),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Latest remark of the running fast and a button for another.
class FastNotesCard extends StatelessWidget {
  const FastNotesCard({super.key, required this.fast});

  final Fast fast;

  @override
  Widget build(BuildContext context) {
    final notes = context.fastNotes.where((n) => n.fastId == fast.id).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    final latest = notes.firstOrNull;
    void add() => context.sheet<void>((_) => NoteSheet(fast: fast));
    return AppCard(
      onTap: add,
      child: CardTitle(
        icon: latest == null
            ? Icons.edit_note_rounded
            : feelingIcon(latest.feeling),
        color: latest == null
            ? context.colors.tertiary
            : feelingColor(latest.feeling),
        title: latest == null
            ? 'How is it going?'
            : latest.text.isEmpty
            ? 'Feeling ${latest.feeling.label.toLowerCase()}'
            : latest.text,
        subtitle: latest == null
            ? 'Leave a note for later'
            : 'At ${formatHours(latest.at.difference(fast.start))}, ${notes.length} ${notes.length == 1 ? 'note' : 'notes'}',
        trailing: IconButton.filledTonal(
          tooltip: 'Add note',
          onPressed: add,
          icon: const Icon(Icons.add_rounded),
        ),
      ),
    );
  }
}

/// The running challenge that ends first.
class ChallengePreview extends StatelessWidget {
  const ChallengePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final running =
        context.challenges
            .where(
              (c) =>
                  challengeStatus(c, context.hitsOf(c).length, now) ==
                  ChallengeStatus.running,
            )
            .toList()
          ..sort((a, b) => a.to.compareTo(b.to));
    final challenge = running.firstOrNull;
    if (challenge == null) {
      return InfoRow(
        leading: const TintedIcon(Icons.flag_outlined),
        title: 'Set yourself a challenge',
        subtitle: 'Small targets with an end date',
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.push<void>(const ChallengesPage()),
      );
    }
    final hits = context.hitsOf(challenge).length;
    return AppCard(
      onTap: () => context.push<void>(const ChallengesPage()),
      child: Column(
        children: [
          CardTitle(
            icon: Icons.flag_rounded,
            title: challenge.title,
            subtitle: '${challenge.daysLeft(now)} days left',
            trailing: Text(
              '$hits/${challenge.target}',
              style: context.text.titleMedium,
            ),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: hits / challenge.target,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
    );
  }
}
