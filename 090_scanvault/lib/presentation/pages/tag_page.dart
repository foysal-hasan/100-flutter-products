import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/tags.dart';
import '../widgets/common.dart';
import '../widgets/document_list.dart';
import '../widgets/name_sheet.dart';

/// Documents with one tag, plus renaming and removing it everywhere.
class TagPage extends StatefulWidget {
  const TagPage({super.key, required this.tag});

  final String tag;

  @override
  State<TagPage> createState() => _TagPageState();
}

class _TagPageState extends State<TagPage> {
  late String _tag = widget.tag;

  Future<void> _rename() async {
    final cubit = context.documents;
    final known = countTags(cubit.items);
    final input = await context.sheet<String>(
      (_) => NameSheet(title: 'Rename tag', initial: _tag, label: 'Tag'),
    );
    if (input == null || !mounted) return;
    final name = cleanTag(input);
    if (name.isEmpty || name == _tag) return;
    if (known.containsKey(name)) {
      final confirmed = await context.confirm(
        title: 'Merge with "$name"?',
        message: 'Both tags become one on every document.',
        action: 'Merge',
      );
      if (!confirmed || !mounted) return;
    }
    retag(cubit.items, _tag, name).forEach(cubit.update);
    setState(() => _tag = name);
  }

  void _remove() {
    final cubit = context.documents;
    final before = cubit.items.where((d) => d.tags.contains(_tag)).toList();
    retag(before, _tag, null).forEach(cubit.update);
    context
      ..undoable(
        'Tag removed from ${before.length} documents',
        () => before.forEach(cubit.update),
      )
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final documents =
        context
            .watch<CollectionCubit<ScanDocument>>()
            .items
            .where((d) => d.isVisible && d.tags.contains(_tag))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Scaffold(
      appBar: AppBar(
        title: Text(_tag),
        actions: [
          IconButton(
            tooltip: 'Rename tag',
            onPressed: _rename,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Remove tag',
            onPressed: _remove,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: documents.isEmpty
          ? const EmptyState(
              icon: Icons.sell_outlined,
              title: 'No documents with this tag',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [DocumentList(documents: documents)],
            ),
    );
  }
}
