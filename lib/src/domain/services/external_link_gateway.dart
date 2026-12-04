import '../models/launch_outcome.dart';

/// Contract for opening validated external URIs outside the application.
abstract interface class ExternalLinkGateway {
  /// Attempts to open [uri] and returns a [LaunchOutcome].
  Future<LaunchOutcome> openExternalUri(Uri uri);
}
