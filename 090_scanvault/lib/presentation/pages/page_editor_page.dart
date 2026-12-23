import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../widgets/common.dart';
import '../widgets/filter_bar.dart';
import '../widgets/paper_view.dart';

/// Filter and rotation of one page.
class PageEditorPage extends StatefulWidget {
  const PageEditorPage({
    super.key,
    required this.document,
    required this.index,
  });

  final ScanDocument document;
  final int index;

  @override
  State<PageEditorPage> createState() => _PageEditorPageState();
}

class _PageEditorPageState extends State<PageEditorPage> {
  late DocPage _page = widget.document.pages[widget.index];
  bool _isForAll = false;

  void _save() {
    context.documents.update(
      widget.document.copyWith(
        pages: [
          for (final (i, page) in widget.document.pages.indexed)
            i == widget.index
                ? _page
                : _isForAll
                ? page.copyWith(filter: _page.filter)
                : page,
        ],
      ),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Adjust page ${widget.index + 1}'),
      actions: [
        IconButton(
          tooltip: 'Rotate left',
          onPressed: () => setState(
            () => _page = _page.copyWith(quarterTurns: _page.quarterTurns + 3),
          ),
          icon: const Icon(Icons.rotate_left_rounded),
        ),
        IconButton(
          tooltip: 'Rotate right',
          onPressed: () => setState(
            () => _page = _page.copyWith(quarterTurns: _page.quarterTurns + 1),
          ),
          icon: const Icon(Icons.rotate_right_rounded),
        ),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: PaperView(page: _page, kind: widget.document.kind),
            ),
          ),
        ),
        FilterBar(
          page: _page,
          kind: widget.document.kind,
          onChanged: (filter) =>
              setState(() => _page = _page.copyWith(filter: filter)),
        ),
        if (widget.document.pages.length > 1)
          SwitchListTile(
            title: const Text('Use this look for every page'),
            value: _isForAll,
            onChanged: (value) => setState(() => _isForAll = value),
          ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: FilledButton(onPressed: _save, child: const Text('Save page')),
    ),
  );
}
