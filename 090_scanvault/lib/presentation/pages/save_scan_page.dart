import 'package:scanvault/core/core.dart';

import '../../domain/analysis.dart';
import '../../domain/document.dart';
import '../../domain/folder.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import '../widgets/details_form.dart';
import '../widgets/paper_view.dart';
import 'document_page.dart';

/// Names and files freshly scanned pages.
class SaveScanPage extends StatefulWidget {
  const SaveScanPage({super.key, required this.pages, this.folderId});

  final List<DocPage> pages;
  final String? folderId;

  @override
  State<SaveScanPage> createState() => _SaveScanPageState();
}

class _SaveScanPageState extends State<SaveScanPage> {
  final _form = GlobalKey<FormState>();
  late final bool _isSuggested = context
      .read<PrefsCubit>()
      .state
      .suggestDetails;
  late final DetailsDraft _draft = _createDraft();

  DetailsDraft _createDraft() {
    final folders = context.read<CollectionCubit<Folder>>().items;
    final folderId = widget.folderId ?? folders.firstOrNull?.id ?? '';
    if (!_isSuggested) {
      return DetailsDraft(
        title: 'Scan ${Fmt.date(DateTime.now())}',
        folderId: folderId,
        kind: DocumentKind.note,
        tags: const [],
      );
    }
    final found = analyseText(widget.pages.map((p) => p.text).join('\n'));
    return DetailsDraft(
      title: found.title,
      folderId: folderId,
      kind: found.kind,
      tags: found.tags,
      amountCents: found.amountCents,
      expiresOn: found.expiresOn,
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final hasAmount =
        _draft.kind == DocumentKind.receipt ||
        _draft.kind == DocumentKind.invoice;
    final document = ScanDocument(
      id: newId(),
      title: _draft.title,
      folderId: _draft.folderId,
      kind: _draft.kind,
      pages: widget.pages,
      tags: _draft.tags,
      createdAt: DateTime.now(),
      amountCents: hasAmount ? _draft.amountCents : null,
      expiresOn: _draft.expiresOn,
    );
    final navigator = Navigator.of(context);
    if (!await context.documents.add(document)) return;
    await navigator.pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => DocumentPage(documentId: document.id)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Save scan')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        SizedBox(
          height: 168,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: widget.pages.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => Center(
              child: SizedBox(
                height: 160,
                child: PaperView(page: widget.pages[i], kind: _draft.kind),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_isSuggested)
          Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: context.colors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Details read from the text. Check them.',
                  style: context.text.bodyMedium,
                ),
              ),
            ],
          ),
        const SizedBox(height: 14),
        DetailsForm(formKey: _form, draft: _draft),
      ],
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: FilledButton(
        onPressed: _save,
        child: Text('Save ${pagesLabel(widget.pages.length)}'),
      ),
    ),
  );
}
