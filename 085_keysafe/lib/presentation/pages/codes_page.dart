import 'package:keysafe/core/core.dart';

import '../../domain/item.dart';
import '../widgets/code_view.dart';
import 'item_form_page.dart';

/// Every login that has a one-time code.
class CodesPage extends StatelessWidget {
  const CodesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Codes'),
      actions: [
        IconButton(
          tooltip: 'Add login with code',
          onPressed: () =>
              context.push<void>(const ItemFormPage(kind: ItemKind.login)),
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: 4),
      ],
    ),
    body: CollectionView<VaultItem>(
      builder: (context, all) {
        final items = findItems(
          all,
        ).where((i) => i.fields.containsKey(FieldKey.otpSecret)).toList();
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.timer_outlined,
            title: 'No codes yet',
            message:
                'When a site shows a setup key for an authenticator, paste it '
                'into the login. The code appears here.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          itemCount: items.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            if (i == items.length) {
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Tap a code to copy it. Codes change every 30 seconds and '
                  'need the correct time on this device.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              );
            }
            return CodeView(
              key: ValueKey(items[i].id),
              item: items[i],
              secret: items[i].fields[FieldKey.otpSecret]!,
              showsTitle: true,
            );
          },
        );
      },
    ),
  );
}
