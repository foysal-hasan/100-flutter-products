import 'package:metricly/core/core.dart';

import '../../domain/access.dart';

class AuditPage extends StatelessWidget {
  const AuditPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Audit trail')),
    body: CollectionView<AuditEntry>(
      empty: const EmptyState(
        icon: Icons.history_rounded,
        title: 'No changes yet',
      ),
      builder: (context, items) {
        final entries = [...items]..sort((a, b) => b.at.compareTo(a.at));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: entries.length,
          separatorBuilder: (_, _) => const Divider(indent: 56),
          itemBuilder: (context, i) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Avatar(entries[i].actor, size: 40),
            title: Text.rich(
              TextSpan(
                text: entries[i].actor,
                style: context.text.titleSmall,
                children: [
                  TextSpan(
                    text: ' ${entries[i].text}',
                    style: context.text.bodyMedium,
                  ),
                ],
              ),
            ),
            subtitle: Text(
              '${Fmt.date(entries[i].at)}, ${Fmt.time(entries[i].at)}',
            ),
          ),
        );
      },
    ),
  );
}
