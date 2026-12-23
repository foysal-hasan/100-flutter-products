import 'package:mindbranch/core/core.dart';

import '../../domain/mind_map.dart';
import '../map_context.dart';

class MarkerPicker extends StatelessWidget {
  const MarkerPicker({
    super.key,
    required this.selected,
    required this.color,
    required this.onSelected,
  });

  final Marker selected;
  final Color color;
  final ValueChanged<Marker> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final marker in Marker.values)
        ChoiceChip(
          selected: marker == selected,
          selectedColor: color,
          avatar: markerIcons[marker] == null
              ? null
              : Icon(
                  markerIcons[marker],
                  size: 17,
                  color: marker == selected ? Colors.white : color,
                ),
          label: Text(
            marker.label,
            style: TextStyle(
              color: marker == selected
                  ? Colors.white
                  : context.colors.onSurface,
            ),
          ),
          onSelected: (_) => onSelected(marker),
        ),
    ],
  );
}
