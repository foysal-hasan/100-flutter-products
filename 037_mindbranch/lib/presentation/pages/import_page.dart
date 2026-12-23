import 'package:mindbranch/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/mind_map.dart';
import '../../domain/outline.dart';
import '../cubits/prefs_cubit.dart';
import '../map_context.dart';
import '../widgets/link_painter.dart';
import 'editor_page.dart';

/// Builds a map from an indented or Markdown list with a live preview.
class ImportPage extends StatefulWidget {
  const ImportPage({super.key, this.folderId = ''});

  final String folderId;

  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  final _text = TextEditingController();
  MindMap? _map;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _parse() => setState(
    () => _map = parseOutline(
      _text.text,
      layout: context.read<PrefsCubit>().state.layout,
    ),
  );

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted || data?.text == null) return;
    _text.text = data!.text!;
    _parse();
  }

  void _create(MindMap map) {
    context.mapsCubit.add(map.copyWith(folderId: widget.folderId));
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => EditorPage(mapId: map.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final map = _map;
    return Scaffold(
      appBar: AppBar(
        title: const Text('From an outline'),
        actions: [
          TextButton(onPressed: _paste, child: const Text('Paste')),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: map == null ? null : () => _create(map),
          child: Text(
            map == null
                ? 'Create map'
                : 'Create map with ${countLabel(map.nodes.length, 'idea')}',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            'The first line is the central idea. Indent to add branches, use '
            '[ ] for tasks and > for notes.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey('outline_text'),
            controller: _text,
            minLines: 7,
            maxLines: 12,
            onChanged: (_) => _parse(),
            decoration: const InputDecoration(
              hintText:
                  'Summer workshop\n  Topics\n    Glazing\n  [ ] Book the room',
            ),
          ),
          if (map != null) ...[
            const SectionHeader('Preview'),
            Container(
              height: 240,
              decoration: BoxDecoration(
                color: context.colors.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(20),
              ),
              child: CustomPaint(
                painter: MapPreviewPainter(
                  map,
                  withText: true,
                  ink: context.text.labelLarge,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
