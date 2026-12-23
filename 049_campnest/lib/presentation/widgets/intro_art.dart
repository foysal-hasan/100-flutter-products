import 'package:campnest/core/core.dart';

import '../../domain/site.dart';
import 'bits.dart';
import 'camp_scene.dart';
import 'plot_map.dart';

class CampfireArtwork extends StatelessWidget {
  const CampfireArtwork({super.key});

  @override
  Widget build(BuildContext context) =>
      const CampScene(region: 'High Lakes', seed: 4, radius: 28);
}

class PlanArtwork extends StatelessWidget {
  const PlanArtwork({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: IgnorePointer(
        child: PlotMap(
          taken: const {2, 7, 9, 14},
          selected: const Plot(3),
          onSelected: (_) {},
        ),
      ),
    ),
  );
}

class PackArtwork extends StatelessWidget {
  const PackArtwork({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 330),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (icon, title, reason, done) in const [
                (Icons.cabin_rounded, 'Tent and pegs', 'Tent pitch', true),
                (Icons.ac_unit_rounded, 'Winter bags', '3 degrees', true),
                (Icons.pets_rounded, 'Dog lead', 'One pet booked', false),
                (Icons.bolt_rounded, 'Power bank', 'No hook-up', false),
              ])
                RowTile(
                  leading: IconBadge(icon, color: context.colors.primary),
                  title: title,
                  subtitle: reason,
                  trailing: Icon(
                    done
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_off_rounded,
                    color: done ? context.colors.tertiary : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
