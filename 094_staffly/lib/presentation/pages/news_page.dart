import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/records.dart';
import '../cubits/people_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';
import '../widgets/tone_pill.dart';

class NewsCard extends StatelessWidget {
  const NewsCard(this.news, {super.key});

  final Announcement news;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push<void>(NewsDetailPage(newsId: news.id)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 8,
          children: [
            if (news.isPinned)
              Icon(
                Icons.push_pin_rounded,
                size: 18,
                color: context.colors.tertiary,
              ),
            Expanded(child: Text(news.title, style: context.text.titleMedium)),
            if (!news.readBy.contains(currentEmployeeId))
              const TonePill('New', color: Color(0xFF7C3AED)),
          ],
        ),
        const SizedBox(height: 6),
        Muted(news.body, maxLines: 2),
        const SizedBox(height: 10),
        Row(
          spacing: 8,
          children: [
            Avatar(news.author, size: 24),
            Expanded(
              child: Text(
                '${news.author}, ${Fmt.dayMonth(news.at)}',
                style: context.text.bodySmall,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('News')),
    floatingActionButton: context.access.isHr
        ? FloatingActionButton.extended(
            heroTag: 'new_news',
            onPressed: () => context.push<void>(const NewsFormPage()),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Write'),
          )
        : null,
    body: CollectionView<Announcement>(
      empty: const EmptyState(
        icon: Icons.campaign_outlined,
        title: 'No news yet',
      ),
      builder: (context, items) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          for (final n in sortedNews(items))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NewsCard(n),
            ),
        ],
      ),
    ),
  );
}

class NewsDetailPage extends StatelessWidget {
  const NewsDetailPage({super.key, required this.newsId});

  final String newsId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Announcement>>();
    final news = cubit.byId(newsId);
    if (news == null) return Scaffold(appBar: AppBar());
    final isRead = news.readBy.contains(currentEmployeeId);
    final isHr = context.access.isHr;
    final everyone = context.employees;
    final missing = everyone.where((e) => !news.readBy.contains(e.id));
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (isHr) ...[
            IconButton(
              tooltip: 'Edit news',
              onPressed: () => context.push<void>(NewsFormPage(news: news)),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete news',
              onPressed: () {
                cubit.remove(news.id);
                context
                  ..undoToast('News deleted', () => cubit.add(news))
                  ..pop<void>();
              },
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Text(news.title, style: context.text.headlineSmall),
          const SizedBox(height: 14),
          Row(
            spacing: 10,
            children: [
              Avatar(news.author, size: 36),
              Expanded(child: Muted('${news.author}, ${Fmt.date(news.at)}')),
            ],
          ),
          const SizedBox(height: 20),
          Text(news.body, style: context.text.bodyLarge?.copyWith(height: 1.6)),
          if (context.access.canManage) ...[
            const SectionHeader('Read by'),
            AppCard(
              child: ShareRow(
                label: missing.isEmpty
                    ? 'Everyone'
                    : 'Missing: ${missing.take(3).map((e) => e.name.split(' ').first).join(', ')}${missing.length > 3 ? ' and ${missing.length - 3} more' : ''}',
                value: '${everyone.length - missing.length}/${everyone.length}',
                share: everyone.isEmpty
                    ? 0
                    : 1 - missing.length / everyone.length,
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: BottomBar(
        child: FilledButton(
          onPressed: isRead
              ? null
              : () => cubit.update(news.readByEmployee(currentEmployeeId)),
          child: Text(isRead ? 'You confirmed reading' : 'I have read this'),
        ),
      ),
    );
  }
}

class NewsFormPage extends StatefulWidget {
  const NewsFormPage({super.key, this.news});

  final Announcement? news;

  @override
  State<NewsFormPage> createState() => _NewsFormPageState();
}

class _NewsFormPageState extends State<NewsFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.news?.title);
  late final _body = TextEditingController(text: widget.news?.body);
  late var _pinned = widget.news?.isPinned ?? false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final desk = PeopleDesk.of(context);
    final cubit = context.read<CollectionCubit<Announcement>>();
    final old = widget.news;
    final news = Announcement(
      id: old?.id ?? newId(),
      title: _title.text.trim(),
      body: _body.text.trim(),
      author: old?.author ?? desk.actor,
      at: old?.at ?? DateTime.now(),
      isPinned: _pinned,
      // Edited news has to be read again.
      readBy: const {currentEmployeeId},
    );
    old == null ? cubit.add(news) : cubit.update(news);
    desk.log('News', '${old == null ? 'Published' : 'Edited'} "${news.title}"');
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: widget.news == null ? 'Write news' : 'Edit news',
    formKey: _form,
    submitLabel: 'Publish to everyone',
    onSubmit: _save,
    children: [
      TextFormField(
        controller: _title,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Title'),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _body,
        minLines: 8,
        maxLines: 20,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'What should everyone know?',
        ),
        validator: Validators.required,
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Keep on top'),
        value: _pinned,
        onChanged: (v) => setState(() => _pinned = v),
      ),
    ],
  );
}
