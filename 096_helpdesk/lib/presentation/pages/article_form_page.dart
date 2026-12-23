import 'package:helpdesk/core/core.dart';

import '../../domain/library.dart';
import '../../domain/people.dart';
import '../desk.dart';

class ArticleFormPage extends StatefulWidget {
  const ArticleFormPage({super.key, this.article});

  final Article? article;

  @override
  State<ArticleFormPage> createState() => _ArticleFormPageState();
}

class _ArticleFormPageState extends State<ArticleFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.article?.title);
  late final _body = TextEditingController(text: widget.article?.body);
  late Topic _topic = widget.article?.topic ?? Topic.technical;
  late bool _published = widget.article?.published ?? false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final old = widget.article;
    final article = Article(
      id: old?.id ?? newId(),
      title: _title.text.trim(),
      body: _body.text.trim(),
      topic: _topic,
      authorId: old?.authorId ?? meId,
      updatedAt: DateTime.now(),
      published: _published,
      helpful: old?.helpful ?? 0,
      unhelpful: old?.unhelpful ?? 0,
    );
    final cubit = context.read<CollectionCubit<Article>>();
    old == null ? cubit.add(article) : cubit.update(article);
    context
      ..pop<void>()
      ..toast(_published ? 'Article saved' : 'Draft saved');
  }

  @override
  Widget build(BuildContext context) {
    final canPublish = Desk.watch(context).can(Permission.publishArticles);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.article == null ? 'New article' : 'Edit article'),
        actions: [
          if (widget.article != null && canPublish)
            IconButton(
              tooltip: 'Delete article',
              onPressed: () {
                context.removeWithUndo<Article>(
                  widget.article!,
                  'Article deleted',
                );
                Navigator.of(context)
                  ..pop()
                  ..pop();
              },
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextFormField(
              controller: _title,
              validator: Validators.required,
              maxLines: null,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: Gap.lg),
            ChoiceChips<Topic>(
              values: Topic.values,
              selected: _topic,
              labelOf: (t) => t.label,
              onSelected: (t) => setState(() => _topic = t),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _body,
              validator: Validators.required,
              minLines: 10,
              maxLines: 20,
              decoration: const InputDecoration(
                labelText: 'Answer',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: Gap.lg),
            Card(
              child: SwitchListTile(
                title: const Text('Published'),
                subtitle: Text(
                  canPublish
                      ? 'Published articles are suggested on tickets'
                      : 'Only team leads can publish',
                ),
                value: _published,
                onChanged: canPublish
                    ? (v) => setState(() => _published = v)
                    : null,
              ),
            ),
            const SizedBox(height: Gap.xl),
            FilledButton(onPressed: _save, child: const Text('Save article')),
          ],
        ),
      ),
    );
  }
}
