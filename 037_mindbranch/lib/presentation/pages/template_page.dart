import 'package:mindbranch/core/core.dart';

import '../../domain/library.dart';
import '../../domain/map_layout.dart';
import '../../domain/mind_map.dart';
import '../../domain/outline.dart';
import '../cubits/prefs_cubit.dart';
import '../map_context.dart';
import '../widgets/link_painter.dart';
import 'editor_page.dart';

/// Preview of a template with a choice of name and arrangement.
class TemplatePage extends StatefulWidget {
  const TemplatePage({super.key, required this.template});

  final MapTemplate template;

  @override
  State<TemplatePage> createState() => _TemplatePageState();
}

class _TemplatePageState extends State<TemplatePage> {
  late final _title = TextEditingController(text: widget.template.title);
  late MapLayout _layout = context.read<PrefsCubit>().state.layout;
  late MindMap _map = _build();

  MindMap _build() => parseOutline(widget.template.outline, layout: _layout)!;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _use() {
    final title = _title.text.trim();
    final map = arrange(
      _map
          .replaceNode(_map.nodes.first.copyWith(text: title))
          .copyWith(title: title),
    );
    context.mapsCubit.add(map);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => EditorPage(mapId: map.id)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.template.title)),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.all(16),
      child: FilledButton(
        onPressed: _title.text.trim().isEmpty ? null : _use,
        child: const Text('Use template'),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Container(
          height: 340,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: context.colors.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(24),
          ),
          child: CustomPaint(
            painter: MapPreviewPainter(
              _map,
              withText: true,
              ink: context.text.labelLarge,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ChoiceChips<MapLayout>(
          values: MapLayout.values,
          selected: _layout,
          labelOf: (l) => l.label,
          onSelected: (l) => setState(() {
            _layout = l;
            _map = _build();
          }),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _title,
          maxLength: 40,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'Name of the new map'),
        ),
      ],
    ),
  );
}
