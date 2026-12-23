import 'package:courseway/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/course.dart';

/// Edits catalogue filters. Pops with the new [CourseQuery].
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.query});

  final CourseQuery query;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late CourseQuery _query = widget.query;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text('Filter and sort', style: context.text.titleLarge),
          ),
          TextButton(
            onPressed: () => setState(
              () => _query = CourseQuery(
                text: _query.text,
                category: _query.category,
              ),
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
      const SectionHeader('Level', padding: EdgeInsets.only(top: 8, bottom: 8)),
      ChoiceChips<Level?>(
        values: const [null, ...Level.values],
        selected: _query.level,
        labelOf: (l) => l?.label ?? 'Any',
        onSelected: (l) =>
            setState(() => _query = _query.copyWith(level: () => l)),
      ),
      const SectionHeader(
        'Length',
        padding: EdgeInsets.only(top: 18, bottom: 8),
      ),
      ChoiceChips<int?>(
        values: const [null, 20, 25],
        selected: _query.maxMinutes,
        labelOf: (m) => m == null ? 'Any' : 'Up to $m min',
        onSelected: (m) =>
            setState(() => _query = _query.copyWith(maxMinutes: () => m)),
      ),
      const SectionHeader('Sort', padding: EdgeInsets.only(top: 18, bottom: 8)),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final sort in CourseSort.values)
            ChoiceChip(
              label: Text(
                sort.label,
                style: TextStyle(
                  color: sort == _query.sort
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
              ),
              selected: sort == _query.sort,
              onSelected: (_) =>
                  setState(() => _query = _query.copyWith(sort: sort)),
            ),
        ],
      ),
      const SizedBox(height: 10),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Saved courses only'),
        value: _query.savedOnly,
        onChanged: (v) =>
            setState(() => _query = _query.copyWith(savedOnly: v)),
      ),
      const SizedBox(height: 10),
      FilledButton(
        onPressed: () => context.pop(_query),
        child: const Text('Show courses'),
      ),
    ],
  );
}
