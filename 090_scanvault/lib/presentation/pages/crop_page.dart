import 'package:scanvault/core/core.dart';

import '../../data/demo_camera.dart';
import '../../domain/document.dart';
import '../../domain/geometry.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/desk_view.dart';
import '../widgets/filter_bar.dart';
import '../widgets/paper_view.dart';

/// Adjusts the corners of a picture and shows the flattened result. Pops with
/// the finished page.
class CropPage extends StatefulWidget {
  const CropPage({super.key, required this.sheet, required this.kind});

  final DeskSheet sheet;
  final DocumentKind kind;

  @override
  State<CropPage> createState() => _CropPageState();
}

class _CropPageState extends State<CropPage> {
  late Quad _quad = widget.sheet.quad;
  late PageFilter _filter = context.read<PrefsCubit>().state.defaultFilter;
  bool _isFlattened = false;

  DocPage get _page => DocPage(
    lines: widget.sheet.lines,
    filter: _filter,
    crop: cropOnPaper(paper: widget.sheet.quad, crop: _quad),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_isFlattened ? 'Choose a look' : 'Adjust corners'),
      actions: [
        if (!_isFlattened)
          TextButton(
            onPressed: () => setState(() => _quad = widget.sheet.quad),
            child: const Text('Detect'),
          ),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Center(
              child: _isFlattened
                  ? PaperView(page: _page, kind: widget.kind)
                  : AspectRatio(
                      aspectRatio: 0.75,
                      child: _CornerEditor(
                        sheet: widget.sheet,
                        kind: widget.kind,
                        quad: _quad,
                        onChanged: (quad) => setState(() => _quad = quad),
                      ),
                    ),
            ),
          ),
        ),
        if (_isFlattened)
          FilterBar(
            page: _page,
            kind: widget.kind,
            onChanged: (filter) => setState(() => _filter = filter),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              _quad.isUsable
                  ? 'Drag the corners to the edges of the paper.'
                  : 'The corners cross or are too close together.',
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(
                color: _quad.isUsable
                    ? context.colors.onSurfaceVariant
                    : context.colors.error,
              ),
            ),
          ),
        const SizedBox(height: 8),
      ],
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _isFlattened
                  ? () => setState(() => _isFlattened = false)
                  : () => context.pop<void>(),
              child: Text(_isFlattened ? 'Corners' : 'Retake'),
            ),
          ),
          Expanded(
            child: FilledButton(
              onPressed: _isFlattened
                  ? () => context.pop(_page)
                  : _quad.isUsable
                  ? () => setState(() => _isFlattened = true)
                  : null,
              child: Text(_isFlattened ? 'Keep page' : 'Flatten'),
            ),
          ),
        ],
      ),
    ),
  );
}

class _CornerEditor extends StatelessWidget {
  const _CornerEditor({
    required this.sheet,
    required this.kind,
    required this.quad,
    required this.onChanged,
  });

  final DeskSheet sheet;
  final DocumentKind kind;
  final Quad quad;
  final ValueChanged<Quad> onChanged;

  static const _names = [
    'Top left corner',
    'Top right corner',
    'Bottom right corner',
    'Bottom left corner',
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DeskView(sheet: sheet, kind: kind, outline: quad),
          ),
          for (final (i, corner) in quad.corners.indexed)
            Positioned(
              left: corner.x * size.width - 24,
              top: corner.y * size.height - 24,
              child: Semantics(
                label: _names[i],
                child: GestureDetector(
                  key: ValueKey('corner_$i'),
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (details) => onChanged(
                    quad.withCorner(i, (
                      x: corner.x + details.delta.dx / size.width,
                      y: corner.y + details.delta.dy / size.height,
                    )),
                  ),
                  child: SizedBox.square(
                    dimension: 48,
                    child: Center(
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: context.colors.tertiary,
                            width: 5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
