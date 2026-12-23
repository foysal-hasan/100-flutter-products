import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../cubits/timer_cubit.dart';
import '../widgets/timer_controls.dart';
import '../widgets/timer_face.dart';

/// The timer alone, on black. Works in both orientations.
class FocusModePage extends StatelessWidget {
  const FocusModePage({super.key});

  static const _brand = Brand(
    color: Color(0xFFDC2626),
    font: BrandFont.spaceGrotesk,
    radius: 10,
    darkBackground: Color(0xFF000000),
  );

  @override
  Widget build(BuildContext context) {
    final id = context.select((TimerCubit c) => c.state.taskId);
    final task = context.watch<CollectionCubit<FocusTask>>().byId(id ?? '');
    return Theme(
      data: _brand.theme(Brightness.dark),
      child: Builder(
        builder: (context) => Scaffold(
          body: SafeArea(
            child: OrientationBuilder(
              builder: (context, orientation) => Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Flex(
                      direction: orientation == Orientation.portrait
                          ? Axis.vertical
                          : Axis.horizontal,
                      children: [
                        const Expanded(
                          flex: 3,
                          child: Center(child: TimerFace()),
                        ),
                        Expanded(
                          flex: 2,
                          child: Center(
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  Text(
                                    task?.title ?? 'Just this one thing',
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.text.titleLarge,
                                  ),
                                  const SizedBox(height: Gap.xl),
                                  const TimerControls(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: IconButton(
                      tooltip: 'Leave full screen',
                      onPressed: () => context.pop<void>(),
                      icon: const Icon(Icons.fullscreen_exit_rounded),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
