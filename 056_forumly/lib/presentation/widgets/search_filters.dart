import 'package:forumly/core/core.dart';

import '../../domain/feed.dart';
import '../../domain/forum.dart';

/// Filter sheet. Pops with the new query and sort order.
class SearchFilters extends StatefulWidget {
  const SearchFilters({
    super.key,
    required this.query,
    required this.sort,
    required this.communities,
  });

  final ThreadQuery query;
  final ThreadSort sort;
  final List<Community> communities;

  @override
  State<SearchFilters> createState() => _SearchFiltersState();
}

class _SearchFiltersState extends State<SearchFilters> {
  late String? _community = widget.query.communityId;
  late Flair? _flair = widget.query.flair;
  late Period _period = widget.query.period;
  late bool _unanswered = widget.query.unansweredOnly;
  late ThreadSort _sort = widget.sort;

  void _apply({bool reset = false}) => context.pop((
    reset
        ? ThreadQuery(text: widget.query.text)
        : ThreadQuery(
            text: widget.query.text,
            communityId: _community,
            flair: _flair,
            period: _period,
            unansweredOnly: _unanswered,
          ),
    _sort,
  ));

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: Text('Filters', style: context.text.titleLarge)),
          TextButton(
            onPressed: () => _apply(reset: true),
            child: const Text('Reset'),
          ),
        ],
      ),
      _Label('Sort by'),
      ChoiceChips<ThreadSort>(
        values: ThreadSort.values,
        selected: _sort,
        labelOf: (s) => s.label,
        onSelected: (s) => setState(() => _sort = s),
      ),
      _Label('Posted'),
      ChoiceChips<Period>(
        values: Period.values,
        selected: _period,
        labelOf: (p) => p.label,
        onSelected: (p) => setState(() => _period = p),
      ),
      _Label('Flair'),
      ChoiceChips<Flair?>(
        values: const [null, ...Flair.values],
        selected: _flair,
        labelOf: (f) => f?.label ?? 'Any',
        onSelected: (f) => setState(() => _flair = f),
      ),
      _Label('Community'),
      ChoiceChips<String?>(
        values: [null, for (final c in widget.communities) c.id],
        selected: _community,
        labelOf: (id) => id == null
            ? 'Any'
            : widget.communities.firstWhere((c) => c.id == id).name,
        onSelected: (id) => setState(() => _community = id),
      ),
      const SizedBox(height: Gap.sm),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Only questions without an answer'),
        value: _unanswered,
        onChanged: (on) => setState(() => _unanswered = on),
      ),
      const SizedBox(height: Gap.sm),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: _apply,
          child: const Text('Show results'),
        ),
      ),
    ],
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.lg, bottom: Gap.sm),
    child: Text(
      text,
      style: context.text.labelLarge?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );
}
