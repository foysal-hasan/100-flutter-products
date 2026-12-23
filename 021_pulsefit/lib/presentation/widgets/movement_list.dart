import 'package:pulsefit/core/core.dart';

import '../../domain/movement.dart';
import '../pages/exercise_page.dart';
import '../training_context.dart';
import 'muscle_style.dart';

/// Searchable exercise library. With [onPicked] it acts as a picker.
class MovementList extends StatefulWidget {
  const MovementList({
    super.key,
    required this.movements,
    this.onPicked,
    this.disabled = const {},
  });

  final List<Movement> movements;
  final ValueChanged<Movement>? onPicked;

  /// Names that cannot be picked again.
  final Set<String> disabled;

  @override
  State<MovementList> createState() => _MovementListState();
}

class _MovementListState extends State<MovementList> {
  static const _all = 'All';
  final _search = TextEditingController();
  String _muscle = _all;
  MovementSort _sort = MovementSort.name;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _muscle = _all;
  });

  @override
  Widget build(BuildContext context) {
    final logs = context.watchLogs();
    final found = findMovements(
      widget.movements,
      query: _search.text,
      muscle: _muscle == _all ? null : _muscle,
      sort: _sort,
      logs: logs,
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 10),
          child: Row(
            children: [
              Expanded(
                child: SearchField(
                  controller: _search,
                  hint: 'Name, muscle or equipment',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              PopupMenuButton<MovementSort>(
                tooltip: 'Sort exercises',
                icon: const Icon(Icons.swap_vert_rounded),
                initialValue: _sort,
                onSelected: (sort) => setState(() => _sort = sort),
                itemBuilder: (_) => [
                  for (final sort in MovementSort.values)
                    PopupMenuItem(value: sort, child: Text(sort.label)),
                ],
              ),
            ],
          ),
        ),
        ChoiceChips<String>(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          values: const [_all, ...muscles],
          selected: _muscle,
          onSelected: (value) => setState(() => _muscle = value),
        ),
        const SizedBox(height: Gap.sm),
        Expanded(
          child: found.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No exercises match',
                  actionLabel: 'Clear filters',
                  onAction: _clear,
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: found.length,
                  itemBuilder: (context, index) {
                    final m = found[index];
                    final times = logs
                        .where((l) => l.exerciseNames.contains(m.name))
                        .length;
                    final taken = widget.disabled.contains(m.name);
                    return ListTile(
                      enabled: !taken,
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      leading: MuscleBadge(m.muscle),
                      title: Text(m.name),
                      subtitle: Text(
                        '${m.muscle} · ${m.equipment}${m.custom ? ' · Yours' : ''}',
                      ),
                      trailing: widget.onPicked == null
                          ? Text(
                              times == 0 ? 'New' : '$times×',
                              style: context.text.titleSmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            )
                          : Icon(
                              taken
                                  ? Icons.check_circle_rounded
                                  : Icons.add_circle_outline_rounded,
                            ),
                      onTap: () => widget.onPicked == null
                          ? context.push<void>(ExercisePage(name: m.name))
                          : widget.onPicked!(m),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
