import 'package:coinwise/core/core.dart';

/// Onboarding scene: a spending ring with floating category cards.
class RingArtwork extends StatelessWidget {
  const RingArtwork({super.key});

  static const _slices = [
    ChartPoint('Housing', 42, color: Color(0xFFFFFFFF)),
    ChartPoint('Groceries', 21, color: Color(0xFFBDF0DE)),
    ChartPoint('Dining', 15, color: Color(0xFFF2B46A)),
    ChartPoint('Leisure', 12, color: Color(0xFF6FD8B8)),
    ChartPoint('Transport', 10, color: Color(0xFF0A5C47)),
  ];

  @override
  Widget build(BuildContext context) => _Stage(
    child: Stack(
      alignment: Alignment.center,
      children: [
        DonutChart(
          size: 236,
          thickness: 30,
          points: _slices,
          center: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Spent',
                style: context.text.bodyMedium?.copyWith(color: Colors.white),
              ),
              Text(
                r'$1,284',
                style: context.text.headlineLarge?.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const Align(
          alignment: Alignment(-0.8, -0.9),
          child: _FloatingCard(
            icon: Icons.shopping_basket_outlined,
            tone: Color(0xFF27AE60),
            title: 'Greenleaf Market',
            value: r'-$58.40',
          ),
        ),
        const Align(
          alignment: Alignment(0.85, 0.9),
          child: _FloatingCard(
            icon: Icons.work_outline_rounded,
            tone: Color(0xFF0F9D77),
            title: 'Payroll',
            value: r'+$2,060.00',
          ),
        ),
      ],
    ),
  );
}

/// Onboarding scene: three budgets in different states.
class BudgetArtwork extends StatelessWidget {
  const BudgetArtwork({super.key});

  @override
  Widget build(BuildContext context) => const _Stage(
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 14,
        children: [
          _BudgetRow('Groceries', 0.62, Color(0xFF27AE60), r'$167 left'),
          _BudgetRow('Dining', 0.88, Color(0xFFF2994A), r'$21 left'),
          _BudgetRow('Transport', 0.34, Color(0xFF9B51E0), r'$86 left'),
        ],
      ),
    ),
  );
}

/// Sign-in header: the ring motif at reduced height.
class CoinwiseAuthArtwork extends StatelessWidget {
  const CoinwiseAuthArtwork({super.key});

  @override
  Widget build(BuildContext context) => const _Stage(
    child: Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.center,
          child: DonutChart(
            size: 124,
            thickness: 17,
            points: RingArtwork._slices,
            center: Icon(Icons.savings_outlined, color: Colors.white, size: 38),
          ),
        ),
      ],
    ),
  );
}

class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF17B389), Color(0xFF0B7A5C)],
          ),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 340,
              height: constraints.maxHeight < 200 ? 168 : 400,
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

class _FloatingCard extends StatelessWidget {
  const _FloatingCard({
    required this.icon,
    required this.tone,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final Color tone;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33003D2C),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Icon(icon, color: tone, size: 22),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.text.labelMedium?.copyWith(
                  color: const Color(0xFF5C6B66),
                ),
              ),
              Text(
                value,
                style: context.text.titleSmall?.copyWith(
                  color: const Color(0xFF14231E),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow(this.name, this.ratio, this.tone, this.left);

  final String name;
  final double ratio;
  final Color tone;
  final String left;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        spacing: 12,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: context.text.titleSmall?.copyWith(
                    color: const Color(0xFF14231E),
                  ),
                ),
              ),
              Text(
                left,
                style: context.text.labelMedium?.copyWith(
                  color: const Color(0xFF5C6B66),
                ),
              ),
            ],
          ),
          LinearProgressIndicator(
            value: ratio,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            color: tone,
            backgroundColor: tone.withValues(alpha: 0.16),
          ),
        ],
      ),
    ),
  );
}
