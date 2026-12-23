import 'package:pollster/core/core.dart';

import '../../domain/ballot.dart';

/// Editable, reorderable list of answers. Owns none of the [controllers] but
/// disposes the ones it removes.
class AnswerFields extends StatelessWidget {
  const AnswerFields({
    super.key,
    required this.controllers,
    required this.onChanged,
    this.error,
  });

  final List<TextEditingController> controllers;
  final VoidCallback onChanged;
  final String? error;

  void _remove(int index) {
    final removed = controllers.removeAt(index);
    onChanged();
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ReorderableListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        onReorderItem: (from, to) {
          final moved = controllers.removeAt(from);
          controllers.insert(to, moved);
          onChanged();
        },
        children: [
          for (final (i, controller) in controllers.indexed)
            Padding(
              key: ObjectKey(controller),
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => onChanged(),
                      decoration: InputDecoration(
                        hintText: 'Answer ${i + 1}',
                        suffixIcon: controllers.length > 2
                            ? IconButton(
                                tooltip: 'Remove answer',
                                onPressed: () => _remove(i),
                                icon: const Icon(Icons.close_rounded, size: 18),
                              )
                            : null,
                      ),
                    ),
                  ),
                  ReorderableDragStartListener(
                    index: i,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Icon(
                        Icons.drag_indicator_rounded,
                        color: context.colors.onSurfaceVariant,
                        semanticLabel: 'Reorder answer ${i + 1}',
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      if (error != null)
        Text(
          error!,
          style: context.text.bodyMedium?.copyWith(color: context.colors.error),
        ),
      if (controllers.length < maxOptions)
        TextButton.icon(
          onPressed: () {
            controllers.add(TextEditingController());
            onChanged();
          },
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add answer'),
        ),
    ],
  );
}
