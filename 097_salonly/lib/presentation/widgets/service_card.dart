import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/insights.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/service_page.dart';
import 'petal_art.dart';

/// Menu row with artwork, length, price and a save button.
class ServiceRow extends StatelessWidget {
  const ServiceRow(this.service, {super.key, this.onTap, this.showSave = true});

  final SalonService service;
  final VoidCallback? onTap;
  final bool showSave;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap:
        onTap ?? () => context.push<void>(ServicePage(serviceId: service.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        spacing: 14,
        children: [
          SizedBox.square(
            dimension: 76,
            child: PetalArt.service(service, radius: 18),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(
                  service.name,
                  style: context.text.titleLarge?.copyWith(fontSize: 18),
                ),
                Text(
                  service.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                Text(
                  '${money(service.cents)}  ·  ${duration(service.minutes)}',
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ],
            ),
          ),
          if (showSave) SaveButton(service.id),
        ],
      ),
    ),
  );
}

class SaveButton extends StatelessWidget {
  const SaveButton(this.serviceId, {super.key, this.color});

  final String serviceId;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final saved = context.select(
      (PrefsCubit c) => c.state.favourites.contains(serviceId),
    );
    return IconButton(
      tooltip: saved ? 'Remove from saved' : 'Save',
      onPressed: () => context.read<PrefsCubit>().toggleFavourite(serviceId),
      icon: Icon(
        saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: color ?? (saved ? context.colors.primary : null),
      ),
    );
  }
}
