import 'package:museo/core/core.dart';

import '../../domain/building.dart';
import '../../domain/museum.dart';
import '../../domain/tour.dart';
import '../guide_context.dart';
import '../widgets/audio_player.dart';
import '../widgets/bits.dart';
import '../widgets/floor_plan.dart';
import '../widgets/work_tiles.dart';
import 'exhibition_page.dart';
import 'room_route_page.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  int _floor = 0;
  String _room = 'r1';

  void _showFloor(int floor) => setState(() {
    _floor = floor;
    _room = floor == 0 ? 'r1' : 'r4';
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Floor map')),
    bottomNavigationBar: const MiniPlayer(),
    body: CollectionView<Room>(
      builder: (context, rooms) {
        final building = Building(rooms);
        final works = context.watch<CollectionCubit<Artwork>>().items;
        final stamps = passport(works, context.watchSeen());
        final room = building.room(_room);
        final show = context
            .watch<CollectionCubit<Exhibition>>()
            .items
            .where((s) => s.roomId == _room)
            .firstOrNull;
        final inside = works.where((a) => a.roomId == _room).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 0, label: Text('Ground floor')),
                ButtonSegment(value: 1, label: Text('Upper floor')),
              ],
              selected: {_floor},
              onSelectionChanged: (v) => _showFloor(v.first),
            ),
            const SizedBox(height: Gap.lg),
            FloorPlan(
              rooms: building.floor(_floor),
              selected: _room,
              badges: {
                for (final MapEntry(:key, :value) in stamps.entries)
                  key: '${value.$1} of ${value.$2} seen',
              },
              onSelected: (r) => setState(() => _room = r.id),
            ),
            const SizedBox(height: Gap.xl),
            Row(
              children: [
                Expanded(
                  child: Text(
                    room?.name ?? '',
                    style: context.text.headlineSmall,
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(64, 42),
                  ),
                  onPressed: () =>
                      context.push<void>(RoomRoutePage(toRoom: _room)),
                  icon: const Icon(Icons.near_me_outlined, size: 18),
                  label: const Text('Directions'),
                ),
              ],
            ),
            const SizedBox(height: Gap.md),
            if (show != null)
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                onTap: () =>
                    context.push<void>(ExhibitionPage(showId: show.id)),
                child: RowTile(
                  leading: const IconBadge(Icons.museum_outlined),
                  title: show.title,
                  subtitle: show.intro,
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
            const SizedBox(height: Gap.sm),
            for (final a in inside) WorkRow(a),
            if (inside.isEmpty && show == null)
              Text(switch (room?.kind) {
                RoomKind.cafe =>
                  'Soup, cake and the good chairs. Open until '
                      'half an hour before closing.',
                RoomKind.shop => 'Books, prints and indigo thread.',
                RoomKind.hall =>
                  'Tickets, cloakroom and wheelchairs to '
                      'borrow, free of charge.',
                RoomKind.reading =>
                  'Four hundred catalogues and no phone '
                      'calls.',
                RoomKind.lift => 'Room for two wheelchairs.',
                _ => 'Connects both floors.',
              }, style: context.text.bodyLarge),
          ],
        );
      },
    ),
  );
}
