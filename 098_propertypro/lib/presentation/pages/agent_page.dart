import 'package:flutter/services.dart';
import 'package:propertypro/core/core.dart';

import '../market_scope.dart';
import '../widgets/home_card.dart';

class AgentPage extends StatelessWidget {
  const AgentPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final agent = market.agent(id);
    if (agent == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Agent not found',
        ),
      );
    }
    final homes = market.homes
        .where((h) => h.agentId == id && h.isPublic)
        .toList();
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            spacing: Gap.lg,
            children: [
              Avatar(agent.name, size: 76),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(agent.name, style: context.text.headlineSmall),
                    Text('Agent since ${agent.since}'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Text(agent.bio, style: context.text.bodyLarge),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(label: 'Homes sold', value: '${agent.sales}'),
              ),
              Expanded(
                child: StatTile(
                  label: 'On the market',
                  value: '${homes.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          Card(
            child: ListTile(
              leading: const Icon(Icons.call_outlined),
              title: Text(agent.phone),
              trailing: IconButton(
                tooltip: 'Copy number',
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: agent.phone));
                  if (context.mounted) context.toast('Number copied');
                },
                icon: const Icon(Icons.copy_rounded, size: 19),
              ),
            ),
          ),
          const SectionHeader('Listings'),
          for (final h in homes)
            HomeRow(h, trailing: h.isActive ? null : Pill(h.status.label)),
        ],
      ),
    );
  }
}
