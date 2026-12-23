import 'package:meetcircle/core/core.dart';

/// Snack bar with an Undo action. Takes the messenger so it still works after
/// the page that triggered it is closed.
void showUndo(
  ScaffoldMessengerState messenger,
  String message,
  VoidCallback onUndo,
) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 4),
      persist: false,
      action: SnackBarAction(label: 'Undo', onPressed: onUndo),
    ),
  );
