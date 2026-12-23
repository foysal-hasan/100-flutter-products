import 'package:classmate/core/core.dart';

import '../../domain/exam.dart';

/// Editable checklist used for assignment steps and exam topics.
class TopicList extends StatefulWidget {
  const TopicList({
    super.key,
    required this.topics,
    required this.color,
    required this.addHint,
    required this.onChanged,
  });

  final List<Topic> topics;
  final Color color;
  final String addHint;
  final ValueChanged<List<Topic>> onChanged;

  @override
  State<TopicList> createState() => _TopicListState();
}

class _TopicListState extends State<TopicList> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final title = _controller.text.trim();
    if (title.isEmpty) return;
    _controller.clear();
    widget.onChanged([...widget.topics, Topic(title)]);
  }

  void _toggle(int index) => widget.onChanged([
    for (final (i, t) in widget.topics.indexed)
      i == index ? Topic(t.title, isDone: !t.isDone) : t,
  ]);

  void _remove(int index) => widget.onChanged([
    for (final (i, t) in widget.topics.indexed)
      if (i != index) t,
  ]);

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, t) in widget.topics.indexed)
          InkWell(
            onTap: () => _toggle(i),
            child: Row(
              children: [
                Checkbox(
                  value: t.isDone,
                  activeColor: widget.color,
                  onChanged: (_) => _toggle(i),
                ),
                Expanded(
                  child: Text(
                    t.title,
                    style: context.text.bodyLarge?.copyWith(
                      decoration: t.isDone ? TextDecoration.lineThrough : null,
                      color: t.isDone ? context.colors.onSurfaceVariant : null,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove ${t.title}',
                  onPressed: () => _remove(i),
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ],
            ),
          ),
        if (widget.topics.isNotEmpty) const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 4, 2),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onSubmitted: (_) => _add(),
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: widget.addHint,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              IconButton(
                tooltip: widget.addHint,
                onPressed: _add,
                icon: Icon(Icons.add_rounded, color: widget.color),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
