import 'package:forumly/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'forumly',
    seed: mockSeed,
  );
  runApp(ForumlyApp(services: services));
}
