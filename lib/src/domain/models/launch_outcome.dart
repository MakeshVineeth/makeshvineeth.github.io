/// Result of attempting to open an external link.
sealed class LaunchOutcome {
  /// Creates a launch outcome.
  const new();
}

/// Indicates the browser or platform accepted [uri] for launch.
class LaunchSucceeded extends LaunchOutcome {
  /// The validated URI accepted for launch.
  final Uri uri;

  /// Creates a [LaunchSucceeded] outcome for [uri].
  const new(this.uri);
}

/// Indicates [rawUrl] failed security policy validation before launch.
class LaunchRejected extends LaunchOutcome {
  /// The raw input string rejected by the security policy.
  final String rawUrl;

  /// Creates a [LaunchRejected] outcome for [rawUrl].
  const new(this.rawUrl);
}

/// Indicates the platform failed while opening [uri] with [reason].
class LaunchFailed extends LaunchOutcome {
  /// The validated URI that failed to open.
  final Uri uri;

  /// Diagnostic description of the launch failure.
  final String reason;

  /// Creates a [LaunchFailed] outcome for [uri] and [reason].
  const new(this.uri, this.reason);
}
