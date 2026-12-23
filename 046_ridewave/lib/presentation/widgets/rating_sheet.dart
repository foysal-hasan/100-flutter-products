import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/ride.dart';
import '../cubits/settings_cubit.dart';

/// Collects stars, compliments and a tip, returning the updated ride.
class RatingSheet extends StatefulWidget {
  const RatingSheet({super.key, required this.ride, required this.driver});

  final Ride ride;
  final Driver? driver;

  @override
  State<RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<RatingSheet> {
  static const _good = [
    'Smooth driving',
    'On time',
    'Great chat',
    'Spotless car',
    'Helped with bags',
  ];
  static const _bad = [
    'Unsafe driving',
    'Late pickup',
    'Wrong route',
    'Car not clean',
    'Unfriendly',
  ];

  late int _rating = widget.ride.rating == 0 ? 5 : widget.ride.rating;
  late final Set<String> _tags = {...widget.ride.compliments};
  late final List<int> _tips = {
    0,
    for (final percent in [10, 15, 20]) _share(percent),
    widget.ride.tip,
  }.toList()..sort();
  late int _tip = widget.ride.rating > 0
      ? widget.ride.tip
      : _share(context.read<SettingsCubit>().state.tipPercent);

  /// [percent] of the fare rounded to 50 cents.
  int _share(int percent) =>
      (widget.ride.fare.total * percent / 100 / 50).round() * 50;

  void _setRating(int value) => setState(() {
    if ((value >= 4) != (_rating >= 4)) _tags.clear();
    _rating = value;
  });

  @override
  Widget build(BuildContext context) {
    final name = widget.driver?.name ?? 'your driver';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Avatar(name, size: 64),
        const SizedBox(height: Gap.md),
        Text(
          'How was ${widget.driver?.firstName ?? 'your driver'}?',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          '${widget.ride.destination.name}, ${cents(widget.ride.fare.total)}',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.lg),
        RatingStars(_rating.toDouble(), size: 44, onChanged: _setRating),
        const SizedBox(height: Gap.lg),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final tag in _rating >= 4 ? _good : _bad)
              FilterChip(
                label: Text(tag),
                labelStyle: context.text.labelLarge?.copyWith(
                  color: _tags.contains(tag)
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
                selected: _tags.contains(tag),
                onSelected: (on) =>
                    setState(() => on ? _tags.add(tag) : _tags.remove(tag)),
              ),
          ],
        ),
        const SizedBox(height: Gap.xl),
        Align(
          alignment: Alignment.centerLeft,
          child: Text('Add a tip', style: context.text.titleSmall),
        ),
        const SizedBox(height: Gap.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: ChoiceChips<int>(
            values: _tips,
            selected: _tip,
            labelOf: (v) => v == 0 ? 'No tip' : cents(v),
            onSelected: (v) => setState(() => _tip = v),
          ),
        ),
        const SizedBox(height: Gap.xl),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => context.pop(
              widget.ride.copyWith(
                rating: _rating,
                tip: _tip,
                compliments: _tags.toList(),
              ),
            ),
            child: const Text('Submit rating'),
          ),
        ),
      ],
    );
  }
}
