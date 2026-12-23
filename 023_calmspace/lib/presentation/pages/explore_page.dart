import 'package:calmspace/core/core.dart';

import '../../domain/course.dart';
import '../../domain/meditation.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/course_card.dart';
import '../widgets/session_card.dart';

/// Courses and the full, filterable session library.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _search = TextEditingController();
  SessionFilter _filter = const SessionFilter();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _set(SessionFilter filter) => setState(() => _filter = filter);

  void _clear() {
    _search.clear();
    _set(SessionFilter(sort: _filter.sort));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Explore'),
      actions: [
        IconButton(
          tooltip: _filter.favorites ? 'Show everything' : 'Show favorites',
          onPressed: () =>
              _set(_filter.copyWith(favorites: !_filter.favorites)),
          icon: Icon(
            _filter.favorites
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
          ),
        ),
        PopupMenuButton<SessionSort>(
          tooltip: 'Sort sessions',
          icon: const Icon(Icons.swap_vert_rounded),
          initialValue: _filter.sort,
          onSelected: (sort) => _set(_filter.copyWith(sort: sort)),
          itemBuilder: (_) => [
            for (final sort in SessionSort.values)
              PopupMenuItem(value: sort, child: Text(sort.label)),
          ],
        ),
      ],
    ),
    body: CollectionView<Meditation>(
      builder: (context, all) {
        final found = _filter.apply(all);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            SearchField(
              controller: _search,
              hint: 'Title, guide or theme',
              onChanged: (q) => _set(_filter.copyWith(query: q)),
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<Topic?>(
              values: const [null, ...Topic.values],
              selected: _filter.topic,
              labelOf: (t) => t?.label ?? 'All',
              onSelected: (t) => _set(_filter.copyWith(topic: () => t)),
            ),
            const SizedBox(height: Gap.sm),
            ChoiceChips<LengthFilter>(
              values: LengthFilter.values,
              selected: _filter.length,
              labelOf: (l) => l.label,
              onSelected: (l) => _set(_filter.copyWith(length: l)),
            ),
            if (!_filter.isActive) const _Courses(),
            SectionHeader(
              _filter.isActive ? '${found.length} sessions' : 'All sessions',
              actionLabel: _filter.isActive ? 'Clear filters' : null,
              onAction: _clear,
            ),
            if (found.isEmpty)
              EmptyState(
                icon: Icons.filter_alt_off_outlined,
                title: _filter.favorites
                    ? 'No favorites here yet'
                    : 'Nothing matches',
                message: 'Try a different length or theme.',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final session in found) SessionRow(session),
          ],
        );
      },
    ),
  );
}

class _Courses extends StatelessWidget {
  const _Courses();

  @override
  Widget build(BuildContext context) {
    final sittings = context.watchSittings();
    final courses = context.watch<CollectionCubit<Course>>().items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Courses'),
        SizedBox(
          height: 206,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: courses.length,
            separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
            itemBuilder: (context, index) => SizedBox(
              width: 264,
              child: CourseCard(
                CourseProgress(courses[index], sittings, DateTime.now()),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
