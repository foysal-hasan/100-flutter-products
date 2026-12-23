import 'package:subtrack/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'subtrack',
    seed: mockSeed,
  );
  runApp(SubTrackApp(services: services));
}
