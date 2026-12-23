import 'package:amora/core/core.dart';

import '../../domain/compatibility.dart';
import '../../domain/own_profile.dart';
import '../cubits/people_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/portrait_view.dart';
import 'chat_page.dart';

/// Celebrates two likes and suggests a first message.
class MatchPage extends StatelessWidget {
  const MatchPage({super.key, required this.id});

  final String id;

  void _open(BuildContext context, String draft) =>
      Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute(
          builder: (_) => ChatPage(id: id, draft: draft),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final person = context.select((PeopleCubit c) => c.byId(id));
    final OwnProfile me = context.watchMe();
    if (person == null) return Scaffold(appBar: AppBar());
    final match = compatibility(me, person);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          children: [
            SizedBox(
              height: 230,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: const Alignment(-0.62, -0.2),
                    child: Transform.rotate(
                      angle: -0.10,
                      child: _Card(
                        child: PortraitView(
                          me.portrait,
                          label: 'Your portrait',
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0.62, 0.2),
                    child: Transform.rotate(
                      angle: 0.10,
                      child: _Card(
                        child: PortraitView(
                          person.portrait,
                          label: 'Portrait of ${person.firstName}',
                        ),
                      ),
                    ),
                  ),
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: context.colors.primary,
                    child: Icon(
                      Icons.favorite_rounded,
                      size: 30,
                      color: context.colors.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'You and ${person.firstName}',
              textAlign: TextAlign.center,
              style: context.text.headlineLarge,
            ),
            const SizedBox(height: 6),
            Text(
              match?.reasons.firstOrNull ?? 'You like each other.',
              textAlign: TextAlign.center,
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 26),
            Text('Break the ice', style: context.text.titleSmall),
            const SizedBox(height: 8),
            for (final opener in openers(me, person))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => _open(context, opener),
                  child: Text(opener, style: context.text.bodyLarge),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => _open(context, ''),
              child: const Text('Say hello'),
            ),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Keep looking'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: 146,
    height: 196,
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(28),
      boxShadow: const [
        BoxShadow(color: Colors.black12, blurRadius: 16, offset: Offset(0, 6)),
      ],
    ),
    child: ClipRRect(borderRadius: BorderRadius.circular(23), child: child),
  );
}
