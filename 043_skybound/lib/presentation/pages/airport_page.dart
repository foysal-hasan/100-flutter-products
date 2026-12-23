import 'package:skybound/core/core.dart';

import '../../domain/airport.dart';

/// Airport search. Pops with the code.
class AirportPage extends StatefulWidget {
  const AirportPage({super.key, required this.title});

  final String title;

  @override
  State<AirportPage> createState() => _AirportPageState();
}

class _AirportPageState extends State<AirportPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final found = Airport.search(_search.text);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SearchField(
            controller: _search,
            hint: 'City, country or code',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          if (found.isEmpty)
            EmptyState(
              icon: Icons.airplanemode_inactive_rounded,
              title: 'We do not fly there yet',
              actionLabel: 'Clear search',
              onAction: () => setState(_search.clear),
            ),
          for (final airport in found)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: Container(
                width: 54,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.colors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  airport.code,
                  style: context.text.titleSmall?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
              title: Text(airport.city),
              subtitle: Text(airport.country),
              onTap: () => context.pop(airport.code),
            ),
        ],
      ),
    );
  }
}
