import 'package:calcify/core/core.dart';

import '../../domain/graph.dart';
import '../widgets/graph_view.dart';
import '../widgets/shared.dart';

const _plotColors = [
  Color(0xFFF97316),
  Color(0xFF38BDF8),
  Color(0xFF34D399),
  Color(0xFFF472B6),
  Color(0xFFA78BFA),
];

class GraphPage extends StatefulWidget {
  const GraphPage({super.key});

  @override
  State<GraphPage> createState() => _GraphPageState();
}

class _GraphPageState extends State<GraphPage> {
  GraphWindow _window = const GraphWindow();
  double? _trace;

  void _zoom(double factor) => setState(
    () => _window = GraphWindow(
      centerX: _window.centerX,
      centerY: _window.centerY,
      unit: (_window.unit * factor).clamp(0.05, 1e6),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Graph'),
      actions: [
        IconButton(
          tooltip: 'Zoom out',
          onPressed: () => _zoom(1.5),
          icon: const Icon(Icons.zoom_out_rounded),
        ),
        IconButton(
          tooltip: 'Zoom in',
          onPressed: () => _zoom(1 / 1.5),
          icon: const Icon(Icons.zoom_in_rounded),
        ),
        IconButton(
          tooltip: 'Reset view',
          onPressed: () => setState(() {
            _window = const GraphWindow();
            _trace = null;
          }),
          icon: const Icon(Icons.center_focus_strong_outlined),
        ),
        const SizedBox(width: 4),
      ],
    ),
    body: CollectionView<Plot>(
      builder: (context, plots) {
        final visible = plots.where((p) => p.isVisible).toList();
        final trace = _trace;
        final zeros = [
          for (final plot in visible)
            for (final x in findRoots(plot.at, _window.left, _window.right))
              (x, 0.0, _plotColors[plot.color]),
        ];
        final crossings = visible.length != 2
            ? const <(double, double, Color)>[]
            : [
                for (final x in findRoots(
                  (x) {
                    final a = visible[0].at(x);
                    final b = visible[1].at(x);
                    return a == null || b == null ? null : a - b;
                  },
                  _window.left,
                  _window.right,
                ))
                  (x, visible[0].at(x) ?? 0, context.colors.onSurface),
              ];
        return Column(
          children: [
            Expanded(
              flex: 5,
              child: GraphView(
                window: _window,
                onChanged: (w) => setState(() => _window = w),
                onTrace: (x) => setState(() => _trace = x),
                curves: [
                  for (final plot in visible)
                    GraphCurve(plot.at, _plotColors[plot.color]),
                ],
                points: [
                  ...zeros,
                  ...crossings,
                  if (trace != null)
                    for (final plot in visible)
                      if (plot.at(trace) case final y?)
                        (trace, y, _plotColors[plot.color]),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              flex: 4,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  for (final plot in plots)
                    _PlotRow(plot: plot, detail: _detail(plot, zeros, trace)),
                  if (crossings.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
                      child: Text(
                        'Curves cross at ${crossings.map((p) => '(${_short(p.$1)}, ${_short(p.$2)})').join(' and ')}',
                        style: context.text.bodyMedium,
                      ),
                    ),
                  if (plots.length < _plotColors.length)
                    OutlinedButton.icon(
                      onPressed: () =>
                          context.sheet<void>((_) => const PlotForm()),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add function'),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );

  static String _short(double v) {
    final text = v.toStringAsFixed(2);
    return (text == '-0.00' ? '0.00' : text).replaceFirst('-', '−');
  }

  static String _detail(
    Plot plot,
    List<(double, double, Color)> zeros,
    double? trace,
  ) {
    if (!plot.isVisible) return 'Hidden';
    if (trace != null) {
      final y = plot.at(trace);
      return 'At x = ${_short(trace)}: ${y == null ? 'undefined' : _short(y)}';
    }
    final own = zeros.where((z) => z.$3 == _plotColors[plot.color]);
    if (own.isEmpty) return 'No zeros in view';
    final shown = own.take(3).map((z) => _short(z.$1)).join(', ');
    return 'Zero at $shown${own.length > 3 ? ' and more' : ''}';
  }
}

class _PlotRow extends StatelessWidget {
  const _PlotRow({required this.plot, required this.detail});

  final Plot plot;
  final String detail;

  void _remove(BuildContext context) {
    final cubit = context.read<CollectionCubit<Plot>>()..remove(plot.id);
    context.showUndo('Function removed', () => cubit.add(plot));
  }

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.only(left: 4),
    leading: IconButton(
      tooltip: plot.isVisible ? 'Hide' : 'Show',
      onPressed: () => context.read<CollectionCubit<Plot>>().update(
        Plot(
          id: plot.id,
          expression: plot.expression,
          color: plot.color,
          isVisible: !plot.isVisible,
        ),
      ),
      icon: Icon(
        plot.isVisible ? Icons.circle : Icons.circle_outlined,
        color: _plotColors[plot.color],
      ),
    ),
    title: Text(
      'y = ${plot.expression}',
      style: context.text.titleMedium?.maths,
    ),
    subtitle: Text(detail),
    trailing: IconButton(
      tooltip: 'Remove function',
      onPressed: () => _remove(context),
      icon: const Icon(Icons.close_rounded, size: 20),
    ),
    onTap: () => context.sheet<void>((_) => PlotForm(plot: plot)),
  );
}

class PlotForm extends StatefulWidget {
  const PlotForm({super.key, this.plot});

  final Plot? plot;

  @override
  State<PlotForm> createState() => _PlotFormState();
}

class _PlotFormState extends State<PlotForm> {
  late final _expression = TextEditingController(text: widget.plot?.expression);
  String? _error;

  @override
  void dispose() {
    _expression.dispose();
    super.dispose();
  }

  void _save() {
    final expression = _expression.text.toLowerCase().replaceAll(' ', '');
    final error = plotError(expression);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final cubit = context.read<CollectionCubit<Plot>>();
    final used = {for (final p in cubit.items) p.color};
    final plot = Plot(
      id: widget.plot?.id ?? newId(),
      expression: expression,
      color:
          widget.plot?.color ??
          List.generate(
            _plotColors.length,
            (i) => i,
          ).firstWhere((i) => !used.contains(i), orElse: () => 0),
    );
    widget.plot == null ? cubit.add(plot) : cubit.update(plot);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Text(
        widget.plot == null ? 'New function' : 'Edit function',
        style: context.text.titleLarge,
      ),
      TextField(
        controller: _expression,
        autofocus: true,
        style: context.text.bodyLarge?.maths,
        autocorrect: false,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          prefixText: 'y = ',
          hintText: 'x^2 − 3',
          errorText: _error,
        ),
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final example in const [
            'x^3−4x',
            'cos(x)',
            '1/x',
            'abs(x)−2',
            'ln(x)',
          ])
            ActionChip(
              label: Text(example),
              onPressed: () => setState(() {
                _expression.text = example;
                _error = null;
              }),
            ),
        ],
      ),
      Text(
        'Angles are in radians.',
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      FilledButton(onPressed: _save, child: const Text('Draw')),
    ],
  );
}
