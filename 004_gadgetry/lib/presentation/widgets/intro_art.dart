import 'package:gadgetry/core/core.dart';

import '../../domain/gadget.dart';
import 'device_art.dart';
import 'store_widgets.dart';

/// A miniature comparison table, used on the intro and sign-in pages.
class IntroArt extends StatelessWidget {
  const IntroArt({super.key});

  static const _rows = [
    ('Battery', '17 h', '11 h', 0),
    ('Speed', '11,800', '19,400', 1),
    ('Weight', '1.24 kg', '2.1 kg', 0),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final isTall = box.maxHeight > 260;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Expanded(
                  child: DeviceStage(
                    kind: GadgetKind.laptop,
                    color: Color(0xFF2457F5),
                  ),
                ),
                Expanded(
                  child: DeviceStage(
                    kind: GadgetKind.laptop,
                    color: Color(0xFF2B2F3A),
                  ),
                ),
              ],
            ),
          ),
          if (isTall) const SizedBox(height: Gap.lg),
          if (isTall)
            for (final (label, first, second, winner) in _rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Row(
                      spacing: 10,
                      children: [
                        for (final (i, value) in [first, second].indexed)
                          Expanded(
                            child: Row(
                              spacing: 6,
                              children: [
                                Text(
                                  value,
                                  style: context.text.titleLarge?.copyWith(
                                    color: i == winner
                                        ? goodColor(context)
                                        : null,
                                  ),
                                ),
                                if (i == winner)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: goodColor(context),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
        ],
      );
    },
  );
}
