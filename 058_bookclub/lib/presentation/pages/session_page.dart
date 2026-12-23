import 'dart:async';

import 'package:bookclub/core/core.dart';

import '../room_scope.dart';
import '../widgets/book_cover.dart';
import '../widgets/log_page_sheet.dart';
import '../widgets/note_sheet.dart';

/// Distraction-free timer for one sitting.
class SessionPage extends StatefulWidget {
  const SessionPage({super.key, required this.bookId});

  final String bookId;

  @override
  State<SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends State<SessionPage> {
  Timer? _ticker;

  /// Time from finished stretches; the running one is added on top, so the
  /// clock stays right while the app is in the background.
  Duration _banked = Duration.zero;
  DateTime? _startedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Duration get _elapsed => _startedAt == null
      ? _banked
      : _banked + DateTime.now().difference(_startedAt!);

  void _toggle() => setState(() {
    if (_startedAt == null) {
      _startedAt = DateTime.now();
    } else {
      _banked = _elapsed;
      _startedAt = null;
    }
  });

  Future<void> _finish() async {
    final book = context.readRoom().book(widget.bookId)!;
    if (_startedAt != null) _toggle();
    final minutes = (_banked.inSeconds / 60).ceil();
    final logged = await showLogPageSheet(context, book, minutes: minutes);
    if (logged && mounted) context.pop<void>();
  }

  Future<void> _leave() async {
    final discard =
        _elapsed.inMinutes < 1 ||
        await context.confirm(
          title: 'Stop without logging?',
          message: '${_elapsed.inMinutes} minutes are not saved.',
          action: 'Stop',
        );
    if (discard && mounted) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final room = context.watchRoom();
    final book = room.book(widget.bookId);
    if (book == null) return const Scaffold();
    final isRunning = _startedAt != null;
    return PopScope(
      canPop: _elapsed.inMinutes < 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Close',
            onPressed: _leave,
            icon: const Icon(Icons.close_rounded),
          ),
          actions: [
            TextButton.icon(
              onPressed: () => showNoteSheet(context, book: book),
              icon: const Icon(Icons.format_quote_rounded),
              label: const Text('Note'),
            ),
            const SizedBox(width: Gap.sm),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                children: [
                  BookCover(book: book, width: 150),
                  const SizedBox(height: Gap.xl),
                  Text(
                    book.title,
                    textAlign: TextAlign.center,
                    style: context.text.titleLarge,
                  ),
                  Text('From page ${room.pageOf(book.id)}'),
                  const SizedBox(height: Gap.xl),
                  Text(
                    Fmt.clock(_elapsed),
                    style: context.text.displayLarge?.copyWith(
                      fontFeatures: const [
                        FontFeature.liningFigures(),
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  Text(
                    isRunning ? 'Enjoy the quiet' : 'Paused',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 36),
                  Row(
                    spacing: Gap.md,
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _toggle,
                          icon: Icon(
                            isRunning
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                          label: Text(isRunning ? 'Pause' : 'Resume'),
                        ),
                      ),
                      Expanded(
                        child: FilledButton(
                          onPressed: _finish,
                          child: const Text('Finish'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
