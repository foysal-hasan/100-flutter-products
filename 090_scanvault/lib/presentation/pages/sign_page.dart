import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/signature.dart';
import '../widgets/common.dart';
import '../widgets/paper_view.dart';
import '../widgets/signature_view.dart';
import 'signatures_page.dart';

/// Places a signature on a page by dragging it.
class SignPage extends StatefulWidget {
  const SignPage({super.key, required this.document, required this.index});

  final ScanDocument document;
  final int index;

  @override
  State<SignPage> createState() => _SignPageState();
}

class _SignPageState extends State<SignPage> {
  Stamp? _stamp;

  /// Signing works on the upright page, so rotation is left out here.
  late final DocPage _page = widget.document.pages[widget.index].copyWith(
    quarterTurns: 0,
  );

  void _pick(Signature signature) => setState(
    () => _stamp = Stamp(
      strokes: signature.strokes,
      colorValue: signature.colorValue,
      center: _stamp?.center ?? (x: 0.6, y: 0.82),
      width: _stamp?.width ?? 0.42,
    ),
  );

  Future<void> _draw() async {
    final signature = await context.push<Signature>(const NewSignaturePage());
    if (signature != null && mounted) _pick(signature);
  }

  void _save(List<Stamp> stamps) {
    final original = widget.document.pages[widget.index];
    context.documents.update(
      widget.document.copyWith(
        pages: [
          for (final (i, page) in widget.document.pages.indexed)
            i == widget.index ? original.copyWith(stamps: stamps) : page,
        ],
        tags: stamps.isEmpty || widget.document.tags.contains('signed')
            ? null
            : [...widget.document.tags, 'signed'],
      ),
    );
    context
      ..pop<void>()
      ..toast(stamps.isEmpty ? 'Signatures removed' : 'Page signed');
  }

  @override
  Widget build(BuildContext context) {
    final signatures = context.watch<CollectionCubit<Signature>>().items;
    final stamp = _stamp;
    return Scaffold(
      appBar: AppBar(
        title: Text('Sign page ${widget.index + 1}'),
        actions: [
          if (_page.stamps.isNotEmpty)
            TextButton(
              onPressed: () => _save(const []),
              child: const Text('Remove old'),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Center(
                child: AspectRatio(
                  aspectRatio: PaperView.aspect,
                  child: _Canvas(
                    page: _page,
                    kind: widget.document.kind,
                    stamp: stamp,
                    onChanged: (value) => setState(() => _stamp = value),
                  ),
                ),
              ),
            ),
          ),
          if (stamp == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Choose a signature to place it.',
                style: context.text.bodyMedium,
              ),
            )
          else
            Row(
              children: [
                const SizedBox(width: 20),
                const Icon(Icons.photo_size_select_small_rounded, size: 20),
                Expanded(
                  child: Slider(
                    value: stamp.width,
                    min: 0.15,
                    max: 0.9,
                    onChanged: (width) =>
                        setState(() => _stamp = stamp.copyWith(width: width)),
                  ),
                ),
              ],
            ),
          SizedBox(
            height: 74,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final signature in signatures)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Material(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: context.colors.outlineVariant),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _pick(signature),
                        child: Semantics(
                          label: signature.name,
                          button: true,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: SignatureView(
                              strokes: signature.strokes,
                              color: Color(signature.colorValue),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: _draw,
                  icon: const Icon(Icons.draw_outlined),
                  label: const Text('Draw new'),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        child: FilledButton(
          onPressed: stamp == null
              ? null
              : () => _save([..._page.stamps, stamp]),
          child: const Text('Sign page'),
        ),
      ),
    );
  }
}

class _Canvas extends StatelessWidget {
  const _Canvas({
    required this.page,
    required this.kind,
    required this.stamp,
    required this.onChanged,
  });

  final DocPage page;
  final DocumentKind kind;
  final Stamp? stamp;
  final ValueChanged<Stamp> onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest;
      final stamp = this.stamp;
      return Stack(
        children: [
          PaperView(page: page, kind: kind),
          if (stamp != null)
            Positioned.fromRect(
              rect: stampRect(stamp.center, stamp.width, size),
              child: GestureDetector(
                onPanUpdate: (details) => onChanged(
                  stamp.copyWith(
                    center: (
                      x: stamp.center.x + details.delta.dx / size.width,
                      y: stamp.center.y + details.delta.dy / size.height,
                    ),
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: context.colors.tertiary,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: SignatureView(
                    strokes: stamp.strokes,
                    color: Color(stamp.colorValue),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
