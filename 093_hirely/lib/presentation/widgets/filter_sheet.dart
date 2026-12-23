import 'package:hirely/core/core.dart';

import '../../domain/job.dart';
import '../../domain/job_filter.dart';
import '../cubits/career_desk.dart';
import 'form_fields.dart';

/// Pops with the new filter. The button counts results live.
class FilterSheet extends StatefulWidget {
  const FilterSheet(this.initial, {super.key});

  final JobFilter initial;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late var _filter = widget.initial;

  void _set({
    JobType? Function()? type,
    JobField? Function()? field,
    Level? Function()? level,
    bool? remoteOnly,
    int? minSalary,
    JobSort? sort,
  }) => setState(
    () => _filter = JobFilter(
      query: _filter.query,
      type: type == null ? _filter.type : type(),
      field: field == null ? _filter.field : field(),
      level: level == null ? _filter.level : level(),
      remoteOnly: remoteOnly ?? _filter.remoteOnly,
      minSalary: minSalary ?? _filter.minSalary,
      sort: sort ?? _filter.sort,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final count = _filter
        .apply(
          context.watch<CollectionCubit<Job>>().items,
          context.profile,
          DateTime.now(),
        )
        .length;
    const gap = EdgeInsets.only(top: 18, bottom: 10);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Filters', style: context.text.titleLarge)),
            TextButton(
              onPressed: () => setState(
                () => _filter = JobFilter(
                  query: _filter.query,
                  sort: _filter.sort,
                ),
              ),
              child: const Text('Reset'),
            ),
          ],
        ),
        const SectionHeader('Sort by', padding: EdgeInsets.only(bottom: 10)),
        WrapChips<JobSort>(
          values: JobSort.values,
          selected: _filter.sort,
          labelOf: (s) => s.label,
          onSelected: (s) => _set(sort: s),
        ),
        const SectionHeader('Field', padding: gap),
        WrapChips<JobField?>(
          values: const [null, ...JobField.values],
          selected: _filter.field,
          labelOf: (f) => f?.label ?? 'Any',
          onSelected: (f) => _set(field: () => f),
        ),
        const SectionHeader('Level', padding: gap),
        WrapChips<Level?>(
          values: const [null, ...Level.values],
          selected: _filter.level,
          labelOf: (l) => l?.label ?? 'Any',
          onSelected: (l) => _set(level: () => l),
        ),
        const SectionHeader('Type', padding: gap),
        WrapChips<JobType?>(
          values: const [null, ...JobType.values],
          selected: _filter.type,
          labelOf: (t) => t?.label ?? 'Any',
          onSelected: (t) => _set(type: () => t),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text('Salary from', style: context.text.titleMedium),
            ),
            Text(
              _filter.minSalary == 0 ? 'Any' : '${_filter.minSalary}k',
              style: context.text.titleMedium?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ],
        ),
        Slider(
          value: _filter.minSalary.toDouble(),
          max: 150,
          divisions: 15,
          label: '${_filter.minSalary}k',
          onChanged: (v) => _set(minSalary: v.round()),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Remote only'),
          value: _filter.remoteOnly,
          onChanged: (v) => _set(remoteOnly: v),
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: () => context.pop(_filter),
          child: Text(count == 1 ? 'Show 1 job' : 'Show $count jobs'),
        ),
      ],
    );
  }
}
