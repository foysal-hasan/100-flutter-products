import 'package:meetcircle/core/core.dart';

import '../../domain/discovery.dart';
import '../../domain/meetup.dart';
import '../widgets/city_painter.dart';
import '../widgets/cover_art.dart';
import '../widgets/event_tile.dart';
import '../widgets/events_view.dart';
import '../widgets/lookups.dart';

/// Events of the current filter on a drawn city map.
class MapPage extends StatefulWidget {
  const MapPage({super.key, required this.filter});

  final EventFilter filter;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final _cards = PageController(viewportFraction: 0.9);
  int _index = 0;

  @override
  void dispose() {
    _cards.dispose();
    super.dispose();
  }

  void _select(int index) {
    setState(() => _index = index);
    _cards.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHidden = context.watchHidden();
    final home = context.watchHome();
    return Scaffold(
      appBar: AppBar(title: const Text('Map')),
      body: EventsView(
        builder: (context, all) {
          final events = discover(
            all,
            widget.filter,
            now: DateTime.now(),
            home: home,
            isHidden: isHidden,
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final size = constraints.biggest;
                  return InteractiveViewer(
                    maxScale: 3,
                    child: CustomPaint(
                      painter: CityPainter(
                        home: home,
                        homeColor: context.colors.tertiary,
                        isDark: Theme.of(context).brightness == Brightness.dark,
                      ),
                      child: Stack(
                        children: [
                          // The selected pin is painted last, on top.
                          for (final (i, event) in [
                            for (final (i, e) in events.indexed)
                              if (i != _index) (i, e),
                            if (events.elementAtOrNull(_index)
                                case final selected?)
                              (_index, selected),
                          ])
                            _Pin(
                              event: event,
                              position: CityPainter.toPixels(
                                event.place.x,
                                event.place.y,
                                size,
                              ),
                              isSelected: i == _index,
                              onTap: () => _select(i),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              if (events.isEmpty)
                const Center(
                  child: AppCard(child: Text('No events match your filters')),
                )
              else
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                    child: SizedBox(
                      height: 136,
                      child: PageView(
                        controller: _cards,
                        onPageChanged: (i) => setState(() => _index = i),
                        children: [
                          for (final event in events)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: EventTile(event),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({
    required this.event,
    required this.position,
    required this.isSelected,
    required this.onTap,
  });

  final Meetup event;
  final Offset position;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = isSelected ? 54.0 : 40.0;
    return Positioned(
      left: position.dx - size / 2,
      top: position.dy - size / 2,
      child: Semantics(
        button: true,
        label: event.title,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: event.category.color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              event.category.icon,
              size: size * 0.5,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
