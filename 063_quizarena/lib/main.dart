import 'package:quizarena/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'quizarena',
    seed: mockSeed,
  );
  runApp(QuizArenaApp(services: services));
}
