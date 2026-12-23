import 'package:tablevine/core/core.dart';

import '../../domain/venue.dart';
import '../../domain/visit.dart';
import '../formatting.dart';
import '../pages/visit_page.dart';

/// Printed-menu style list grouped by course.
class MenuSection extends StatelessWidget {
  const MenuSection({super.key, required this.menu});

  final List<MenuHighlight> menu;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeader('From the menu'),
      Container(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
        decoration: BoxDecoration(
          border: Border.all(color: context.colors.tertiary),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, item) in menu.indexed) ...[
              if (i == 0 || menu[i - 1].course != item.course)
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 4),
                  child: Text(
                    item.course,
                    style: context.text.titleMedium?.copyWith(
                      fontFamily: BrandFont.playfairDisplay.family,
                      fontStyle: FontStyle.italic,
                      color: context.colors.primary,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Gap.md,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name, style: context.text.titleSmall),
                          Text(
                            item.detail,
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(usd(item.price), style: context.text.titleSmall),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class ReviewQuote extends StatelessWidget {
  const ReviewQuote({super.key, required this.review});

  final GuestReview review;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        RatingStars(review.stars.toDouble(), size: 15),
        Text(review.text, style: context.text.bodyLarge?.copyWith(height: 1.5)),
        Text(
          '${review.author}, ${countLabel(review.daysAgo, 'day')} ago',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

/// One of the user's own visits. Opens the diary entry.
class VisitLine extends StatelessWidget {
  const VisitLine({super.key, required this.visit});

  final Visit visit;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: AppCard(
      onTap: () => context.push<void>(VisitPage(existing: visit)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(Fmt.date(visit.at), style: context.text.titleSmall),
                if (visit.note.isNotEmpty)
                  Text(visit.note, style: context.text.bodyMedium),
              ],
            ),
          ),
          RatingStars(visit.stars.toDouble(), size: 15),
        ],
      ),
    ),
  );
}
