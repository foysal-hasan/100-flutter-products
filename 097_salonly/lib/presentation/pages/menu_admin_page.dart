import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/insights.dart';
import '../salon.dart';
import 'service_form_page.dart';

/// Front desk editor of the service menu.
class MenuAdminPage extends StatelessWidget {
  const MenuAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Menu')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_service',
        onPressed: () => context.push<void>(const ServiceFormPage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Service'),
      ),
      body: CollectionView<SalonService>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
          children: [
            for (final c in Category.values) ...[
              SectionHeader(c.label),
              Card(
                child: Column(
                  children: [
                    for (final s in salon.services.where(
                      (s) => s.category == c,
                    ))
                      ListTile(
                        title: Text(s.name),
                        subtitle: Text(
                          '${money(s.cents)} · ${duration(s.minutes)}'
                          '${s.isActive ? '' : ' · hidden'}',
                        ),
                        trailing: Switch(
                          value: s.isActive,
                          onChanged: (v) => context
                              .read<CollectionCubit<SalonService>>()
                              .update(s.copyWith(isActive: v)),
                        ),
                        onTap: () =>
                            context.push<void>(ServiceFormPage(service: s)),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
