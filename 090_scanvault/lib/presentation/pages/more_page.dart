import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/tags.dart';
import '../widgets/common.dart';
import 'bin_page.dart';
import 'insights_page.dart';
import 'settings_page.dart';
import 'signatures_page.dart';
import 'tags_page.dart';
import 'vault_page.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountCubit c) => c.state.user);
    final documents = context.watch<CollectionCubit<ScanDocument>>().items;
    final kept = documents.where((d) => !d.isDeleted);
    final pages = kept.fold(0, (sum, d) => sum + d.pages.length);
    final binned = documents.length - kept.length;
    final tags = countTags(documents).length;
    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (user != null)
            AppCard(
              onTap: () => context.push<void>(const ProductSettingsPage()),
              child: Row(
                children: [
                  Avatar(user.name, size: 52),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: context.text.titleLarge),
                        Text(
                          '${kept.length} documents, ${pagesLabel(pages)}',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                for (final (i, (icon, title, subtitle, page)) in [
                  (
                    Icons.lock_outline_rounded,
                    'Vault',
                    'Papers behind a PIN',
                    const VaultPage() as Widget,
                  ),
                  (
                    Icons.sell_outlined,
                    'Tags',
                    '$tags in use',
                    const TagsPage(),
                  ),
                  (
                    Icons.draw_outlined,
                    'Signatures',
                    'Draw once, sign anywhere',
                    const SignaturesPage(),
                  ),
                  (
                    Icons.insights_rounded,
                    'Insights',
                    'What you keep and what it cost',
                    const InsightsPage(),
                  ),
                  (
                    Icons.delete_outline_rounded,
                    'Bin',
                    binned == 0 ? 'Empty' : '$binned waiting',
                    const BinPage(),
                  ),
                  (
                    Icons.settings_outlined,
                    'Settings',
                    'Scanning, reminders, account',
                    const ProductSettingsPage(),
                  ),
                ].indexed) ...[
                  if (i > 0) const Divider(indent: 56),
                  ListTile(
                    leading: Icon(icon, color: context.colors.primary),
                    title: Text(title),
                    subtitle: Text(subtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push<void>(page),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
