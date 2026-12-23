import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../../domain/story.dart';
import '../cubits/stories_cubit.dart';
import '../safety/report_page.dart';
import '../widgets/creator_tile.dart';
import '../widgets/lookups.dart';
import '../widgets/photo_view.dart';
import '../widgets/story_controls.dart';

/// Full-screen stories: tap right or left to move, hold to pause.
class StoryViewer extends StatefulWidget {
  const StoryViewer({super.key, required this.stories, this.initial = 0});

  final List<Story> stories;
  final int initial;

  @override
  State<StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends State<StoryViewer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;
  late int _story = widget.initial;
  int _frame = 0;

  /// Latest version, so likes show while watching.
  Story get _current =>
      context.read<StoriesCubit>().byId(widget.stories[_story].id) ??
      widget.stories[_story];

  /// Frames fixed at opening time, so none expires mid-view.
  late final _frames = [
    for (final story in widget.stories) story.live(DateTime.now()),
  ];

  @override
  void initState() {
    super.initState();
    _progress =
        AnimationController(vsync: this, duration: const Duration(seconds: 5))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) _next();
          })
          ..forward();
    _markSeen();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _markSeen() => context.read<StoriesCubit>().markSeen(_current);

  void _next() {
    if (_frame < _frames[_story].length - 1) {
      setState(() => _frame++);
    } else if (_story < widget.stories.length - 1) {
      setState(() {
        _story++;
        _frame = 0;
      });
      _markSeen();
    } else {
      context.pop();
      return;
    }
    _progress.forward(from: 0);
  }

  void _previous() {
    setState(() {
      if (_frame > 0) {
        _frame--;
      } else if (_story > 0) {
        _story--;
        _frame = 0;
      }
    });
    _progress.forward(from: 0);
  }

  /// Pauses while [action] shows something on top.
  Future<void> _paused(Future<void> Function() action) async {
    _progress.stop();
    await action();
    if (mounted) _progress.forward();
  }

  Future<void> _showViewers() => context.sheet<void>(
    (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Seen by ${_current.viewerIds.length}',
          style: sheet.text.titleLarge,
        ),
        for (final id in _current.viewerIds)
          if (sheet.creatorOf(id) case final creator?) CreatorTile(creator),
      ],
    ),
  );

  Future<void> _keep() async {
    final cubit = context.read<StoriesCubit>();
    final title = await showDialog<String>(
      context: context,
      builder: (_) => const HighlightDialog(),
    );
    if (title == null) return;
    await cubit.keepAsHighlight(_current, title);
    if (mounted) context.toast('Added to your profile');
  }

  @override
  Widget build(BuildContext context) {
    context.watch<StoriesCubit>();
    final story = _current;
    final frame = _frames[_story][_frame];
    final isMine = story.authorId == me;
    final name = context.nameOf(story.authorId);
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTapUp: (details) =>
            details.localPosition.dx < MediaQuery.sizeOf(context).width / 3
            ? _previous()
            : _next(),
        onLongPressStart: (_) => _progress.stop(),
        onLongPressEnd: (_) => _progress.forward(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PhotoView(frame.photo, label: frame.text),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, 0.22, 0.65, 1],
                  colors: [
                    Colors.black54,
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black87,
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProgressBars(
                      animation: _progress,
                      count: _frames[_story].length,
                      current: _frame,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Avatar(name, size: 38),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                story.isHighlight ? story.highlight : name,
                                style: context.text.titleMedium?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                Fmt.ago(frame.at),
                                style: context.text.bodySmall?.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close story',
                          color: Colors.white,
                          onPressed: context.pop<void>,
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(right: 24),
                      child: Text(
                        frame.text,
                        style: context.text.headlineMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (isMine && !story.isHighlight) ...[
                          StoryAction(
                            icon: Icons.visibility_outlined,
                            label: '${story.viewerIds.length} viewers',
                            onTap: () => _paused(_showViewers),
                          ),
                          StoryAction(
                            icon: Icons.push_pin_outlined,
                            label: 'Highlight',
                            onTap: () => _paused(_keep),
                          ),
                        ],
                        if (isMine)
                          StoryAction(
                            icon: Icons.delete_outline_rounded,
                            label: 'Delete',
                            onTap: () {
                              context.read<StoriesCubit>().remove(story.id);
                              context.pop();
                            },
                          )
                        else ...[
                          StoryAction(
                            icon: story.isLiked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            label: story.isLiked ? 'Liked' : 'Like',
                            onTap: () =>
                                context.read<StoriesCubit>().toggleLike(story),
                          ),
                          StoryAction(
                            icon: Icons.flag_outlined,
                            label: 'Report',
                            onTap: () => _paused(
                              () => context.push<void>(
                                ReportPage(
                                  targetId: story.id,
                                  targetName: 'Story by $name',
                                  quote: frame.text,
                                  blockId: story.authorId,
                                  blockName: name,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
