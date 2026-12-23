import 'package:mindbranch/core/core.dart';

import '../../domain/library.dart';
import '../../domain/mind_map.dart';
import '../map_context.dart';

/// Sheet for choosing one of the user's maps. Null means dismissed.
Future<String?> pickMap(BuildContext context, {String? exclude}) =>
    context.sheet<String>(
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Choose a map', style: context.text.titleLarge),
          const SizedBox(height: 8),
          for (final MindMap map in browseMaps(context.watchMaps()))
            if (map.id != exclude)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.hub_outlined),
                title: Text(map.title),
                subtitle: Text(countLabel(map.nodes.length, 'idea')),
                onTap: () => context.pop(map.id),
              ),
        ],
      ),
    );
