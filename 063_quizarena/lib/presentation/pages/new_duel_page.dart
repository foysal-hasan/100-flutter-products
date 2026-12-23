import 'package:quizarena/core/core.dart';

import '../../domain/player.dart';
import '../../domain/question.dart';
import '../arena_context.dart';
import '../widgets/category_style.dart';
import 'duel_page.dart';

/// Picks an opponent and a category.
class NewDuelPage extends StatefulWidget {
  const NewDuelPage({super.key, this.rival, this.category});

  final Rival? rival;
  final QuizCategory? category;

  @override
  State<NewDuelPage> createState() => _NewDuelPageState();
}

class _NewDuelPageState extends State<NewDuelPage> {
  late String? _rivalId = widget.rival?.id;
  late QuizCategory? _category = widget.category;
  String _query = '';

  void _create(Rival rival) {
    final duel = context.createDuel(rival, _category);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => DuelPage(duelId: duel.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rivals = context.watchAll<Rival>();
    final needle = _query.trim().toLowerCase();
    final found =
        rivals.where((r) => r.name.toLowerCase().contains(needle)).toList()
          ..sort((a, b) {
            if (a.isFriend != b.isFriend) return a.isFriend ? -1 : 1;
            return a.name.compareTo(b.name);
          });
    final rival = rivals.where((r) => r.id == _rivalId).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('New duel')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text('Category', style: context.text.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in [null, ...QuizCategory.values])
                ChoiceChip(
                  avatar: Icon(
                    categoryIcon(category),
                    size: 18,
                    color: category == _category
                        ? context.colors.onPrimary
                        : readable(context, categoryColor(category)),
                  ),
                  label: Text(
                    category?.label ?? 'Mixed',
                    style: TextStyle(
                      color: category == _category
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: category == _category,
                  onSelected: (_) => setState(() => _category = category),
                ),
            ],
          ),
          const SectionHeader('Opponent'),
          SearchField(
            hint: 'Search players',
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 10),
          if (found.isEmpty)
            const EmptyState(
              icon: Icons.person_search_rounded,
              title: 'Nobody by that name',
            )
          else
            Card(
              child: Column(
                children: [
                  for (final r in found)
                    ListTile(
                      onTap: () => setState(() => _rivalId = r.id),
                      selected: r.id == _rivalId,
                      selectedTileColor: context.colors.primary.withValues(
                        alpha: 0.16,
                      ),
                      selectedColor: context.colors.onSurface,
                      leading: Avatar(r.name, size: 40),
                      title: Text(r.name),
                      subtitle: Text(
                        '${r.isFriend ? 'Friend, ' : ''}strong in '
                        '${r.favourite.label}',
                      ),
                      trailing: r.id == _rivalId
                          ? Icon(
                              Icons.check_circle_rounded,
                              color: context.colors.primary,
                            )
                          : null,
                    ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: FilledButton(
          onPressed: rival == null ? null : () => _create(rival),
          child: Text(
            rival == null
                ? 'Choose an opponent'
                : 'Challenge ${rival.name.split(' ').first}',
          ),
        ),
      ),
    );
  }
}
