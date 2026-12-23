import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';
import 'dream_form_page.dart';
import '../widgets/moon.dart';

class DreamsPage extends StatefulWidget {
  const DreamsPage({super.key});

  @override
  State<DreamsPage> createState() => _DreamsPageState();
}

class _DreamsPageState extends State<DreamsPage> {
  final _search = TextEditingController();
  bool _lucidOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _new() => context.push<void>(DreamFormPage(date: DateTime.now()));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Dreams'),
      actions: [
        IconButton(
          tooltip: 'New dream',
          onPressed: _new,
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Dream>(
      empty: EmptyState(
        icon: Icons.auto_awesome_rounded,
        title: 'No dreams yet',
        message: 'Write a few words before you get up. They fade fast.',
        actionLabel: 'Write one down',
        onAction: _new,
      ),
      builder: (context, items) {
        final query = _search.text.trim().toLowerCase();
        final dreams = [
          for (final d in items)
            if ((!_lucidOnly || d.lucid) &&
                '${d.title} ${d.text}'.toLowerCase().contains(query))
              d,
        ]..sort((a, b) => b.date.compareTo(a.date));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            SearchField(
              controller: _search,
              hint: 'A person, a place, a feeling',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<bool>(
              values: const [false, true],
              selected: _lucidOnly,
              labelOf: (lucid) => lucid ? 'Lucid' : 'All dreams',
              onSelected: (v) => setState(() => _lucidOnly = v),
            ),
            if (dreams.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No dreams match',
                actionLabel: 'Clear filters',
                onAction: () => setState(() {
                  _search.clear();
                  _lucidOnly = false;
                }),
              ),
            for (final dream in dreams)
              Padding(
                padding: const EdgeInsets.only(top: Gap.md),
                child: _DreamCard(dream),
              ),
          ],
        );
      },
    ),
  );
}

class _DreamCard extends StatelessWidget {
  const _DreamCard(this.dream);

  final Dream dream;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () =>
        context.push<void>(DreamFormPage(date: dream.date, dream: dream)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                Fmt.weekday(dream.date),
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ),
            if (dream.lucid) Pill('Lucid', color: context.amber),
          ],
        ),
        const SizedBox(height: Gap.xs),
        Text(dream.title, style: context.text.titleLarge),
        const SizedBox(height: Gap.xs),
        Text(
          dream.text,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.md),
        Row(
          spacing: 4,
          children: [
            for (var i = 1; i <= 5; i++)
              Container(
                width: 18,
                height: 5,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: i <= dream.vividness
                      ? context.amber
                      : context.colors.outlineVariant,
                ),
              ),
            const SizedBox(width: 4),
            Text('vividness', style: context.text.labelSmall),
          ],
        ),
      ],
    ),
  );
}
