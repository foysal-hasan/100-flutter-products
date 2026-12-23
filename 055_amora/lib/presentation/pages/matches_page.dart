import 'package:amora/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/profile.dart';
import '../safety/safety_cubit.dart';
import '../widgets/people_view.dart';
import '../widgets/portrait_view.dart';
import 'chat_page.dart';

/// Matches without a word yet, then conversations.
class MatchesPage extends StatefulWidget {
  const MatchesPage({super.key});

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage> {
  final _query = TextEditingController();
  bool _onlyMyTurn = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final safety = context.watch<SafetyCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Matches')),
      body: PeopleView(
        builder: (context, all) {
          final matches = matchesOf(all, isBlocked: safety.isBlocked);
          if (matches.isEmpty) {
            return EmptyState(
              icon: Icons.forum_outlined,
              title: 'No matches yet',
              message: 'When a like goes both ways, you can talk here.',
              actionLabel: 'Discover people',
              onAction: () => AppShell.goTo(context, 0),
            );
          }
          final fresh = matches.where((p) => p.messages.isEmpty).toList();
          final q = _query.text.trim().toLowerCase();
          final talks = matches
              .where((p) => p.messages.isNotEmpty)
              .where((p) => !_onlyMyTurn || p.isYourTurn)
              .where(
                (p) =>
                    p.name.toLowerCase().contains(q) ||
                    p.messages.any((m) => m.text.toLowerCase().contains(q)),
              )
              .toList();
          return ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              if (fresh.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: SectionHeader(
                    'Say hello',
                    padding: EdgeInsets.only(top: 4, bottom: 10),
                  ),
                ),
                SizedBox(
                  height: 176,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [for (final p in fresh) _FreshMatch(p)],
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: SearchField(
                        controller: _query,
                        hint: 'Names and messages',
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    FilterChip(
                      label: const Text('Your turn'),
                      labelStyle: TextStyle(
                        color: _onlyMyTurn
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                      selected: _onlyMyTurn,
                      onSelected: (on) => setState(() => _onlyMyTurn = on),
                    ),
                  ],
                ),
              ),
              if (talks.isEmpty)
                EmptyState(
                  icon: Icons.search_off_rounded,
                  title: _onlyMyTurn && q.isEmpty
                      ? 'You answered everyone'
                      : 'No chat found',
                  actionLabel: 'Show all chats',
                  onAction: () => setState(() {
                    _query.clear();
                    _onlyMyTurn = false;
                  }),
                ),
              for (final person in talks) _TalkTile(person),
            ],
          );
        },
      ),
    );
  }
}

class _FreshMatch extends StatelessWidget {
  const _FreshMatch(this.person);

  final Profile person;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 12),
    child: Semantics(
      button: true,
      child: GestureDetector(
        onTap: () => context.push<void>(ChatPage(id: person.id)),
        child: SizedBox(
          width: 118,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: PortraitView(
                    person.portrait,
                    label: 'Portrait of ${person.firstName}',
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${person.firstName}, ${person.age}',
                style: context.text.titleSmall,
              ),
              Text(
                'Matched ${Fmt.ago(person.matchedAt!)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _TalkTile extends StatelessWidget {
  const _TalkTile(this.person);

  final Profile person;

  @override
  Widget build(BuildContext context) {
    final last = person.messages.last;
    final hasNews = person.unread > 0;
    return InkWell(
      onTap: () => context.push<void>(ChatPage(id: person.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            PortraitAvatar(person.portrait, size: 62),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          person.firstName,
                          style: context.text.titleMedium,
                        ),
                      ),
                      if (context.watch<SafetyCubit>().isMuted(person.id))
                        const Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: Icon(
                            Icons.notifications_off_outlined,
                            semanticLabel: 'Muted',
                            size: 16,
                          ),
                        ),
                      Text(
                        Fmt.ago(last.at),
                        style: context.text.labelSmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${last.isMine ? 'You: ' : ''}'
                          '${last.dateId == null ? '' : 'Date idea: '}'
                          '${last.text}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyMedium?.copyWith(
                            fontWeight: hasNews ? FontWeight.w600 : null,
                            color: hasNews
                                ? null
                                : context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (person.isYourTurn)
                        const Padding(
                          padding: EdgeInsets.only(left: 10),
                          child: Pill('Your turn'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
