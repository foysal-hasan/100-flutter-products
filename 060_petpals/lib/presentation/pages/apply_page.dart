import 'package:petpals/core/core.dart';

import '../../domain/application.dart';
import '../../domain/home_match.dart';
import '../pet_scope.dart';
import '../widgets/pet_portrait.dart';
import 'application_page.dart';
import 'home_page.dart';

class ApplyPage extends StatefulWidget {
  const ApplyPage({super.key, required this.petId});

  final String petId;

  @override
  State<ApplyPage> createState() => _ApplyPageState();
}

class _ApplyPageState extends State<ApplyPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: context.myName);
  late final _phone = TextEditingController(
    text: context.readPets().home.phone,
  );
  final _reason = TextEditingController();
  bool _promise = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _send(HomeProfile home) {
    if (!_form.currentState!.validate()) return;
    if (!_promise) return context.toast('Please confirm the last point');
    final application = AdoptionApplication(
      id: newId(),
      petId: widget.petId,
      applicant: _name.text.trim(),
      phone: _phone.text.trim(),
      home: '${home.type.label}${home.hasGarden ? ' with garden' : ''}',
      reason: _reason.text.trim(),
      sentAt: DateTime.now(),
    );
    context.read<CollectionCubit<AdoptionApplication>>().add(application);
    if (home.phone != application.phone && home.isComplete) {
      context.read<CollectionCubit<HomeProfile>>().update(
        home.copyWith(phone: application.phone),
      );
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ApplicationPage(applicationId: application.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final view = context.watchPets();
    final pet = view.pet(widget.petId);
    if (pet == null) return const Scaffold();
    final match = matchHome(pet, view.home);
    return Scaffold(
      appBar: AppBar(title: Text('Apply for ${pet.name}')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Row(
              children: [
                SizedBox.square(dimension: 84, child: PetPortrait(pet: pet)),
                const SizedBox(width: Gap.lg),
                Expanded(
                  child: Text(
                    '${view.shelter(pet.shelterId)?.name ?? 'The shelter'} usually answers within a day.',
                    style: context.text.bodyLarge,
                  ),
                ),
              ],
            ),
            if (match.blockers.isNotEmpty) ...[
              const SizedBox(height: Gap.lg),
              _Warning(match.blockers.join('. ')),
            ],
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: Validators.required,
            ),
            const SizedBox(height: Gap.md),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone'),
              validator: (v) =>
                  (v ?? '').replaceAll(RegExp(r'\D'), '').length < 7
                  ? 'Enter a valid phone number'
                  : null,
            ),
            const SizedBox(height: Gap.md),
            _HomeSummary(view.home),
            const SizedBox(height: Gap.md),
            TextFormField(
              controller: _reason,
              minLines: 4,
              maxLines: 8,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Why ${pet.name}? What does a normal day look like?',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v ?? '').trim().length < 20
                  ? 'Tell the shelter a little more'
                  : null,
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                'Everyone at home wants ${pet.name}, and I can pay the \$${pet.fee} fee and vet care.',
              ),
              value: _promise,
              onChanged: (on) => setState(() => _promise = on ?? false),
            ),
            const SizedBox(height: Gap.lg),
            FilledButton(
              onPressed: () => _send(view.home),
              child: const Text('Send application'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: context.colors.error.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Icon(Icons.info_outline_rounded, color: context.colors.error),
        const SizedBox(width: Gap.md),
        Expanded(child: Text('$text. The shelter will ask about this.')),
      ],
    ),
  );
}

class _HomeSummary extends StatelessWidget {
  const _HomeSummary(this.home);

  final HomeProfile home;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push<void>(const HomeProfilePage()),
    child: Row(
      children: [
        Icon(home.type.icon, color: context.colors.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            home.isComplete
                ? [
                    home.type.label,
                    if (home.hasGarden) 'garden',
                    if (home.hasKids) 'children',
                    if (home.hasDogs) 'dog',
                    if (home.hasCats) 'cat',
                    '${home.hoursAlone} h alone',
                  ].join(', ')
                : 'Describe your home',
            style: context.text.titleSmall,
          ),
        ),
        const Text('Change'),
      ],
    ),
  );
}
