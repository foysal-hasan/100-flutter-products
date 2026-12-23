import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';

class StudioState extends Equatable {
  const StudioState({
    required this.recipe,
    this.past = const [],
    this.future = const [],
    this.editing,
    this.parentId,
    this.challengeId,
  });

  final ArtRecipe recipe;
  final List<ArtRecipe> past;
  final List<ArtRecipe> future;

  /// The user's own work being changed, if any.
  final Artwork? editing;

  /// The work being remixed, if any.
  final String? parentId;
  final String? challengeId;

  bool get canUndo => past.isNotEmpty;
  bool get canRedo => future.isNotEmpty;

  @override
  List<Object?> get props => [
    recipe,
    past,
    future,
    editing,
    parentId,
    challengeId,
  ];
}

/// The canvas on the easel, with up to [historyLimit] undo steps.
class StudioCubit extends Cubit<StudioState> {
  StudioCubit()
    : super(
        const StudioState(
          recipe: ArtRecipe(
            style: ArtStyle.petals,
            seed: 4208,
            hue: 18,
            contrast: 0.15,
          ),
        ),
      );

  static const historyLimit = 50;

  /// Changes the recipe as one undoable step. Ignores a no-op.
  void apply(ArtRecipe recipe) {
    if (recipe == (_before ?? state.recipe)) {
      if (_before != null) _show(recipe);
      _before = null;
      return;
    }
    final past = [...state.past, _before ?? state.recipe];
    _before = null;
    emit(
      _next(
        recipe,
        past.length > historyLimit
            ? past.sublist(past.length - historyLimit)
            : past,
        const [],
      ),
    );
  }

  ArtRecipe? _before;

  /// Shows a recipe while a slider moves. The next [apply] records one step.
  void preview(ArtRecipe recipe) {
    _before ??= state.recipe;
    _show(recipe);
  }

  void _show(ArtRecipe recipe) => emit(_next(recipe, state.past, state.future));

  void undo() {
    if (!state.canUndo) return;
    emit(
      _next(state.past.last, state.past.sublist(0, state.past.length - 1), [
        state.recipe,
        ...state.future,
      ]),
    );
  }

  void redo() {
    if (!state.canRedo) return;
    emit(
      _next(state.future.first, [
        ...state.past,
        state.recipe,
      ], state.future.sublist(1)),
    );
  }

  void edit(Artwork work) => emit(
    StudioState(
      recipe: work.recipe,
      editing: work,
      parentId: work.parentId,
      challengeId: work.challengeId,
    ),
  );

  void remix(Artwork work) =>
      emit(StudioState(recipe: work.recipe, parentId: work.id));

  void enter(Challenge challenge) =>
      emit(StudioState(recipe: state.recipe, challengeId: challenge.id));

  /// Drops the link to a work or challenge but keeps the canvas.
  void detach() => emit(StudioState(recipe: state.recipe));

  StudioState _next(
    ArtRecipe recipe,
    List<ArtRecipe> past,
    List<ArtRecipe> future,
  ) => StudioState(
    recipe: recipe,
    past: past,
    future: future,
    editing: state.editing,
    parentId: state.parentId,
    challengeId: state.challengeId,
  );
}
