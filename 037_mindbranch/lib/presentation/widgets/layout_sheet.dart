import 'package:mindbranch/core/core.dart';

import '../../domain/map_layout.dart';

Future<MapLayout?> showLayoutSheet(BuildContext context, MapLayout current) =>
    context.sheet<MapLayout>(
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Arrange map', style: context.text.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Ideas you moved by hand are placed again. You can undo this.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          for (final layout in MapLayout.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(layoutIcons[layout]),
              title: Text(layout.label),
              subtitle: Text(layout.description),
              trailing: layout == current
                  ? Icon(Icons.check_rounded, color: context.colors.primary)
                  : null,
              onTap: () => context.pop(layout),
            ),
        ],
      ),
    );

const layoutIcons = {
  MapLayout.compact: Icons.view_agenda_outlined,
  MapLayout.balanced: Icons.hub_outlined,
  MapLayout.rightTree: Icons.account_tree_outlined,
};
