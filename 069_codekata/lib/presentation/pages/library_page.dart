import 'package:codekata/core/core.dart';

import '../../domain/kata.dart';
import '../dojo_context.dart';
import 'concept_page.dart';
import 'playground_page.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dojo = context.watchDojo();
    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'playground',
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.onPrimary,
        onPressed: () => context.push<void>(const PlaygroundPage()),
        icon: const Icon(Icons.science_outlined),
        label: const Text('Playground'),
      ),
      body: CollectionView<Concept>(
        builder: (context, concepts) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            const SectionHeader(
              'Your snippets',
              padding: EdgeInsets.only(bottom: 10),
            ),
            if (dojo.snippets.isEmpty)
              Text(
                'Save code from the playground to keep it here.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (final (i, s) in dojo.snippets.indexed) ...[
                      if (i > 0) const Divider(indent: 16),
                      ListTile(
                        title: Text(s.title),
                        subtitle: Text(
                          '${'\n'.allMatches(s.code).length + 1} lines, ${Fmt.ago(s.updatedAt)}',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () =>
                            context.push<void>(PlaygroundPage(snippet: s)),
                      ),
                    ],
                  ],
                ),
              ),
            const SectionHeader('Concepts'),
            for (final c in concepts)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  onTap: () => context.push<void>(ConceptPage(conceptId: c.id)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.title, style: context.text.titleMedium),
                            const SizedBox(height: 2),
                            Text(
                              c.summary,
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${dojo.challenges.where((x) => x.topic == c.title && dojo.isSolved(x.id)).length}/${dojo.challenges.where((x) => x.topic == c.title).length}',
                        style: context.text.labelLarge?.copyWith(
                          color: context.pass,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
