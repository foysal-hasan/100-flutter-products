import 'package:parkspot/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'parkspot',
    seed: mockSeed,
  );
  runApp(ParkSpotApp(services: services));
}
