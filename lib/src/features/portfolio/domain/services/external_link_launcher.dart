/// Contract for safely launching validated external URIs.
abstract interface class ExternalLinkLauncher {
  Future<bool> launch(Uri uri);
}
