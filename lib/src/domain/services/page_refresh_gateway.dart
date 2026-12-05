/// Gateway abstraction for triggering a full application refresh on demand.
abstract interface class PageRefreshGateway {
  /// Refreshes the active page or portfolio state and awaits completion.
  Future<void> refreshPage();
}
