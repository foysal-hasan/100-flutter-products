import 'package:petpals/core/core.dart';

import '../../domain/home_match.dart';
import '../../domain/pet.dart';
import '../../domain/pet_view.dart';
import '../cubits/settings_cubit.dart';
import '../pet_actions.dart';
import '../pet_scope.dart';
import '../widgets/adopt_filters.dart';
import '../widgets/match_badge.dart';
import '../widgets/pet_portrait.dart';
import 'compare_page.dart';
import 'home_page.dart';
import 'pet_page.dart';

class AdoptPage extends StatefulWidget {
  const AdoptPage({super.key});

  @override
  State<AdoptPage> createState() => _AdoptPageState();
}

class _AdoptPageState extends State<AdoptPage> {
  final _search = TextEditingController();
  PetFilter _filter = const PetFilter();
  late PetSort _sort = context.read<SettingsCubit>().state.defaultSort;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _filter = const PetFilter();
  });

  Future<void> _openFilters() async {
    final result = await context.sheet<(PetFilter, PetSort)>(
      (_) => AdoptFilters(filter: _filter, sort: _sort),
    );
    if (result == null || !mounted) return;
    setState(() {
      _filter = result.$1;
      _sort = result.$2;
    });
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<SettingsCubit, PetSettings>(
    listenWhen: (a, b) => a.defaultSort != b.defaultSort,
    listener: (_, s) => setState(() => _sort = s.defaultSort),
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Meet your match'),
        actions: [
          IconButton(
            tooltip: _filter.favouritesOnly
                ? 'Show all pets'
                : 'Show favourites',
            onPressed: () => setState(
              () => _filter = _filter.copyWith(
                favouritesOnly: !_filter.favouritesOnly,
              ),
            ),
            icon: Icon(
              _filter.favouritesOnly
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
            ),
          ),
          Badge.count(
            count: _filter.count,
            isLabelVisible: _filter.count > 0,
            offset: const Offset(-4, 4),
            child: IconButton(
              tooltip: 'Filters',
              onPressed: _openFilters,
              icon: const Icon(Icons.tune_rounded),
            ),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<Pet>(
        builder: (context, items) {
          final view = context.watchPets();
          final hideMisfits = context.select(
            (SettingsCubit c) => c.state.hideMisfits,
          );
          final now = DateTime.now();
          final pets = sortPets(
            items.where(
              (p) =>
                  _filter.matches(p, now) &&
                  (!hideMisfits || matchHome(p, view.home).isPossible),
            ),
            _sort,
            view.home,
            view.distanceOf,
          );
          final favourites = items.where((p) => p.favourite && !p.owned).length;
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                sliver: SliverList.list(
                  children: [
                    SearchField(
                      controller: _search,
                      hint: 'Name, breed or character',
                      onChanged: (v) =>
                          setState(() => _filter = _filter.copyWith(text: v)),
                    ),
                    const SizedBox(height: Gap.md),
                    ChoiceChips<Species?>(
                      values: const [null, ...Species.values],
                      selected: _filter.species,
                      labelOf: (s) => s?.plural ?? 'All pets',
                      onSelected: (s) => setState(
                        () => _filter = _filter.copyWith(species: () => s),
                      ),
                    ),
                    const SizedBox(height: Gap.md),
                    if (!view.home.isComplete)
                      _Banner(
                        icon: Icons.home_work_rounded,
                        text: 'Tell us about your home to see who fits',
                        onTap: () =>
                            context.push<void>(const HomeProfilePage()),
                      )
                    else if (_filter.favouritesOnly && favourites >= 2)
                      _Banner(
                        icon: Icons.compare_arrows_rounded,
                        text: 'Compare your favourites side by side',
                        onTap: () => context.push<void>(const ComparePage()),
                      )
                    else
                      Text(
                        '${pets.length} ${pets.length == 1 ? 'pet' : 'pets'} · ${_sort.label}',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    if (pets.isEmpty)
                      EmptyState(
                        icon: Icons.pets_rounded,
                        title: _filter.favouritesOnly && favourites == 0
                            ? 'No favourites yet'
                            : 'No pets match',
                        message: _filter.favouritesOnly && favourites == 0
                            ? 'Tap the heart on a pet you like.'
                            : 'Loosen a filter and look again.',
                        actionLabel: 'Show all pets',
                        onAction: _clear,
                      ),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisExtent: 236,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: pets.length,
                  itemBuilder: (_, i) => _PetCard(
                    key: ValueKey(pets[i].id),
                    pet: pets[i],
                    view: view,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, required this.onTap});

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    color: context.colors.tertiary.withValues(alpha: 0.12),
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Row(
      children: [
        Icon(icon, color: context.colors.tertiary),
        const SizedBox(width: Gap.md),
        Expanded(child: Text(text, style: context.text.titleSmall)),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}

class _PetCard extends StatelessWidget {
  const _PetCard({super.key, required this.pet, required this.view});

  final Pet pet;
  final PetView view;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(8),
    onTap: () => context.push<void>(PetPage(petId: pet.id)),
    child: Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              PetPortrait(pet: pet),
              if (view.home.isComplete)
                Positioned(
                  left: 8,
                  top: 8,
                  child: MatchBadge(matchHome(pet, view.home)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const SizedBox(width: Gap.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pet.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    '${ageLabel(pet.born, DateTime.now())}, ${pet.breed}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: pet.favourite ? 'Remove favourite' : 'Add favourite',
              visualDensity: VisualDensity.compact,
              onPressed: () => context.toggleFavourite(pet),
              icon: Icon(
                pet.favourite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: const Color(0xFFE11D48),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
