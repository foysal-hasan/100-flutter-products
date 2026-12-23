import 'package:helpdesk/core/core.dart';

import '../../domain/library.dart';
import '../../domain/people.dart';
import '../desk.dart';
import 'article_form_page.dart';
import 'article_page.dart';
import 'macro_form_page.dart';
import '../widgets/tone.dart';

/// Knowledge base articles and reply macros.
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this)
    ..addListener(() => setState(() {}));
  final _search = TextEditingController();

  @override
  void dispose() {
    _tabs.dispose();
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(_search.clear);

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final onArticles = _tabs.index == 0;
    final canCreate = onArticles || desk.can(Permission.manageMacros);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Articles'),
            Tab(text: 'Macros'),
          ],
        ),
      ),
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              heroTag: 'library_add',
              onPressed: () => context.push<void>(
                onArticles ? const ArticleFormPage() : const MacroFormPage(),
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(onArticles ? 'Article' : 'Macro'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: SearchField(
              controller: _search,
              hint: 'Search titles and text',
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _Articles(query: _search.text, onClear: _clear),
                _Macros(query: _search.text, onClear: _clear),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

bool _matches(String query, String title, String body) =>
    '$title $body'.toLowerCase().contains(query.trim().toLowerCase());

class _Articles extends StatelessWidget {
  const _Articles({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => CollectionView<Article>(
    empty: const EmptyState(
      icon: Icons.menu_book_outlined,
      title: 'No articles yet',
      message: 'Write the first answer your team repeats.',
    ),
    builder: (context, items) {
      final visible = items
          .where((a) => _matches(query, a.title, a.body))
          .toList();
      if (visible.isEmpty) return _NoMatch(onClear);
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: visible.length,
        separatorBuilder: (_, _) => const SizedBox(height: Gap.sm),
        itemBuilder: (context, i) {
          final a = visible[i];
          return AppCard(
            onTap: () => context.push<void>(ArticlePage(id: a.id)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Gap.md,
              children: [
                Icon(a.topic.icon, color: context.colors.primary, size: 22),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Text(a.title, style: context.text.titleMedium),
                      Row(
                        spacing: Gap.sm,
                        children: [
                          Text(
                            a.topic.label,
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                          if (a.helpfulness != null)
                            Text(
                              '${Fmt.percent(a.helpfulness!)} helpful',
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          if (!a.published)
                            Pill(
                              'Draft',
                              color: context.tone(const Color(0xFF64748B)),
                            )
                          else if (a.needsReview(DateTime.now()))
                            Pill(
                              'Needs review',
                              color: context.tone(const Color(0xFFB45309)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _Macros extends StatelessWidget {
  const _Macros({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final canEdit = Desk.watch(context).can(Permission.manageMacros);
    return CollectionView<Macro>(
      empty: const EmptyState(
        icon: Icons.bolt_rounded,
        title: 'No macros yet',
        message: 'Macros fill in the reply you type most often.',
      ),
      builder: (context, items) {
        final visible =
            items.where((m) => _matches(query, m.title, m.body)).toList()
              ..sort((a, b) => b.uses.compareTo(a.uses));
        if (visible.isEmpty) return _NoMatch(onClear);
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          itemCount: visible.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.sm),
          itemBuilder: (context, i) {
            final m = visible[i];
            return AppCard(
              onTap: canEdit
                  ? () => context.push<void>(MacroFormPage(macro: m))
                  : () => context.toast('Only team leads can edit macros'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(m.title, style: context.text.titleMedium),
                      ),
                      if (m.statusAfter != null)
                        Pill(
                          m.statusAfter!.label,
                          color: context.tone(m.statusAfter!.color),
                        ),
                    ],
                  ),
                  Text(
                    m.body.replaceAll('\n\n', ' '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${m.topic?.label ?? 'Any topic'} · used ${m.uses} times',
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch(this.onClear);

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.search_off_rounded,
    title: 'No results',
    message: 'Try fewer or different words.',
    actionLabel: 'Clear search',
    onAction: onClear,
  );
}
