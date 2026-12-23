import 'package:keysafe/core/core.dart';

import '../../domain/health.dart';
import '../../domain/item.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/vault_controller.dart';
import '../widgets/vault_widgets.dart';

HealthReport watchHealth(BuildContext context) => HealthReport.of(
  context.watch<CollectionCubit<VaultItem>>().items,
  now: DateTime.now(),
  maxAgeDays: context.watch<SettingsCubit>().state.maxAgeDays,
);

class HealthPage extends StatelessWidget {
  const HealthPage({super.key});

  @override
  Widget build(BuildContext context) {
    final report = watchHealth(context);
    final ignored = context
        .watch<CollectionCubit<VaultItem>>()
        .items
        .where((i) => i.isIgnored && !i.isInTrash)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Vault health')),
      body: CollectionView<VaultItem>(
        empty: const EmptyState(
          icon: Icons.shield_outlined,
          title: 'The vault is empty',
        ),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _ScoreCard(report),
            const SectionHeader('What to look at'),
            Card(
              child: Column(
                children: [
                  for (final (i, kind) in IssueKind.values.indexed) ...[
                    if (i > 0) const Divider(indent: 72),
                    _IssueRow(kind: kind, count: report.issues[kind]!.length),
                  ],
                ],
              ),
            ),
            if (ignored.isNotEmpty) ...[
              const SectionHeader('Ignored'),
              ItemList(
                ignored,
                trailingOf: (item) => TextButton(
                  onPressed: () => VaultController.of(
                    context,
                  ).update(item.copyWith(isIgnored: false)),
                  child: const Text('Include'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard(this.report);

  final HealthReport report;

  @override
  Widget build(BuildContext context) {
    final color = scoreColor(report.score);
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          ProgressRing(
            value: report.score / 100,
            size: 116,
            thickness: 12,
            color: color,
            child: Text('${report.score}', style: context.text.headlineLarge),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scoreLabel(report.score),
                  style: context.text.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  report.affected == 0
                      ? 'All ${report.checked} passwords look good.'
                      : '${report.affected} items need attention. '
                            '${report.checked} passwords checked.',
                  style: context.text.bodyLarge?.copyWith(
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

class _IssueRow extends StatelessWidget {
  const _IssueRow({required this.kind, required this.count});

  final IssueKind kind;
  final int count;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: IconBadge(
      count == 0 ? Icons.check_rounded : issueIcon(kind),
      color: count == 0 ? const Color(0xFF059669) : const Color(0xFFB45309),
    ),
    title: Text(kind.label),
    subtitle: Text(count == 0 ? 'None found' : kind.explanation),
    trailing: count == 0
        ? null
        : Text('$count', style: context.text.titleLarge),
    onTap: count == 0 ? null : () => context.push<void>(IssuePage(kind: kind)),
  );
}

/// Items with one problem, and what to do about it.
class IssuePage extends StatelessWidget {
  const IssuePage({super.key, required this.kind});

  final IssueKind kind;

  @override
  Widget build(BuildContext context) {
    final items = watchHealth(context).issues[kind]!;
    // Equal passwords stay together so it is clear who shares one.
    final sorted = kind == IssueKind.reused
        ? ([...items]..sort((a, b) => a.password.compareTo(b.password)))
        : items;
    return Scaffold(
      appBar: AppBar(title: Text(kind.label)),
      body: items.isEmpty
          ? EmptyState(
              icon: Icons.verified_user_outlined,
              title: 'All fixed',
              message: 'Nothing left under ${kind.label.toLowerCase()}.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(kind.explanation, style: context.text.titleMedium),
                const SizedBox(height: 4),
                Text(
                  kind.advice,
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (kind == IssueKind.reused)
                  for (final password in {for (final i in sorted) i.password})
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ItemList([
                        for (final i in sorted)
                          if (i.password == password) i,
                      ]),
                    )
                else
                  ItemList(
                    sorted,
                    trailingOf: kind == IssueKind.old
                        ? (item) => Text(
                            '${DateTime.now().difference(item.passwordChangedAt).inDays} days',
                            style: context.text.labelLarge,
                          )
                        : kind == IssueKind.expiring
                        ? (item) => Text(
                            item.fields[FieldKey.expiry] ?? '',
                            style: context.text.labelLarge,
                          )
                        : null,
                  ),
              ],
            ),
    );
  }
}
