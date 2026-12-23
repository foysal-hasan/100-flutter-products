import 'package:newswire/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/article.dart';
import '../reader_context.dart';

class KeywordAlertsPage extends StatefulWidget {
  const KeywordAlertsPage({super.key});

  @override
  State<KeywordAlertsPage> createState() => _KeywordAlertsPageState();
}

class _KeywordAlertsPageState extends State<KeywordAlertsPage> {
  final _form = GlobalKey<FormState>();
  final _phrase = TextEditingController();

  @override
  void dispose() {
    _phrase.dispose();
    super.dispose();
  }

  void _add() {
    if (!_form.currentState!.validate()) return;
    context.store<KeywordAlert>().add(
      KeywordAlert(id: newId(), phrase: _phrase.text.trim()),
    );
    _phrase.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final keywords = context.all<KeywordAlert>();
    final articles = context.all<Article>();
    return Scaffold(
      appBar: AppBar(title: const Text('Keyword alerts')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(
            'Get an alert whenever a new story mentions a word or phrase.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          Form(
            key: _form,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Gap.sm,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _phrase,
                    validator: (v) => KeywordAlert.validate(v, keywords),
                    onFieldSubmitted: (_) => _add(),
                    decoration: const InputDecoration(
                      hintText: 'Word or phrase',
                    ),
                  ),
                ),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          if (keywords.isEmpty)
            const EmptyState(icon: Icons.tag_rounded, title: 'No keywords yet'),
          for (final keyword in keywords)
            Builder(
              builder: (context) {
                final hits = articles
                    .where((a) => a.mentions(keyword.phrase))
                    .length;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(keyword.phrase),
                  subtitle: Text(
                    hits == 0
                        ? 'No stories yet'
                        : '$hits in the archive so far',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: keyword.isEnabled,
                        onChanged: (v) => context.store<KeywordAlert>().update(
                          keyword.copyWith(isEnabled: v),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Delete keyword',
                        onPressed: () => context.removeWithUndo(
                          keyword,
                          'Alert for "${keyword.phrase}" removed',
                        ),
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
