import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/follow.dart';
import '../../domain/reporter.dart';
import '../reader_context.dart';
import '../widgets/follow_button.dart';
import 'reporter_page.dart';

/// Manages followed sections, topics and reporters, and muted topics.
class FollowingPage extends StatefulWidget {
  const FollowingPage({super.key});

  @override
  State<FollowingPage> createState() => _FollowingPageState();
}

class _FollowingPageState extends State<FollowingPage> {
  String _query = '';

  bool _shows(String label) =>
      label.toLowerCase().contains(_query.trim().toLowerCase());

  @override
  Widget build(BuildContext context) {
    final interests = context.interests;
    final topics = {
      for (final a in context.all<Article>()) ...a.topics,
    }.toList()..sort();
    final sections = NewsCategory.values.where((c) => _shows(c.label));
    final shownTopics = topics.where(_shows);
    final reporters = context.all<Reporter>().where(
      (r) => _shows(r.name) || _shows(r.role),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Your interests')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          SearchField(
            hint: 'Find a topic or reporter',
            onChanged: (q) => setState(() => _query = q),
          ),
          if (sections.isEmpty && shownTopics.isEmpty && reporters.isEmpty)
            const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Nothing by that name',
              message: 'Try a section, a topic or a reporter.',
            ),
          if (sections.isNotEmpty) ...[
            const SectionHeader('Sections'),
            _ToggleWrap(
              kind: FollowKind.section,
              labels: {for (final c in sections) c.name: c.label},
            ),
          ],
          if (shownTopics.isNotEmpty) ...[
            const SectionHeader('Topics'),
            _ToggleWrap(
              kind: FollowKind.topic,
              labels: {for (final t in shownTopics) t: t},
            ),
          ],
          if (reporters.isNotEmpty) ...[
            const SectionHeader('Reporters'),
            for (final r in reporters)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Avatar(r.name),
                title: Text(r.name),
                subtitle: Text(r.role),
                trailing: FollowButton(
                  kind: FollowKind.reporter,
                  topic: r.name,
                ),
                onTap: () => context.push<void>(ReporterPage(name: r.name)),
              ),
          ],
          if (_query.trim().isEmpty) ...[
            const SectionHeader('Muted topics'),
            if (interests.of(FollowKind.muted).isEmpty)
              const Text('Mute a topic from its page to hide it everywhere.')
            else
              Wrap(
                spacing: Gap.sm,
                runSpacing: Gap.sm,
                children: [
                  for (final topic in interests.of(FollowKind.muted))
                    InputChip(
                      label: Text(topic),
                      deleteButtonTooltipMessage: 'Unmute',
                      onDeleted: () =>
                          context.toggleFollow(FollowKind.muted, topic),
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}

class _ToggleWrap extends StatelessWidget {
  const _ToggleWrap({required this.kind, required this.labels});

  final FollowKind kind;

  /// Follow key to visible label.
  final Map<String, String> labels;

  @override
  Widget build(BuildContext context) {
    final interests = context.interests;
    return Wrap(
      spacing: Gap.sm,
      runSpacing: Gap.sm,
      children: [
        for (final MapEntry(:key, value: label) in labels.entries)
          FilterChip(
            avatar: Icon(
              interests.follows(kind, key)
                  ? Icons.check_rounded
                  : Icons.add_rounded,
              size: 18,
              color: interests.follows(kind, key)
                  ? context.colors.onPrimary
                  : null,
            ),
            label: Text(
              label,
              style: TextStyle(
                color: interests.follows(kind, key)
                    ? context.colors.onPrimary
                    : context.colors.onSurface,
              ),
            ),
            selected: interests.follows(kind, key),
            onSelected: (_) => context.toggleFollow(kind, key),
          ),
      ],
    );
  }
}
