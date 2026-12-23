import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/insights.dart';
import '../../domain/visit.dart';
import '../salon.dart';
import 'client_page.dart';

class ClientsPage extends StatefulWidget {
  const ClientsPage({super.key});

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  final _search = TextEditingController();
  bool _byValue = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final done = salon.visits.where((v) => v.status == VisitStatus.completed);
    int spent(Client c) => done
        .where((v) => v.clientId == c.id)
        .fold(0, (sum, v) => sum + v.dueCents);
    final query = _search.text.trim().toLowerCase();
    final visible =
        [for (final c in salon.clients) salon.client(c.id)!]
            .where((c) => '${c.name} ${c.phone}'.toLowerCase().contains(query))
            .toList()
          ..sort(
            (a, b) => _byValue
                ? spent(b).compareTo(spent(a))
                : a.name.compareTo(b.name),
          );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guests'),
        actions: [
          IconButton(
            tooltip: _byValue ? 'Sort by name' : 'Sort by spending',
            onPressed: () => setState(() => _byValue = !_byValue),
            icon: Icon(
              _byValue ? Icons.sort_by_alpha_rounded : Icons.payments_outlined,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SearchField(
              controller: _search,
              hint: 'Name or phone',
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? EmptyState(
                    icon: Icons.person_search_outlined,
                    title: 'No guest found',
                    actionLabel: 'Clear search',
                    onAction: () => setState(_search.clear),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const Divider(indent: 60),
                    itemBuilder: (context, i) {
                      final c = visible[i];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Avatar(c.name),
                        title: Text(c.name),
                        subtitle: Text(
                          c.note.isEmpty ? c.phone : c.note,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Text(
                          money(spent(c)),
                          style: context.text.titleMedium,
                        ),
                        onTap: () => context.push<void>(ClientPage(id: c.id)),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
