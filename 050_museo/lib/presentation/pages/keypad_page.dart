import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../cubits/audio_cubit.dart';
import '../guide_context.dart';
import '../widgets/painting.dart';
import 'listen_page.dart';

/// Finds a work by the three-digit number on its wall label.
class KeypadPage extends StatefulWidget {
  const KeypadPage({super.key});

  @override
  State<KeypadPage> createState() => _KeypadPageState();
}

class _KeypadPageState extends State<KeypadPage> {
  static const _length = 3;
  static const _delete = '<';

  String _input = '';

  void _press(String key) => setState(() {
    if (key == _delete) {
      if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
    } else {
      _input = _input.length == _length ? key : '$_input$key';
    }
  });

  void _play(Artwork work) {
    final audio = context.read<AudioCubit>();
    if (audio.state.artwork?.id != work.id || !audio.state.playing) {
      audio.toggle(work);
    }
    context.push<void>(ListenPage(artwork: work));
  }

  @override
  Widget build(BuildContext context) {
    final complete = _input.length == _length;
    final work = !complete
        ? null
        : context
              .watch<CollectionCubit<Artwork>>()
              .items
              .where((a) => '${a.stop}' == _input)
              .firstOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Wall number')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 12,
                children: [
                  for (var i = 0; i < _length; i++)
                    Container(
                      width: 60,
                      height: 74,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: context.colors.surfaceContainerLowest,
                        border: Border.all(
                          width: i == _input.length ? 2 : 1,
                          color: i == _input.length
                              ? context.colors.primary
                              : context.colors.outlineVariant,
                        ),
                      ),
                      child: Text(
                        i < _input.length ? _input[i] : '',
                        style: context.text.displaySmall,
                      ),
                    ),
                ],
              ),
              Expanded(
                child: Center(
                  child: work == null
                      ? Text(
                          complete
                              ? 'No work has number $_input'
                              : 'Type the number beside the work',
                          style: context.text.bodyLarge?.copyWith(
                            color: complete
                                ? context.colors.error
                                : context.colors.onSurfaceVariant,
                          ),
                        )
                      : _Match(work: work, onPlay: () => _play(work)),
                ),
              ),
              for (final row in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
                ['', '0', _delete],
              ])
                Row(
                  children: [
                    for (final key in row)
                      Expanded(
                        child: key.isEmpty
                            ? const SizedBox(height: 62)
                            : _Key(label: key, onTap: () => _press(key)),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  _Key({required this.label, required this.onTap})
    : super(key: ValueKey('key_$label'));

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(4),
    child: Material(
      color: context.colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: context.colors.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 54,
          child: Center(
            child: label == '<'
                ? const Icon(
                    Icons.backspace_outlined,
                    semanticLabel: 'Delete digit',
                  )
                : Text(label, style: context.text.headlineSmall),
          ),
        ),
      ),
    ),
  );
}

class _Match extends StatelessWidget {
  const _Match({required this.work, required this.onPlay});

  final Artwork work;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    onTap: onPlay,
    child: Row(
      children: [
        SizedBox(width: 72, height: 84, child: Painting(work)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                work.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleLarge?.copyWith(fontSize: 18),
              ),
              Text(
                '${work.artist}, ${context.roomName(work.roomId)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton.filled(
          tooltip: 'Listen',
          onPressed: onPlay,
          icon: const Icon(Icons.play_arrow_rounded),
        ),
      ],
    ),
  );
}
