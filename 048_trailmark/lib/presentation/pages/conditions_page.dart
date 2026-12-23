import 'package:trailmark/core/core.dart';

import '../../domain/community.dart';
import '../../domain/trail.dart';
import '../widgets/bits.dart';
import '../widgets/community_sections.dart';

/// All condition reports of a trail; adding one updates its warning.
class ConditionsPage extends StatelessWidget {
  const ConditionsPage({super.key, required this.trail});

  final Trail trail;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<ConditionReport>>();
    final reports = cubit.items.where((r) => r.trailId == trail.id).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Trail conditions')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'report',
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.onPrimary,
        onPressed: () => context.sheet<void>((_) => _ReportForm(trail: trail)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Report'),
      ),
      body: reports.isEmpty
          ? EmptyState(
              icon: Icons.fact_check_outlined,
              title: 'No reports for ${trail.name}',
              message: 'Been there recently? Tell others what to expect.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
              children: [
                Text(trail.name, style: context.text.headlineSmall),
                Text(
                  'Reports count for two weeks.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.lg),
                for (final r in reports)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Opacity(
                      opacity:
                          now.difference(r.date) > ConditionReport.freshness
                          ? 0.55
                          : 1,
                      child: AppCard(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: ConditionBody(report: r)),
                            if (r.mine)
                              IconButton(
                                tooltip: 'Delete my report',
                                onPressed: () {
                                  cubit.remove(r.id);
                                  showUndo(
                                    context,
                                    'Report deleted',
                                    () => cubit.add(r),
                                  );
                                },
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _ReportForm extends StatefulWidget {
  const _ReportForm({required this.trail});

  final Trail trail;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _form = GlobalKey<FormState>();
  final _note = TextEditingController();
  TrailStatus _status = TrailStatus.clear;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<CollectionCubit<ConditionReport>>().add(
      ConditionReport(
        id: newId(),
        trailId: widget.trail.id,
        status: _status,
        note: _note.text.trim(),
        author: context.read<AccountCubit>().state.user?.name ?? 'Hiker',
        date: DateTime.now(),
        mine: true,
      ),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('How is the trail?', style: context.text.titleLarge),
        const SizedBox(height: Gap.sm),
        for (final s in TrailStatus.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(s.icon, color: s.color),
            title: Text(s.label),
            trailing: Icon(
              s == _status
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
            ),
            onTap: () => setState(() => _status = s),
          ),
        const SizedBox(height: Gap.sm),
        TextFormField(
          controller: _note,
          maxLength: 160,
          maxLines: 2,
          textCapitalization: TextCapitalization.sentences,
          validator: (v) =>
              (v ?? '').trim().length < 5 ? 'Say where and what' : null,
          decoration: const InputDecoration(labelText: 'Details'),
        ),
        const SizedBox(height: Gap.sm),
        FilledButton(onPressed: _save, child: const Text('Post report')),
      ],
    ),
  );
}
