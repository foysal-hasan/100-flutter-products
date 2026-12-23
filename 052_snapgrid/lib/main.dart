import 'package:snapgrid/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'snapgrid',
    seed: mockSeed,
  );
  runApp(SnapgridApp(services: services));
}
