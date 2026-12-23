import 'package:skybound/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/fares.dart';
import '../../domain/traveller.dart';
import '../cubits/draft_cubit.dart';
import '../flyer_context.dart';
import '../widgets/rows.dart';
import 'seats_page.dart';
import 'traveller_form_page.dart';

/// Assigns saved travellers to the party. Ages must match the ticket types.
class PassengersPage extends StatefulWidget {
  const PassengersPage({super.key});

  @override
  State<PassengersPage> createState() => _PassengersPageState();
}

class _PassengersPageState extends State<PassengersPage> {
  final _picked = <String>{};

  @override
  void initState() {
    super.initState();
    final draft = context.read<DraftCubit>().draft;
    _picked.addAll(draft.passengers.map((p) => p.travellerId));
    if (_picked.isEmpty && draft.query.adults > 0) {
      final me = context
          .read<TravellerCubit>()
          .items
          .where((t) => t.isMe)
          .firstOrNull;
      if (me != null) _picked.add(me.id);
    }
  }

  void _next(List<Traveller> people, DateTime date) {
    final passengers = [
      for (final t in people)
        Passenger(travellerId: t.id, name: t.name, type: t.typeOn(date)),
    ]..sort((a, b) => a.type.index.compareTo(b.type.index));
    context.read<DraftCubit>().change(
      (d) => d.copyWith(
        passengers: passengers,
        // Equatable compares the lists; a new party needs new seats.
        seats: d.copyWith(passengers: passengers) == d ? null : const [[], []],
      ),
    );
    context.push<void>(const SeatsPage());
  }

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<DraftCubit>().state;
    if (draft == null) return const Scaffold();
    final query = draft.query;
    final travelDate = query.back ?? query.depart;
    final saved = context.watch<TravellerCubit>().items;
    final people = saved.where((t) => _picked.contains(t.id)).toList();
    int open(PassengerType type) =>
        query.types.where((t) => t == type).length -
        people.where((t) => t.typeOn(query.depart) == type).length;
    final isComplete = PassengerType.values.every((t) => open(t) == 0);
    final missing = [
      for (final type in PassengerType.values)
        if (open(type) > 0)
          type == PassengerType.child && open(type) > 1
              ? '${open(type)} children'
              : plural(open(type), type.label.toLowerCase()),
    ].join(', ');
    return Scaffold(
      appBar: AppBar(title: const Text('Who is flying?')),
      bottomNavigationBar: StepBar(
        label: isComplete ? 'Everyone is set' : 'Still to choose',
        value: isComplete ? plural(people.length, 'traveller') : missing,
        action: 'Seats',
        onPressed: isComplete ? () => _next(people, query.depart) : null,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          for (final person in saved)
            _PersonTile(
              person: person,
              type: person.typeOn(query.depart),
              problem: person.documentProblem(travelDate),
              isPicked: _picked.contains(person.id),
              canPick:
                  _picked.contains(person.id) ||
                  open(person.typeOn(query.depart)) > 0,
              onChanged: (on) => setState(
                () => on ? _picked.add(person.id) : _picked.remove(person.id),
              ),
            ),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: () => context.push<void>(const TravellerFormPage()),
            icon: const Icon(Icons.person_add_alt_rounded),
            label: const Text('Add traveller'),
          ),
          const SizedBox(height: 14),
          Text(
            'Ticket types follow the age on the day of departure.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({
    required this.person,
    required this.type,
    required this.problem,
    required this.isPicked,
    required this.canPick,
    required this.onChanged,
  });

  final Traveller person;
  final PassengerType type;
  final String? problem;
  final bool isPicked;
  final bool canPick;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
      onTap: canPick ? () => onChanged(!isPicked) : null,
      child: Row(
        children: [
          Avatar(person.name),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(person.name, style: context.text.titleSmall),
                Text(
                  problem ?? type.label,
                  style: context.text.bodySmall?.copyWith(
                    color: problem == null
                        ? context.colors.onSurfaceVariant
                        : const Color(0xFFD97706),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit ${person.name}',
            onPressed: () =>
                context.push<void>(TravellerFormPage(traveller: person)),
            icon: const Icon(Icons.edit_outlined, size: 20),
          ),
          Checkbox(
            value: isPicked,
            onChanged: canPick ? (v) => onChanged(v ?? false) : null,
          ),
        ],
      ),
    ),
  );
}
