import 'package:snapgrid/core/core.dart';

import '../../domain/photo.dart';
import 'photo_view.dart';

/// Named looks previewed on the current photo.
class LookPresets extends StatelessWidget {
  const LookPresets({super.key, required this.photo, required this.onChanged});

  final Photo photo;
  final ValueChanged<Look> onChanged;

  @override
  Widget build(BuildContext context) => ListView.separated(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.all(16),
    itemCount: Look.presets.length,
    separatorBuilder: (_, _) => const SizedBox(width: 10),
    itemBuilder: (context, i) {
      final (name, look) = Look.presets[i];
      final selected = photo.look == look;
      return GestureDetector(
        onTap: () => onChanged(look),
        child: SizedBox(
          width: 104,
          child: Column(
            children: [
              Expanded(
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      width: 3,
                      color: selected
                          ? context.colors.primary
                          : Colors.transparent,
                    ),
                  ),
                  child: PhotoView(photo.withLook(look), label: '$name look'),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name,
                style: context.text.labelLarge?.copyWith(
                  color: selected ? context.colors.primary : null,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class LookSliders extends StatelessWidget {
  const LookSliders({super.key, required this.look, required this.onChanged});

  final Look look;
  final ValueChanged<Look> onChanged;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
    children: [
      for (final (label, value, min, apply)
          in <(String, double, double, Look Function(double))>[
            ('Exposure', look.exposure, -1, (v) => look.copyWith(exposure: v)),
            ('Contrast', look.contrast, -1, (v) => look.copyWith(contrast: v)),
            (
              'Saturation',
              look.saturation,
              -1,
              (v) => look.copyWith(saturation: v),
            ),
            ('Warmth', look.warmth, -1, (v) => look.copyWith(warmth: v)),
            ('Vignette', look.vignette, 0, (v) => look.copyWith(vignette: v)),
          ])
        Row(
          children: [
            SizedBox(
              width: 82,
              child: Text(label, style: context.text.bodyMedium),
            ),
            Expanded(
              child: Slider(
                value: value,
                min: min,
                label: label,
                onChanged: (v) => onChanged(apply((v * 100).round() / 100)),
              ),
            ),
            SizedBox(
              width: 38,
              child: Text(
                '${(value * 100).round()}',
                textAlign: TextAlign.end,
                style: context.text.labelMedium,
              ),
            ),
          ],
        ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: look == const Look()
              ? null
              : () => onChanged(const Look()),
          child: const Text('Reset'),
        ),
      ),
    ],
  );
}
