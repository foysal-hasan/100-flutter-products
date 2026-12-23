import 'package:pollster/core/core.dart';

import '../../domain/discover.dart';
import '../../domain/poll.dart';

/// Filter sheet. Pops with the new query.
class BrowseFilters extends StatefulWidget {
  const BrowseFilters({super.key, required this.query});

  final PollQuery query;

  @override
  State<BrowseFilters> createState() => _BrowseFiltersState();
}

class _BrowseFiltersState extends State<BrowseFilters> {
  late PollQuery _query = widget.query;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: Text('Filters', style: context.text.titleLarge)),
          TextButton(
            onPressed: () => context.pop(
              PollQuery(
                text: widget.query.text,
                category: widget.query.category,
              ),
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
      const SizedBox(height: Gap.md),
      Text('Voting', style: context.text.labelLarge),
      const SizedBox(height: Gap.sm),
      ChoiceChips<PollStatus>(
        values: PollStatus.values,
        selected: _query.status,
        labelOf: (s) => s.label,
        onSelected: (s) => setState(() => _query = _query.copyWith(status: s)),
      ),
      const SizedBox(height: Gap.lg),
      Text('Kind of poll', style: context.text.labelLarge),
      const SizedBox(height: Gap.sm),
      ChoiceChips<PollType?>(
        values: const [null, ...PollType.values],
        selected: _query.type,
        labelOf: (t) => t?.label ?? 'Any',
        onSelected: (t) =>
            setState(() => _query = _query.copyWith(type: () => t)),
      ),
      const SizedBox(height: Gap.sm),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Only polls I have not answered'),
        value: _query.unvotedOnly,
        onChanged: (on) =>
            setState(() => _query = _query.copyWith(unvotedOnly: on)),
      ),
      const SizedBox(height: Gap.md),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => context.pop(_query),
          child: const Text('Show polls'),
        ),
      ),
    ],
  );
}
