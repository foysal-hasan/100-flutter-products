import 'package:clinicly/core/core.dart';

import '../../domain/doctor_query.dart';
import '../widgets/care_context.dart';
import '../widgets/fields.dart';

/// Returns the edited [DoctorQuery].
class FindFilterSheet extends StatefulWidget {
  const FindFilterSheet({super.key, required this.query});

  final DoctorQuery query;

  @override
  State<FindFilterSheet> createState() => _FindFilterSheetState();
}

class _FindFilterSheetState extends State<FindFilterSheet> {
  late DoctorQuery _query = widget.query;

  void _set(DoctorQuery query) => setState(() => _query = query);

  @override
  Widget build(BuildContext context) {
    final languages = {
      for (final d in context.doctors) ...d.languages,
    }.where((l) => l != 'English').toList()..sort();
    final plan = context.patient(context.prefs.patientId)?.plan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Filter and sort', style: context.text.headlineSmall),
        const FieldLabel('Sort by', top: 16),
        WrapChoice<DoctorSort>(
          values: DoctorSort.values,
          selected: _query.sort,
          labelOf: (s) => s.label,
          onSelected: (s) => _set(_query.copyWith(sort: s)),
        ),
        const FieldLabel('Available'),
        ChoiceChips<int?>(
          values: const [null, 1, 3, 7],
          selected: _query.withinDays,
          labelOf: (d) => switch (d) {
            null => 'Any time',
            1 => 'Today',
            _ => 'Within $d days',
          },
          onSelected: (d) => _set(_query.copyWith(withinDays: () => d)),
        ),
        const FieldLabel('Speaks'),
        ChoiceChips<String?>(
          values: [null, ...languages],
          selected: _query.language,
          labelOf: (l) => l ?? 'Any language',
          onSelected: (l) => _set(_query.copyWith(language: () => l)),
        ),
        FieldLabel(
          _query.maxFee >= DoctorQuery.feeLimit
              ? 'Any price'
              : 'Up to ${Fmt.money(_query.maxFee, decimals: 0)}',
        ),
        Slider(
          value: _query.maxFee,
          min: 50,
          max: DoctorQuery.feeLimit,
          divisions: 15,
          onChanged: (v) => _set(_query.copyWith(maxFee: v)),
        ),
        for (final (title, value, onChanged) in [
          (
            'Accepts ${plan?.label ?? 'my insurance'}',
            _query.onlyInsured,
            (bool on) => _set(_query.copyWith(onlyInsured: on)),
          ),
          (
            'Offers video visits',
            _query.onlyVideo,
            (bool on) => _set(_query.copyWith(onlyVideo: on)),
          ),
          (
            'Saved doctors only',
            _query.onlySaved,
            (bool on) => _set(_query.copyWith(onlySaved: on)),
          ),
        ])
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(title),
            value: value,
            onChanged: onChanged,
          ),
        const SizedBox(height: 12),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.pop(
                  DoctorQuery(text: _query.text, specialty: _query.specialty),
                ),
                child: const Text('Reset'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: () => context.pop(_query),
                child: const Text('Show doctors'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
