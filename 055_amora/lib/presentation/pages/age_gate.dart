import 'package:amora/core/core.dart';

import '../../domain/own_profile.dart';
import '../../domain/profile.dart';
import '../widgets/lookups.dart';

/// Shows [child] only to a verified adult with a profile of their own. New
/// accounts confirm their date of birth first.
class AgeGate extends StatelessWidget {
  const AgeGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountCubit c) => c.state.user);
    final state = context.watch<OwnCubit>().state;
    final profile = state.items.where((p) => p.ownerId == user?.id).firstOrNull;
    if (state.status == LoadStatus.failure && profile == null) {
      return Scaffold(
        body: EmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Could not load your profile',
          message: state.error,
          actionLabel: 'Try again',
          onAction: context.read<OwnCubit>().load,
        ),
      );
    }
    if (state.status == LoadStatus.loading && profile == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 3)),
      );
    }
    final isAdult =
        profile != null &&
        validateBirthDate(profile.birthDate, DateTime.now()) == null;
    return isAdult ? child : _BirthDatePage(userId: user?.id ?? '');
  }
}

class _BirthDatePage extends StatefulWidget {
  const _BirthDatePage({required this.userId});

  final String userId;

  @override
  State<_BirthDatePage> createState() => _BirthDatePageState();
}

class _BirthDatePageState extends State<_BirthDatePage> {
  DateTime? _birthDate;
  var _gender = Gender.woman;
  bool _isConfirmed = false;
  String? _error;

  Future<void> _pick() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 30),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'Date of birth',
    );
    if (date == null) return;
    setState(() {
      _birthDate = date;
      _error = validateBirthDate(date, now);
    });
  }

  void _continue() {
    final error = validateBirthDate(_birthDate, DateTime.now());
    setState(() => _error = error);
    if (error != null) return;
    context.read<OwnCubit>().add(
      OwnProfile(
        ownerId: widget.userId,
        birthDate: _birthDate!,
        gender: _gender,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      actions: [
        TextButton(
          onPressed: context.read<AccountCubit>().signOut,
          child: const Text('Sign out'),
        ),
        const SizedBox(width: 8),
      ],
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
        child: FilledButton(
          onPressed: _isConfirmed ? _continue : null,
          child: const Text('Continue'),
        ),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Text('First, your age', style: context.text.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Amora is for people aged $minimumAge and over. Others see your age, '
          'never the date.',
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        AppCard(
          onTap: _pick,
          child: Row(
            spacing: 14,
            children: [
              Icon(Icons.cake_outlined, color: context.colors.primary),
              Expanded(
                child: Text(
                  _birthDate == null
                      ? 'Choose your date of birth'
                      : Fmt.pattern('d MMMM y', _birthDate!),
                  style: context.text.titleMedium,
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 10, left: 4),
            child: Text(
              _error!,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
        const SectionHeader('I am a'),
        ChoiceChips<Gender>(
          values: Gender.values,
          selected: _gender,
          labelOf: (g) => g.label,
          onSelected: (g) => setState(() => _gender = g),
        ),
        const SizedBox(height: 20),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('This is my real date of birth'),
          subtitle: const Text('Accounts with a false age are closed'),
          value: _isConfirmed,
          onChanged: (on) => setState(() => _isConfirmed = on ?? false),
        ),
      ],
    ),
  );
}
