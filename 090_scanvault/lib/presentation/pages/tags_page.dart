import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/tags.dart';
import 'tag_page.dart';

class TagsPage extends StatelessWidget {
  const TagsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tags = countTags(
      context.watch<CollectionCubit<ScanDocument>>().items,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Tags')),
      body: tags.isEmpty
          ? const EmptyState(
              icon: Icons.sell_outlined,
              title: 'No tags yet',
              message: 'Add tags when you edit the details of a document.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Card(
                  child: Column(
                    children: [
                      for (final (i, MapEntry(key: tag, value: count))
                          in tags.entries.indexed) ...[
                        if (i > 0) const Divider(indent: 56),
                        ListTile(
                          leading: Icon(
                            Icons.sell_outlined,
                            color: context.colors.primary,
                          ),
                          title: Text(tag),
                          trailing: Text(
                            '$count',
                            style: context.text.titleSmall,
                          ),
                          onTap: () => context.push<void>(TagPage(tag: tag)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
