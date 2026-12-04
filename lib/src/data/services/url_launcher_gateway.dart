import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/diagnostics/app_diagnostics.dart';
import '../../core/security/url_security_policy.dart';
import '../../domain/models/launch_outcome.dart';
import '../../domain/services/external_link_gateway.dart';

/// Platform gateway that launches validated external URIs via `url_launcher`.
class UrlLauncherGateway implements ExternalLinkGateway {
  /// Creates a [UrlLauncherGateway].
  const UrlLauncherGateway();

  @override
  Future<LaunchOutcome> openExternalUri(Uri uri) async {
    final Uri? validated = UrlSecurityPolicy.parseAllowedUri(uri.toString());
    if (validated == null) {
      AppDiagnostics.logWarning('Blocked disallowed URI in gateway.');
      return LaunchRejected(uri.toString());
    }

    try {
      final bool isHttps = validated.scheme.toLowerCase() == 'https';
      final bool launched = await launchUrl(
        validated,
        mode: LaunchMode.platformDefault,
        webOnlyWindowName: isHttps ? '_blank' : null,
      );
      if (!launched) {
        AppDiagnostics.logWarning(
          'Platform returned false launching ${validated.scheme}.',
        );
        return LaunchFailed(validated, 'Platform declined to launch URI.');
      }
      return LaunchSucceeded(validated);
    } on PlatformException catch (error) {
      AppDiagnostics.logWarning('PlatformException launching URI', error);
      return LaunchFailed(validated, error.message ?? error.code);
    } on FormatException catch (error) {
      AppDiagnostics.logWarning('FormatException launching URI', error);
      return LaunchFailed(validated, error.message);
    } on ArgumentError catch (error) {
      AppDiagnostics.logWarning('ArgumentError launching URI', error);
      return LaunchFailed(validated, error.message.toString());
    }
  }
}
