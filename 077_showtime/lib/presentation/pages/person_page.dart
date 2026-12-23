import 'package:showtime/core/core.dart';

import '../widgets/film_grid.dart';
import '../widgets/office_view.dart';

/// Films a director or actor worked on.
class PersonPage extends StatelessWidget {
  const PersonPage({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final office = context.watchOffice();
    final directed = office.movies.where((m) => m.director == name).toList();
    final acted = office.movies
        .where((m) => m.cast.any((c) => c.name == name))
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Center(child: Avatar(name, size: 104)),
          const SizedBox(height: 14),
          Text(
            [
              if (directed.isNotEmpty) 'Directed ${directed.length}',
              if (acted.isNotEmpty) 'Appears in ${acted.length}',
            ].join(', '),
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (directed.isNotEmpty) ...[
            const SectionHeader('Directed'),
            FilmGrid(office: office, films: directed),
          ],
          if (acted.isNotEmpty) ...[
            const SectionHeader('Appears in'),
            FilmGrid(office: office, films: acted),
          ],
        ],
      ),
    );
  }
}
