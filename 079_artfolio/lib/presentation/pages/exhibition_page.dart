import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../widgets/room_view.dart';
import 'artwork_page.dart';
import 'exhibition_form_page.dart';

/// Walk along the wall: a title panel, then each work in hanging order.
class ExhibitionPage extends StatefulWidget {
  const ExhibitionPage({super.key, required this.id});

  final String id;

  @override
  State<ExhibitionPage> createState() => _ExhibitionPageState();
}

class _ExhibitionPageState extends State<ExhibitionPage> {
  final _controller = PageController(viewportFraction: 0.84);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _walk(int by) => _controller.animateToPage(
    _index + by,
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeInOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final gallery = context.watchGallery();
    final show = gallery.exhibition(widget.id);
    if (show == null) return Scaffold(appBar: AppBar());
    final works = gallery.resolve(show.artworkIds);
    final wall = Color(show.wall);
    final ink = wall.computeLuminance() > 0.4
        ? const Color(0xFF1C1C1E)
        : Colors.white;
    final isLocked =
        show.phaseAt(DateTime.now()) == ShowPhase.upcoming &&
        show.curatorId != meId;
    return Scaffold(
      backgroundColor: wall,
      appBar: AppBar(
        backgroundColor: wall,
        foregroundColor: ink,
        actions: [
          if (show.curatorId == meId)
            IconButton(
              tooltip: 'Edit show',
              onPressed: () =>
                  context.push<void>(ExhibitionFormPage(exhibition: show)),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (i) => setState(() => _index = i),
              children: [
                _TitlePanel(gallery: gallery, show: show, ink: ink),
                if (!isLocked)
                  for (final (i, work) in works.indexed)
                    _HungWork(
                      gallery: gallery,
                      work: work,
                      number: i + 1,
                      ink: ink,
                    ),
              ],
            ),
          ),
          Container(height: 6, color: Color.lerp(wall, Colors.black, 0.35)),
          Container(
            color: const Color(0xFFB99B78),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 64,
                child: IconTheme.merge(
                  data: const IconThemeData(color: Color(0xFF2A2018)),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Step back',
                        disabledColor: const Color(0x552A2018),
                        color: const Color(0xFF2A2018),
                        onPressed: _index > 0 ? () => _walk(-1) : null,
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      Expanded(
                        child: Text(
                          isLocked
                              ? 'Opens ${Fmt.weekday(show.opensAt)}'
                              : _index == 0
                              ? 'Walk in'
                              : '$_index of ${works.length}',
                          textAlign: TextAlign.center,
                          style: context.text.titleMedium?.copyWith(
                            color: const Color(0xFF2A2018),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next work',
                        color: const Color(0xFF2A2018),
                        disabledColor: const Color(0x552A2018),
                        onPressed: !isLocked && _index < works.length
                            ? () => _walk(1)
                            : null,
                        icon: const Icon(Icons.arrow_forward_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TitlePanel extends StatelessWidget {
  const _TitlePanel({
    required this.gallery,
    required this.show,
    required this.ink,
  });

  final Gallery gallery;
  final Exhibition show;
  final Color ink;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            show.title,
            style: context.text.displayMedium?.copyWith(
              color: ink,
              height: 1.02,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            show.statement,
            style: context.text.titleMedium?.copyWith(
              color: ink,
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Curated by ${gallery.artistName(show.curatorId)}\n'
            '${Fmt.dayMonth(show.opensAt)} to ${Fmt.date(show.closesAt)}',
            style: context.text.bodyLarge?.copyWith(
              color: ink.withValues(alpha: 0.8),
              height: 1.5,
            ),
          ),
        ],
      ),
    ),
  );
}

class _HungWork extends StatelessWidget {
  const _HungWork({
    required this.gallery,
    required this.work,
    required this.number,
    required this.ink,
  });

  final Gallery gallery;
  final Artwork work;
  final int number;
  final Color ink;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: const Alignment(0, -0.3),
        radius: 0.95,
        colors: [
          Colors.white.withValues(alpha: 0.2),
          Colors.white.withValues(alpha: 0),
        ],
      ),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: GestureDetector(
              onTap: () => context.push<void>(ArtworkPage(id: work.id)),
              child: FramedArt(
                recipe: work.recipe,
                frame: number.isOdd ? PrintFrame.white : PrintFrame.black,
              ),
            ),
          ),
        ),
        const SizedBox(height: 26),
        Text(
          work.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleMedium?.copyWith(color: ink),
        ),
        Text(
          gallery.artistName(work.artistId),
          style: context.text.bodyMedium?.copyWith(
            color: ink.withValues(alpha: 0.75),
          ),
        ),
        const SizedBox(height: 24),
      ],
    ),
  );
}
