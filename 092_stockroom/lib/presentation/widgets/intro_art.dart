import 'package:stockroom/core/core.dart';

/// Racking with bin labels and fill levels, for onboarding and sign-in.
class RackArt extends StatelessWidget {
  const RackArt({super.key, this.rows = 4});

  final int rows;

  static const _fills = [
    [0.9, 0.55, 0.75],
    [0.35, 0.8, 0.15],
    [0.7, 0.95, 0.5],
    [0.6, 0.25, 0.85],
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: ColoredBox(
      color: const Color(0xFF134E4A),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
        child: Column(
          children: [
            for (var row = 0; row < rows; row++) ...[
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 12,
                  children: [
                    for (var column = 0; column < 3; column++)
                      Expanded(
                        child: _Bin(
                          label:
                              '${String.fromCharCode(65 + row)}-0${column + 1}',
                          fill: _fills[row % 4][column],
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                height: 7,
                decoration: BoxDecoration(
                  color: const Color(0xFFFB923C),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _Bin extends StatelessWidget {
  const _Bin({required this.label, required this.fill});

  final String label;
  final double fill;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    heightFactor: 0.8,
    alignment: Alignment.bottomCenter,
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned.fill(
            child: ColoredBox(color: Colors.white.withValues(alpha: 0.12)),
          ),
          FractionallySizedBox(
            heightFactor: fill,
            widthFactor: 1,
            child: ColoredBox(
              color: fill < 0.3
                  ? const Color(0xFFFB923C)
                  : const Color(0xFF2DD4BF),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                label,
                style: context.text.labelSmall?.copyWith(
                  color: const Color(0xFF134E4A),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
