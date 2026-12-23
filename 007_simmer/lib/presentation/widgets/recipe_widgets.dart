import 'package:simmer/core/core.dart';

import '../../domain/recipe.dart';
import '../actions.dart';
import '../formatting.dart';
import '../pages/recipe_page.dart';
import 'food_art.dart';

class RecipeArt extends StatelessWidget {
  const RecipeArt(
    this.recipe, {
    super.key,
    this.radius = 0,
    this.scale = 0.82,
    this.alignment = Alignment.center,
    this.child,
  });

  final Recipe recipe;
  final double radius;
  final double scale;
  final Alignment alignment;
  final Widget? child;

  @override
  Widget build(BuildContext context) => FoodArt(
    recipe.art,
    color: Color(recipe.color),
    radius: radius,
    scale: scale,
    alignment: alignment,
    child: child,
  );
}

class FavouriteButton extends StatelessWidget {
  const FavouriteButton(this.recipe, {super.key});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: recipe.favourite ? 'Remove from saved' : 'Save recipe',
    color: context.colors.primary,
    onPressed: () => context.toggleFavourite(recipe),
    icon: Icon(
      recipe.favourite
          ? Icons.bookmark_rounded
          : Icons.bookmark_outline_rounded,
    ),
  );
}

/// List row with an optional [caption] in place of time and difficulty.
class RecipeRow extends StatelessWidget {
  const RecipeRow(
    this.recipe, {
    super.key,
    this.caption,
    this.captionColor,
    this.onTap,
    this.trailing,
  });

  final Recipe recipe;
  final String? caption;
  final Color? captionColor;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: AppCard(
      padding: const EdgeInsets.all(10),
      onTap: onTap ?? () => context.push<void>(RecipePage(id: recipe.id)),
      child: Row(
        spacing: Gap.md,
        children: [
          SizedBox.square(dimension: 78, child: RecipeArt(recipe, radius: 18)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(
                  recipe.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                Text(
                  caption ??
                      '${durationLabel(recipe.minutes)}  ·  '
                          '${recipe.difficulty}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: captionColor ?? context.colors.onSurfaceVariant,
                  ),
                ),
                if (recipe.isMine && caption == null)
                  Text(
                    'By you',
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.tertiary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          trailing ?? FavouriteButton(recipe),
        ],
      ),
    ),
  );
}

class RecipeTile extends StatelessWidget {
  const RecipeTile(this.recipe, {super.key, this.width = 148});

  final Recipe recipe;
  final double width;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(RecipePage(id: recipe.id)),
    borderRadius: BorderRadius.circular(24),
    child: SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: RecipeArt(recipe, radius: 24)),
          const SizedBox(height: Gap.sm),
          Text(
            recipe.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
          Text(
            durationLabel(recipe.minutes),
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}
