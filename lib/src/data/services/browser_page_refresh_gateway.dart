import '../../domain/services/page_refresh_gateway.dart';
import 'browser_page_refresh_stub.dart'
    if (dart.library.js_interop) 'browser_page_refresh_web.dart'
    as impl;

/// Platform-aware [PageRefreshGateway] reloading the active PWA on web.
class BrowserPageRefreshGateway implements PageRefreshGateway {
  /// Creates a [BrowserPageRefreshGateway].
  const new();

  @override
  Future<void> refreshPage() => impl.performPageRefresh();
}
