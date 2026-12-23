import 'package:clinicly/core/core.dart';

import '../../domain/doctor.dart';
import '../../domain/doctor_query.dart';
import '../../domain/patient.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/care_context.dart';
import '../widgets/doctor_card.dart';
import 'find_filter_sheet.dart';

/// Doctor search. Also pushed with a preselected [specialty].
class FindPage extends StatefulWidget {
  const FindPage({super.key, this.specialty});

  final Specialty? specialty;

  @override
  State<FindPage> createState() => _FindPageState();
}

class _FindPageState extends State<FindPage> {
  final _search = TextEditingController();
  late DoctorQuery _query = DoctorQuery(
    specialty: widget.specialty,
    onlyInsured: context.read<PrefsCubit>().state.onlyInsured,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _filter() async {
    final next = await context.sheet<DoctorQuery>(
      (_) => FindFilterSheet(query: _query),
    );
    if (next != null) setState(() => _query = next);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Find a doctor')),
    body: CollectionView<Doctor>(
      builder: (context, doctors) {
        final finder = context.finder;
        final reviews = context.reviews;
        final clinics = {for (final c in context.clinics) c.id: c.name};
        final patientId = context.prefs.patientId;
        final plan = context.patient(patientId)?.plan ?? InsurancePlan.none;
        final next = {
          for (final d in doctors) d.id: finder.next(d, patientId: patientId),
        };
        final results = _query.apply(
          doctors: doctors,
          clinicOf: (d) => clinics[d.clinicId] ?? '',
          nextSlotOf: (d) => next[d.id],
          ratingOf: (d) => ratingOf(d, reviews).rating,
          plan: plan,
          now: finder.now,
        );
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: SearchField(
                      controller: _search,
                      hint: 'Doctor or clinic',
                      onChanged: (text) =>
                          setState(() => _query = _query.copyWith(text: text)),
                    ),
                  ),
                  Badge.count(
                    count: _query.filterCount,
                    isLabelVisible: _query.filterCount > 0,
                    child: IconButton.outlined(
                      tooltip: 'Filter and sort',
                      constraints: const BoxConstraints.tightFor(
                        width: 50,
                        height: 50,
                      ),
                      onPressed: _filter,
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ),
            ),
            ChoiceChips<Specialty?>(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              values: const [null, ...Specialty.values],
              selected: _query.specialty,
              labelOf: (s) => s?.label ?? 'All',
              onSelected: (s) =>
                  setState(() => _query = _query.copyWith(specialty: () => s)),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: results.isEmpty
                  ? EmptyState(
                      icon: Icons.person_search_rounded,
                      title: 'No doctors match',
                      message: 'Loosen a filter or try another specialty.',
                      actionLabel: 'Clear filters',
                      onAction: () => setState(() {
                        _search.clear();
                        _query = const DoctorQuery();
                      }),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            '${results.length} doctors, ${_query.sort.label.toLowerCase()}',
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        for (final doctor in results)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: DoctorCard(
                              doctor: doctor,
                              nextSlot: next[doctor.id],
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        );
      },
    ),
  );
}
