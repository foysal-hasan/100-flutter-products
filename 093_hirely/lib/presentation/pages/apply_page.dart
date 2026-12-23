import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../../domain/document.dart';
import '../../domain/job.dart';
import '../cubits/career_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';
import '../widgets/job_card.dart';
import 'application_sent_page.dart';
import 'document_form_page.dart';

/// Three steps: CV and letter, screening questions, review.
class ApplyPage extends StatefulWidget {
  const ApplyPage({super.key, required this.job});

  final Job job;

  @override
  State<ApplyPage> createState() => _ApplyPageState();
}

class _ApplyPageState extends State<ApplyPage> {
  static const _titles = ['Documents', 'Questions', 'Review'];

  final _form = GlobalKey<FormState>();
  final _letter = TextEditingController();
  late final _answers = {
    for (final q in widget.job.questions) q: TextEditingController(),
  };
  var _step = 0;
  String? _cvId;
  var _sending = false;

  @override
  void initState() {
    super.initState();
    _cvId = context
        .read<CollectionCubit<Document>>()
        .items
        .where((d) => d.kind == DocumentKind.cv)
        .firstOrNull
        ?.id;
  }

  @override
  void dispose() {
    _letter.dispose();
    for (final c in _answers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _next() async {
    if (_step < 2) {
      if (_step == 1 && !_form.currentState!.validate()) return;
      FocusScope.of(context).unfocus();
      setState(() => _step++);
      return;
    }
    setState(() => _sending = true);
    final now = DateTime.now();
    final application = Application(
      id: newId(),
      jobId: widget.job.id,
      date: now,
      documentId: _cvId,
      letter: _letter.text.trim(),
      answers: {
        for (final MapEntry(:key, :value) in _answers.entries)
          key: value.text.trim(),
      },
      events: [ApplicationEvent(now, ApplicationStatus.applied.label)],
    );
    final sent = await CareerDesk.of(context).apply(application);
    if (!mounted) return;
    if (!sent) {
      setState(() => _sending = false);
      return;
    }
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(
        builder: (_) =>
            ApplicationSentPage(job: widget.job, applicationId: application.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step == 0,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) setState(() => _step--);
    },
    child: Scaffold(
      appBar: AppBar(title: Text(_titles[_step])),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Row(
              spacing: 6,
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 6,
                      decoration: BoxDecoration(
                        color: i <= _step
                            ? context.colors.primary
                            : context.colors.outlineVariant,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            InfoTile(
              leading: CompanyMark(widget.job.company, size: 42),
              title: widget.job.title,
              subtitle: '${widget.job.company} · ${widget.job.place}',
            ),
            const SizedBox(height: 8),
            ...switch (_step) {
              0 => _documents(context),
              1 => _questions(),
              _ => _review(context),
            },
          ],
        ),
      ),
      bottomNavigationBar: BottomBar(
        child: FilledButton(
          onPressed: _sending || _cvId == null ? null : _next,
          child: Text(
            _cvId == null
                ? 'Choose a CV'
                : _sending
                ? 'Sending'
                : _step < 2
                ? 'Continue'
                : 'Send application',
          ),
        ),
      ),
    ),
  );

  List<Widget> _documents(BuildContext context) {
    final documents = context.watch<CollectionCubit<Document>>().items;
    final name = context.read<AccountCubit>().state.user?.name ?? '';
    final letters = documents.where((d) => d.kind == DocumentKind.letter);
    return [
      SectionHeader(
        'CV',
        actionLabel: 'New CV',
        onAction: () =>
            context.push<void>(const DocumentFormPage(kind: DocumentKind.cv)),
      ),
      RadioGroup<String>(
        groupValue: _cvId,
        onChanged: (id) => setState(() => _cvId = id),
        child: RowGroup(
          children: [
            for (final cv in documents.where((d) => d.kind == DocumentKind.cv))
              RadioListTile<String>(
                value: cv.id,
                title: Text(cv.name, style: context.text.titleSmall),
                subtitle: Text(
                  '${cv.words} words, edited ${Fmt.dayMonth(cv.updated)}',
                ),
              ),
          ],
        ),
      ),
      const SectionHeader('Cover letter'),
      if (letters.isNotEmpty) ...[
        Wrap(
          spacing: 8,
          children: [
            for (final letter in letters)
              ActionChip(
                avatar: const Icon(Icons.auto_fix_high_rounded, size: 16),
                label: Text('Use "${letter.name}"'),
                onPressed: () => _letter.text = fillLetter(
                  letter.body,
                  company: widget.job.company,
                  role: widget.job.title,
                  name: name,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
      ],
      TextFormField(
        controller: _letter,
        minLines: 6,
        maxLines: 14,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Why this job? A few honest lines are enough. Optional.',
        ),
      ),
    ];
  }

  List<Widget> _questions() => [
    for (final MapEntry(:key, :value) in _answers.entries) ...[
      SectionHeader(key),
      TextFormField(
        controller: value,
        minLines: 2,
        maxLines: 8,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'Your answer'),
        validator: Validators.required,
      ),
    ],
  ];

  List<Widget> _review(BuildContext context) {
    final user = context.read<AccountCubit>().state.user;
    final cv = context.watch<CollectionCubit<Document>>().byId(_cvId!);
    return [
      const SizedBox(height: 14),
      RowGroup(
        children: [
          DetailRow('Name', user?.name ?? ''),
          DetailRow('Email', user?.email ?? ''),
          DetailRow('CV', cv?.name ?? 'Deleted'),
          DetailRow(
            'Cover letter',
            _letter.text.trim().isEmpty ? 'None' : 'Included',
          ),
        ],
      ),
      for (final MapEntry(:key, :value) in _answers.entries) ...[
        SectionHeader(key),
        AppCard(child: Text(value.text)),
      ],
    ];
  }
}
