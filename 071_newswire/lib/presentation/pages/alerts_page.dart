import 'package:newswire/core/core.dart';

import '../../domain/alerts.dart';
import '../cubits/preferences_cubit.dart';
import '../reader_context.dart';
import 'article_page.dart';
import 'discussion_page.dart';
import 'keyword_alerts_page.dart';
import 'live_page.dart';

extension AlertStyle on AlertKind {
  IconData get icon => switch (this) {
    AlertKind.breaking => Icons.bolt_rounded,
    AlertKind.reporter => Icons.person_outline_rounded,
    AlertKind.keyword => Icons.tag_rounded,
    AlertKind.live => Icons.sensors_rounded,
    AlertKind.reply => Icons.reply_rounded,
  };
}

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  AlertKind? _kind;

  void _open(NewsAlert alert) {
    if (alert.liveId != null) {
      context.push<void>(LivePage(storyId: alert.liveId!));
    } else if (alert.kind == AlertKind.reply) {
      context.push<void>(DiscussionPage(articleId: alert.articleId!));
    } else {
      context.push<void>(ArticlePage(articleId: alert.articleId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final all = context.alerts;
    final kinds = {for (final a in all) a.kind};
    final shown = all.where((a) => _kind == null || a.kind == _kind).toList();
    final unseen = all.where(prefs.isUnseen).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          IconButton(
            tooltip: 'Mark all as read',
            onPressed: unseen == 0
                ? null
                : context.read<PreferencesCubit>().markAlertsSeen,
            icon: const Icon(Icons.done_all_rounded),
          ),
          IconButton(
            tooltip: 'Keyword alerts',
            onPressed: () => context.push<void>(const KeywordAlertsPage()),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: all.isEmpty
          ? EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All quiet',
              message:
                  'Alerts for followed reporters, keywords and replies '
                  'appear here.',
              actionLabel: 'Add a keyword',
              onAction: () => context.push<void>(const KeywordAlertsPage()),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                ChoiceChips<AlertKind?>(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  values: [null, ...AlertKind.values.where(kinds.contains)],
                  selected: kinds.contains(_kind) ? _kind : null,
                  labelOf: (k) => switch (k) {
                    null => 'All',
                    AlertKind.breaking => 'Breaking',
                    AlertKind.reporter => 'Reporters',
                    AlertKind.keyword => 'Keywords',
                    AlertKind.live => 'Live',
                    AlertKind.reply => 'Replies',
                  },
                  onSelected: (k) => setState(() => _kind = k),
                ),
                const SizedBox(height: Gap.sm),
                for (final alert in shown)
                  _AlertTile(
                    alert,
                    isUnseen: prefs.isUnseen(alert),
                    onTap: () => _open(alert),
                  ),
              ],
            ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile(this.alert, {required this.isUnseen, required this.onTap});

  final NewsAlert alert;
  final bool isUnseen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: isUnseen ? context.colors.primary.withValues(alpha: .05) : null,
        border: Border(
          bottom: BorderSide(color: context.colors.outlineVariant),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            alert.kind.icon,
            color: alert.kind == AlertKind.breaking
                ? context.colors.primary
                : context.colors.onSurfaceVariant,
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${alert.title} · ${Fmt.ago(alert.at)}',
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  alert.body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium?.copyWith(
                    fontWeight: isUnseen ? FontWeight.w700 : FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          if (isUnseen)
            Padding(
              padding: const EdgeInsets.only(left: Gap.sm, top: 6),
              child: Icon(Icons.circle, size: 9, color: context.colors.primary),
            ),
        ],
      ),
    ),
  );
}
