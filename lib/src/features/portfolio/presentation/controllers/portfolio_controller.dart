import 'package:flutter/foundation.dart';

import '../../../../core/security/url_validator.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/portfolio_content.dart';
import '../../domain/repositories/portfolio_repository.dart';
import '../../domain/services/external_link_launcher.dart';

/// Presentation controller managing portfolio content and validated link opening.
class PortfolioController extends ChangeNotifier {
  PortfolioController({
    required PortfolioRepository repository,
    required ExternalLinkLauncher linkLauncher,
  }) : _repository = repository,
       _linkLauncher = linkLauncher,
       _content = repository.getPortfolioContent();

  final PortfolioRepository _repository;
  final ExternalLinkLauncher _linkLauncher;
  PortfolioContent _content;

  PortfolioContent get content => _content;

  /// Reloads portfolio content from the repository.
  void refresh() {
    _content = _repository.getPortfolioContent();
    notifyListeners();
  }

  /// Validates [rawUrl] against the allowlist and delegates launch if valid.
  Future<bool> openUrl(String rawUrl) async {
    if (rawUrl.trim().isEmpty) {
      return false;
    }
    final Uri? uri = UrlValidator.tryParseAllowed(rawUrl);
    if (uri == null) {
      AppLogger.warning('Blocked disallowed URL scheme or malformed URI.');
      return false;
    }
    return _linkLauncher.launch(uri);
  }
}
