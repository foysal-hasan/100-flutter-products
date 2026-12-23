import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../../domain/ticket.dart';
import '../../domain/ticket_view.dart';
import '../cubits/prefs_cubit.dart';

class DeskSettings extends StatelessWidget {
  const DeskSettings({super.key});

  Future<void> _editSignature(BuildContext context, DeskPrefs prefs) async {
    final text = await context.sheet<String>(
      (_) => _SignatureForm(prefs.signature),
    );
    if (text != null && context.mounted) {
      context.read<PrefsCubit>().save(prefs.copyWith(signature: text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'HelpDesk',
      sections: [
        SettingsSection(
          title: 'Workspace role',
          children: [
            RadioGroup<Role>(
              groupValue: prefs.role,
              onChanged: (r) => cubit.save(prefs.copyWith(role: r)),
              child: Column(
                children: [
                  for (final r in Role.values)
                    RadioListTile<Role>(
                      value: r,
                      title: Text(r.label),
                      subtitle: Text(r.summary),
                    ),
                ],
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Queue and replies',
          children: [
            ListTile(
              title: const Text('Start with'),
              trailing: DropdownButton<String>(
                value: prefs.homeView,
                underline: const SizedBox(),
                items: [
                  for (final v in TicketView.builtIn)
                    DropdownMenuItem(value: v.id, child: Text(v.name)),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(homeView: v)),
              ),
            ),
            ListTile(
              title: const Text('After a reply, set to'),
              trailing: DropdownButton<TicketStatus>(
                value: prefs.statusAfterReply,
                underline: const SizedBox(),
                items: [
                  for (final s in TicketStatus.values)
                    DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: (s) =>
                    cubit.save(prefs.copyWith(statusAfterReply: s)),
              ),
            ),
            ListTile(
              title: const Text('Reply signature'),
              subtitle: Text(
                prefs.signature.isEmpty ? 'None' : prefs.signature,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _editSignature(context, prefs),
            ),
          ],
        ),
      ],
      privacy: const [
        'Tickets, customers and articles stay on this device in demo mode.',
        'Replies are saved to the conversation. No email is sent.',
        'The audit trail records who changed a ticket and when.',
        'Exports are copied to your clipboard and nowhere else.',
      ],
    );
  }
}

class _SignatureForm extends StatefulWidget {
  const _SignatureForm(this.initial);

  final String initial;

  @override
  State<_SignatureForm> createState() => _SignatureFormState();
}

class _SignatureFormState extends State<_SignatureForm> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Gap.lg,
    children: [
      Text('Reply signature', style: context.text.titleLarge),
      TextField(
        controller: _text,
        autofocus: true,
        minLines: 2,
        maxLines: 4,
        decoration: const InputDecoration(
          hintText: 'Kind regards,\nHelpDesk support',
        ),
      ),
      FilledButton(
        onPressed: () => context.pop(_text.text.trim()),
        child: const Text('Save signature'),
      ),
    ],
  );
}
