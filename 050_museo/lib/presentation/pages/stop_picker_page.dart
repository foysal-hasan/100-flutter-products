import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../../domain/tour.dart';
import '../widgets/work_tiles.dart';

/// Chooses the works of a tour. Returns their ids in order of selection.
class StopPicker extends StatefulWidget {
  const StopPicker({super.key, required this.selected});

  final List<String> selected;

  @override
  State<StopPicker> createState() => _StopPickerState();
}

class _StopPickerState extends State<StopPicker> {
  late final List<String> _selected = [...widget.selected];
  String _query = '';

  void _toggle(Artwork work) {
    if (!_selected.contains(work.id) && _selected.length >= Tour.maxStops) {
      return context.toast('A tour has up to ${Tour.maxStops} stops');
    }
    setState(
      () => _selected.contains(work.id)
          ? _selected.remove(work.id)
          : _selected.add(work.id),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${_selected.length} chosen')),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: () => context.pop(_selected),
          child: const Text('Use these works'),
        ),
      ),
    ),
    body: CollectionView<Artwork>(
      builder: (context, all) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          SearchField(
            hint: 'Title or artist',
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: Gap.sm),
          for (final w in filterWorks(all, query: _query))
            WorkRow(
              w,
              onTap: () => _toggle(w),
              trailing: Icon(
                _selected.contains(w.id)
                    ? Icons.check_circle_rounded
                    : Icons.add_circle_outline_rounded,
                color: _selected.contains(w.id) ? context.colors.primary : null,
              ),
            ),
        ],
      ),
    ),
  );
}
