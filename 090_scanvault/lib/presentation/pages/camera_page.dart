import 'package:scanvault/core/core.dart';

import '../../data/demo_camera.dart';
import '../../domain/analysis.dart';
import '../../domain/document.dart';
import '../../domain/geometry.dart';
import '../widgets/desk_view.dart';
import '../widgets/paper_view.dart';
import 'crop_page.dart';
import 'save_scan_page.dart';
import 'write_page.dart';

/// Demo camera. Collects pages, then saves them as a new document or returns
/// them when [isAppending].
class CameraPage extends StatefulWidget {
  const CameraPage({super.key, this.folderId, this.isAppending = false});

  final String? folderId;
  final bool isAppending;

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  late final List<DeskSheet> _sheets = deskSheets(DateTime.now());
  final _pages = <DocPage>[];
  int _index = 0;

  DeskSheet get _sheet => _sheets[_index];

  static DocumentKind _kindOf(DeskSheet sheet) =>
      analyseText(DocPage(lines: sheet.lines).text).kind;

  Future<void> _capture() async {
    final page = await context.push<DocPage>(
      CropPage(sheet: _sheet, kind: _kindOf(_sheet)),
    );
    if (page == null || !mounted) return;
    setState(() {
      _pages.add(page);
      _index = (_index + 1) % _sheets.length;
    });
  }

  Future<void> _write() async {
    final page = await context.push<DocPage>(const WritePage());
    if (page != null && mounted) setState(() => _pages.add(page));
  }

  void _finish() {
    if (widget.isAppending) {
      context.pop(_pages);
      return;
    }
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(
        builder: (_) => SaveScanPage(pages: _pages, folderId: widget.folderId),
      ),
    );
  }

  Future<void> _leave() async {
    final navigator = Navigator.of(context);
    if (await context.confirm(
      title:
          'Discard ${_pages.length} scanned '
          '${_pages.length == 1 ? 'page' : 'pages'}?',
      action: 'Discard',
    )) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _pages.isEmpty,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave();
    },
    child: Scaffold(
      backgroundColor: const Color(0xFF101816),
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(onWrite: _write),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Center(
                        child: AspectRatio(
                          aspectRatio: 0.75,
                          child: DeskView(
                            sheet: _sheet,
                            kind: _kindOf(_sheet),
                            outline: _sheet.quad,
                          ),
                        ),
                      ),
                      const Align(
                        alignment: Alignment(0, 0.94),
                        child: _Hint(text: 'Page found. Hold still.'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _SheetPicker(
              sheets: _sheets,
              selected: _index,
              kindOf: _kindOf,
              onSelected: (i) => setState(() => _index = i),
            ),
            _Controls(pages: _pages, onCapture: _capture, onFinish: _finish),
          ],
        ),
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onWrite});

  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 8, 8),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Close camera',
          color: Colors.white,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.close_rounded),
        ),
        Expanded(
          child: Text(
            'Demo camera',
            textAlign: TextAlign.center,
            style: context.text.titleMedium?.copyWith(color: Colors.white),
          ),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: onWrite,
          icon: const Icon(Icons.edit_note_rounded),
          label: const Text('Type'),
        ),
      ],
    ),
  );
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    decoration: BoxDecoration(
      color: const Color(0xCC101816),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: context.text.labelLarge?.copyWith(color: Colors.white),
    ),
  );
}

class _SheetPicker extends StatelessWidget {
  const _SheetPicker({
    required this.sheets,
    required this.selected,
    required this.kindOf,
    required this.onSelected,
  });

  final List<DeskSheet> sheets;
  final int selected;
  final DocumentKind Function(DeskSheet sheet) kindOf;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 10,
    children: [
      for (final (i, sheet) in sheets.indexed)
        Semantics(
          button: true,
          selected: i == selected,
          label: sheet.name,
          child: GestureDetector(
            onTap: () => onSelected(i),
            child: Container(
              width: 48,
              height: 62,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: i == selected
                      ? context.colors.tertiary
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: PaperView(
                page: DocPage(
                  lines: sheet.lines,
                  filter: PageFilter.original,
                  crop: Quad.full,
                ),
                kind: kindOf(sheet),
                hasShadow: false,
              ),
            ),
          ),
        ),
    ],
  );
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.pages,
    required this.onCapture,
    required this.onFinish,
  });

  final List<DocPage> pages;
  final VoidCallback onCapture;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
    child: Row(
      children: [
        Expanded(
          child: Text(
            pages.isEmpty ? '' : '${pages.length} scanned',
            style: context.text.titleSmall?.copyWith(color: Colors.white),
          ),
        ),
        Semantics(
          button: true,
          label: 'Take picture',
          child: GestureDetector(
            key: const ValueKey('shutter'),
            onTap: onCapture,
            child: Container(
              width: 70,
              height: 70,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: pages.isEmpty
                ? null
                : FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(64, 44),
                    ),
                    onPressed: onFinish,
                    child: const Text('Done'),
                  ),
          ),
        ),
      ],
    ),
  );
}
