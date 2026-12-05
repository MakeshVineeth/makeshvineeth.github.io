import '../models/share_outcome.dart';

/// Gateway abstraction for sharing portfolio links and resumes across platforms.
abstract interface class ContentShareGateway {
  /// Shares [payload] via the host platform share sheet or clipboard fallback.
  Future<ShareOutcome> shareContent(SharePayload payload);
}
