import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/security/url_validator.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/services/external_link_launcher.dart';

/// Platform service that launches validated external URIs via `url_launcher`.
class UrlLauncherService implements ExternalLinkLauncher {
  const UrlLauncherService();

  @override
  Future<bool> launch(Uri uri) async {
    final Uri? validated = UrlValidator.tryParseAllowed(uri.toString());
    if (validated == null) {
      AppLogger.warning('Blocked disallowed URI in UrlLauncherService.');
      return false;
    }
    try {
      final bool isHttps = validated.scheme.toLowerCase() == 'https';
      final bool launched = await launchUrl(
        validated,
        mode: LaunchMode.platformDefault,
        webOnlyWindowName: isHttps ? '_blank' : null,
      );
      if (!launched) {
        AppLogger.warning('Unable to launch URI: ${validated.scheme}');
      }
      return launched;
    } on PlatformException catch (error) {
      AppLogger.warning('PlatformException while launching URI', error);
      return false;
    } on FormatException catch (error) {
      AppLogger.warning('FormatException while launching URI', error);
      return false;
    } on ArgumentError catch (error) {
      AppLogger.warning('ArgumentError while launching URI', error);
      return false;
    }
  }
}
