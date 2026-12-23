import 'package:trailmark/core/core.dart';

import '../../domain/hike.dart';
import '../../domain/trail.dart';
import '../cubits/settings_cubit.dart';
import '../pages/hike_page.dart';
import 'bits.dart';
import 'landscape.dart';
import 'trail_card.dart';

class HikeRow extends StatelessWidget {
  const HikeRow({super.key, required this.hike});

  final Hike hike;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final trail = context.watch<CollectionCubit<Trail>>().byId(hike.trailId);
    return RowTile(
      leading: SizedBox(
        width: 56,
        height: 50,
        child: trail == null
            ? const IconBadge(Icons.hiking_rounded)
            : Landscape(trail, radius: 14),
      ),
      title: hike.trailName,
      subtitle: '${Fmt.weekday(hike.date)}, ${hours(hike.minutes)}',
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(settings.distance(hike.km), style: context.text.titleMedium),
          Text(
            hike.finished ? '${settings.height(hike.gain)} up' : 'Cut short',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      onTap: () => context.push<void>(HikePage(hikeId: hike.id)),
    );
  }
}
