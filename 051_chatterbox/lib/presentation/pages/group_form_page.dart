import 'package:chatterbox/core/core.dart';

import '../../domain/conversation.dart';
import '../cubits/messenger_cubit.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/names.dart';
import 'conversation_page.dart';

/// Names a new group of [memberIds], or edits [chat].
class GroupFormPage extends StatefulWidget {
  const GroupFormPage({super.key, this.chat, this.memberIds = const []});

  final Conversation? chat;
  final List<String> memberIds;

  @override
  State<GroupFormPage> createState() => _GroupFormPageState();
}

class _GroupFormPageState extends State<GroupFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.chat?.title);
  late final _description = TextEditingController(
    text: widget.chat?.description,
  );

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<MessengerCubit>();
    if (widget.chat case final chat?) {
      cubit.changeGroup(
        chat.id,
        (c) => c.copyWith(
          title: _title.text.trim(),
          description: _description.text.trim(),
        ),
        '${context.myFirstName} updated the group details',
      );
      context.pop();
      return;
    }
    final id = cubit.createGroup(
      title: _title.text,
      description: _description.text,
      memberIds: widget.memberIds,
      actor: context.myFirstName,
    );
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => ConversationPage(id: id)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final members = widget.chat?.memberIds ?? widget.memberIds;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chat == null ? 'New group' : 'Edit group'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: _save,
            child: Text(widget.chat == null ? 'Create group' : 'Save'),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _title,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Group name'),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _description,
              maxLength: 160,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'What is it for? (optional)',
                alignLabelWithHint: true,
              ),
            ),
            SectionHeader('${members.length + 1} members'),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final id in members)
                  SizedBox(
                    width: 64,
                    child: Column(
                      spacing: 6,
                      children: [
                        PersonAvatar(id, size: 52),
                        Text(
                          context.nameOf(id).split(' ').first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelMedium,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
