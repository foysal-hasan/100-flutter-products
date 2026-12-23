import 'package:meetly/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'meetly',
    seed: mockSeed,
  );
  runApp(MeetlyApp(services: services));
}
