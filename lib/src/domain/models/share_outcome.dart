/// Immutable payload passed to cross-platform sharing gateways.
class SharePayload {
  /// Short title shown by native OS share sheets.
  final String title;

  /// Optional email or message subject associated with the shared item.
  final String subject;

  /// Descriptive text summary accompanying the shared link.
  final String text;

  /// Validated public HTTPS URL to share.
  final String url;

  /// Creates an immutable [SharePayload].
  const new({
    required this.title,
    required this.subject,
    required this.text,
    required this.url,
  });
}

/// Sealed result returned after attempting a cross-platform share action.
sealed class ShareOutcome {
  /// Base constant constructor for share outcomes.
  const ShareOutcome();
}

/// Indicates the native OS or browser share sheet accepted the payload.
final class ShareCompleted extends ShareOutcome {
  /// Creates a [ShareCompleted].
  const ShareCompleted();
}

/// Indicates the visitor dismissed the native OS or browser share sheet.
final class ShareDismissed extends ShareOutcome {
  /// Creates a [ShareDismissed].
  const ShareDismissed();
}

/// Indicates the share link was copied to the clipboard as a browser fallback.
final class ShareCopiedFallback extends ShareOutcome {
  /// URL text copied cleanly to the system clipboard.
  final String copiedText;

  /// Creates a [ShareCopiedFallback].
  const new(this.copiedText);
}

/// Indicates both sharing and clipboard fallback failed.
final class ShareFailed extends ShareOutcome {
  /// Human-readable reason describing the share failure.
  final String reason;

  /// Creates a [ShareFailed].
  const new(this.reason);
}
