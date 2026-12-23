import 'package:hirely/core/core.dart';

import '../../domain/document.dart';
import '../widgets/blocks.dart';
import 'document_form_page.dart';

class DocumentsPage extends StatelessWidget {
  const DocumentsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Documents')),
    body: CollectionView<Document>(
      builder: (context, items) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          for (final kind in DocumentKind.values) ...[
            SectionHeader(
              '${kind.label}s',
              actionLabel: 'New',
              onAction: () => context.push<void>(DocumentFormPage(kind: kind)),
            ),
            if (items.every((d) => d.kind != kind))
              AppCard(
                child: Text(
                  kind == DocumentKind.cv
                      ? 'You need a CV to apply.'
                      : 'Write one letter and reuse it with placeholders.',
                ),
              )
            else
              RowGroup(
                children: [
                  for (final d in items.where((d) => d.kind == kind))
                    InfoTile(
                      leading: IconTile(d.kind.icon),
                      title: d.name,
                      subtitle:
                          '${plural(d.words, 'word')}, edited ${Fmt.date(d.updated)}',
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push<void>(
                        DocumentFormPage(kind: kind, document: d),
                      ),
                    ),
                ],
              ),
          ],
        ],
      ),
    ),
  );
}
