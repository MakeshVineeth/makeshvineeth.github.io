import 'package:material_ui/material_ui.dart';

import '../../../domain/models/share_outcome.dart';

/// Displays concise feedback when a share action falls back to clipboard or fails.
void showShareFeedback(BuildContext context, ShareOutcome outcome) {
  final String? message = switch (outcome) {
    ShareCompleted() || ShareDismissed() => null,
    ShareCopiedFallback() => 'Link copied to clipboard — ready to share!',
    ShareFailed() => 'Unable to share right now. Please try again.',
  };
  if (message == null || !context.mounted) {
    return;
  }
  final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
}
