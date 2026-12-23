import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/person.dart';
import '../widgets/person_tile.dart';
import '../widgets/ticking.dart';
import 'person_form_page.dart';

class TeamPage extends StatefulWidget {
  const TeamPage({super.key});

  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  final _search = TextEditingController();
  Availability? _filter;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _filter = null;
  });

  void _add() => context.push<void>(const PersonFormPage());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Team'),
      actions: [
        IconButton(
          tooltip: 'Add person',
          onPressed: _add,
          icon: const Icon(Icons.person_add_alt_1_rounded),
        ),
      ],
    ),
    body: Ticking(
      builder: (context, utc) => CollectionView<Person>(
        empty: EmptyState(
          icon: Icons.group_add_outlined,
          title: 'Nobody here yet',
          message: 'Add teammates to see who is awake and at work.',
          actionLabel: 'Add person',
          onAction: _add,
        ),
        builder: (context, all) {
          Availability of(Person p) =>
              p.availabilityAt(catalogCity(p.cityId), utc);
          final query = _search.text.trim().toLowerCase();
          final people =
              [
                for (final p in all)
                  if ((_filter == null || of(p) == _filter) &&
                      '${p.name} ${p.role} ${catalogCity(p.cityId).name}'
                          .toLowerCase()
                          .contains(query))
                    p,
              ]..sort((a, b) {
                final byState = of(a).index.compareTo(of(b).index);
                return byState != 0 ? byState : a.name.compareTo(b.name);
              });
          int count(Availability? value) => value == null
              ? all.length
              : all.where((p) => of(p) == value).length;
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: SearchField(
                    controller: _search,
                    hint: 'Name, role or city',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: ChoiceChips<Availability?>(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  values: const [null, ...Availability.values],
                  selected: _filter,
                  labelOf: (v) => '${v?.label ?? 'Everyone'} ${count(v)}',
                  onSelected: (v) => setState(() => _filter = v),
                ),
              ),
              if (people.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.person_search_outlined,
                    title: 'No one matches',
                    message: _filter == null
                        ? 'Check the spelling or search by city.'
                        : 'Nobody is "${_filter!.label.toLowerCase()}" now.',
                    actionLabel: 'Clear filters',
                    onAction: _clear,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  sliver: SliverToBoxAdapter(
                    child: PeopleCard(people: people, utc: utc),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
