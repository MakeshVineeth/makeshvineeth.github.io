import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/models/share_outcome.dart';
import '../../domain/services/content_share_gateway.dart';

/// Cross-platform [ContentShareGateway] powered by `share_plus` with fallback.
class SharePlusGateway implements ContentShareGateway {
  /// Creates a [SharePlusGateway].
  const new();

  @override
  Future<ShareOutcome> shareContent(SharePayload payload) async {
    try {
      final ShareResult result = await SharePlus.instance.share(
        ShareParams(
          title: payload.title,
          subject: payload.subject,
          text: '${payload.text}\n${payload.url}',
        ),
      );
      return switch (result.status) {
        ShareResultStatus.success => const ShareCompleted(),
        ShareResultStatus.unavailable => const ShareCompleted(),
        ShareResultStatus.dismissed => const ShareDismissed(),
      };
    } catch (error) {
      try {
        await Clipboard.setData(ClipboardData(text: payload.url));
        return ShareCopiedFallback(payload.url);
      } catch (clipboardError) {
        return ShareFailed('$error · $clipboardError');
      }
    }
  }
}
