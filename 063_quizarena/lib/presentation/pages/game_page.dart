import 'dart:async';

import 'package:quizarena/core/core.dart';

import '../../domain/game_record.dart';
import '../../domain/player.dart';
import '../arena_context.dart';
import '../cubits/game_cubit.dart';
import '../cubits/game_recorder.dart';
import '../cubits/player_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/category_style.dart';
import '../widgets/game_controls.dart';
import 'result_page.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key, required this.config});

  final GameConfig config;

  @override
  Widget build(BuildContext context) => BlocProvider<GameCubit>(
    create: (_) => GameCubit(config),
    child: const _GameView(),
  );
}

class _GameView extends StatefulWidget {
  const _GameView();

  @override
  State<_GameView> createState() => _GameViewState();
}

class _GameViewState extends State<_GameView> {
  static const _autoDelay = Duration(milliseconds: 1400);

  Timer? _auto;

  GameCubit get _game => context.read<GameCubit>();

  @override
  void dispose() {
    _auto?.cancel();
    super.dispose();
  }

  void _onState(GameState state) {
    if (_game.isFinished) {
      _finish();
    } else if (state.revealed &&
        context.read<PrefsCubit>().state.autoContinue) {
      _auto?.cancel();
      _auto = Timer(_autoDelay, _next);
    }
  }

  void _next() {
    _auto?.cancel();
    if (mounted && _game.state.revealed) _game.next();
  }

  void _finish() {
    _auto?.cancel();
    final record = GameRecorder.of(context).save(_game);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => ResultPage(recordId: record.id)),
    );
  }

  /// Daily challenges and duels are single attempts, so leaving ends them.
  Future<void> _quit() async {
    final mode = _game.config.mode;
    final counts = mode == GameMode.daily || mode == GameMode.duel;
    _game.isPaused = true;
    final leave = await context.confirm(
      title: 'Leave the game?',
      message: counts
          ? 'You have one attempt. Open questions count as wrong.'
          : 'This round will not be saved.',
      action: 'Leave',
    );
    if (!mounted) return;
    _game.isPaused = false;
    if (!leave) return;
    counts ? _game.forfeit() : context.pop<void>();
  }

  void _use(Lifeline lifeline) {
    if (_game.use(lifeline)) {
      context.read<PlayerCubit>().change((p) => p.use(lifeline));
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<GameCubit, GameState>(
    listenWhen: (before, after) =>
        before.index != after.index || before.revealed != after.revealed,
    listener: (_, state) => _onState(state),
    buildWhen: (_, _) => !_game.isFinished,
    builder: (context, state) {
      final config = _game.config;
      final question = _game.question;
      final explains = context.watch<PrefsCubit>().state.showExplanations;
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _quit();
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Leave game',
              onPressed: _quit,
              icon: const Icon(Icons.close_rounded),
            ),
            titleSpacing: 0,
            title: Text(
              config.isSurvival
                  ? 'Question ${state.index + 1}'
                  : '${config.label} ${state.index + 1}/${config.questions.length}',
            ),
            actions: [
              if (config.isSurvival)
                for (var i = 0; i < survivalLives; i++)
                  Icon(
                    i < state.lives
                        ? Icons.favorite_rounded
                        : Icons.favorite_outline_rounded,
                    color: badColor,
                    size: 22,
                  )
              else
                Text('${state.points}', style: context.text.titleLarge),
              const SizedBox(width: 20),
            ],
          ),
          body: Column(
            children: [
              if (!config.isSurvival)
                _ProgressSegments(
                  answers: state.answers,
                  total: config.questions.length,
                ),
              Expanded(
                child: ListView(
                  key: ValueKey(state.index),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  children: [
                    Row(
                      children: [
                        Pill(
                          question.category.label,
                          icon: question.category.icon,
                          color: readable(context, question.category.color),
                        ),
                        const SizedBox(width: 6),
                        Pill(
                          question.difficulty.label,
                          color: context.colors.onSurfaceVariant,
                        ),
                        const Spacer(),
                        CountdownRing(
                          left: state.secondsLeft,
                          total: config.secondsFor(state.index),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      question.text,
                      style: context.text.headlineSmall?.copyWith(
                        fontSize: 22,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 22),
                    for (final (i, option) in question.options.indexed)
                      if (!state.hidden.contains(i))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AnswerTile(
                            letter: String.fromCharCode(65 + i),
                            label: option,
                            status: _statusOf(i, state),
                            onTap: state.revealed
                                ? null
                                : () => _game.answer(i),
                          ),
                        ),
                    if (state.revealed) _Feedback(explains: explains),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: state.revealed
                ? FilledButton(onPressed: _next, child: const Text('Next'))
                : config.mode.allowsLifelines
                ? LifelineBar(
                    player: context.watchPlayer,
                    used: state.used,
                    onUse: _use,
                  )
                : Text(
                    'No lifelines here, so everyone plays on equal terms.',
                    textAlign: TextAlign.center,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
          ),
        ),
      );
    },
  );

  AnswerStatus _statusOf(int option, GameState state) {
    if (!state.revealed) return AnswerStatus.idle;
    if (option == _game.question.answer) return AnswerStatus.correct;
    return option == state.selected ? AnswerStatus.wrong : AnswerStatus.faded;
  }
}

/// Points or miss, with the explanation of the answer.
class _Feedback extends StatelessWidget {
  const _Feedback({required this.explains});

  final bool explains;

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameCubit>();
    final answer = game.state.answers.last;
    final text = game.question.explanation;
    final streak = game.state.streak;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(
            answer.isCorrect
                ? '+${answer.points} points${streak > 1 ? ', $streak in a row' : ''}'
                : answer.picked == null
                ? 'Time is up'
                : 'Not this time',
            style: context.text.titleMedium?.copyWith(
              color: readable(context, answer.isCorrect ? goodColor : badColor),
            ),
          ),
          if (explains && text.isNotEmpty)
            Text(text, style: context.text.bodyLarge?.copyWith(height: 1.45)),
        ],
      ),
    );
  }
}

class _ProgressSegments extends StatelessWidget {
  const _ProgressSegments({required this.answers, required this.total});

  final List<GivenAnswer> answers;
  final int total;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      spacing: 5,
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: i >= answers.length
                    ? context.colors.outlineVariant
                    : answers[i].isCorrect
                    ? goodColor
                    : badColor,
              ),
            ),
          ),
      ],
    ),
  );
}
