import 'package:packlight/core/core.dart';

import '../../domain/luggage.dart';
import '../pack_context.dart';

/// Airline allowances for one kind of bag. Pops with the chosen limits.
class AirlinesPage extends StatefulWidget {
  const AirlinesPage({super.key, required this.kind});

  final LuggageKind kind;

  @override
  State<AirlinesPage> createState() => _AirlinesPageState();
}

class _AirlinesPageState extends State<AirlinesPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final found = AirlineLimits.all
        .where(
          (a) => '${a.airline} ${a.fare}'.toLowerCase().contains(
            _query.trim().toLowerCase(),
          ),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text('${widget.kind.label} limits')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SearchField(
            hint: 'Airline or fare',
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          if (found.isEmpty)
            const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No airline found',
              message: 'Enter the allowance by hand on the bag page.',
            ),
          for (final a in found)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              enabled: a.limitFor(widget.kind) > 0,
              title: Text(a.airline),
              subtitle: Text(a.fare),
              trailing: Text(
                a.limitFor(widget.kind) == 0
                    ? 'Not included'
                    : context.unit.large(a.limitFor(widget.kind)),
                style: context.text.titleSmall,
              ),
              onTap: () => context.pop(a),
            ),
          const SizedBox(height: 12),
          Text(
            'Sample values. Check your ticket before you fly.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
