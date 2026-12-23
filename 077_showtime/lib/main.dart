import 'package:showtime/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'showtime',
    seed: mockSeed,
  );
  runApp(ShowtimeApp(services: services));
}
