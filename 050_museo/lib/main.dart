import 'package:museo/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(namespace: 'museo', seed: mockSeed);
  runApp(MuseoApp(services: services));
}
