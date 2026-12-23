import 'package:meetly/core/core.dart';

import '../../domain/meeting.dart';
import '../widgets/action_tile.dart';
import '../widgets/decision_tile.dart';

/// Searchable log of every decision, grouped by month.
class DecisionsPage extends StatefulWidget {
  const DecisionsPage({super.key});

  @override
  State<DecisionsPage> createState() => _DecisionsPageState();
}

class _DecisionsPageState extends State<DecisionsPage> {
  final _search = TextEditingController();
  String _query = '';
  bool _activeOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Decision log')),
    body: CollectionView<Meeting>(
      builder: (context, items) {
        final meetings = [...items]..sort((a, b) => b.start.compareTo(a.start));
        final hits = [
          for (final m in meetings)
            for (final d in m.decisions)
              if ('${d.text} ${d.reason} ${m.title}'.toLowerCase().contains(
                    _query,
                  ) &&
                  (!_activeOnly || d.isActive))
                (m, d),
        ];
        final months = {
          for (final (m, _) in hits) DateTime(m.start.year, m.start.month),
        };
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            SearchField(
              controller: _search,
              hint: 'Search decisions and reasons',
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
            const SizedBox(height: 10),
            ChoiceChips<bool>(
              values: const [false, true],
              selected: _activeOnly,
              labelOf: (a) => a ? 'Still valid' : 'All',
              onSelected: (a) => setState(() => _activeOnly = a),
            ),
            if (hits.isEmpty)
              EmptyState(
                icon: Icons.gavel_rounded,
                title: 'No decisions found',
                actionLabel: _query.isEmpty ? null : 'Clear search',
                onAction: () {
                  _search.clear();
                  setState(() => _query = '');
                },
              ),
            for (final month in months) ...[
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 10),
                child: Text(
                  Fmt.pattern('MMMM y', month),
                  style: context.text.titleMedium,
                ),
              ),
              ListCard(
                children: [
                  for (final (m, d) in hits)
                    if (m.start.year == month.year &&
                        m.start.month == month.month)
                      DecisionTile(meeting: m, decision: d, showMeeting: true),
                ],
              ),
            ],
          ],
        );
      },
    ),
  );
}
