import 'package:moodlight/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'moodlight',
    seed: mockSeed,
  );
  runApp(MoodlightApp(services: services));
}
