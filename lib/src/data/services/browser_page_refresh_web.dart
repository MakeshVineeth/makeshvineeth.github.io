import 'dart:js_interop';

@JS('window.location.reload')
external void _reloadBrowserWindow();

/// Reloads the current browser window to fetch the latest deployed bundle.
Future<void> performPageRefresh() async {
  _reloadBrowserWindow();
}
