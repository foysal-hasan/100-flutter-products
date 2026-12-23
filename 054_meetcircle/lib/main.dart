import 'package:meetcircle/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'meetcircle',
    seed: mockSeed,
  );
  runApp(MeetcircleApp(services: services));
}
