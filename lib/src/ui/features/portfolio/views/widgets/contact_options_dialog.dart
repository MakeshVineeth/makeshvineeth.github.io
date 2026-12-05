import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/release_metadata.dart';
import '../../../../../domain/models/share_outcome.dart';
import '../../../../../domain/models/social_link.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/share_feedback_snackbar.dart';
import '../../view_models/portfolio_view_model.dart';

/// Modal contact selector presenting Email, LinkedIn, X, and GitHub channels.
class ContactOptionsDialog extends StatefulWidget {
  /// ViewModel used to open validated external contact links.
  final PortfolioViewModel viewModel;

  /// Creates a [ContactOptionsDialog].
  const new({required this.viewModel, super.key});

  /// Opens the contact channels dialog for the portfolio visitor.
  static Future<void> show(
    BuildContext context, {
    required PortfolioViewModel viewModel,
  }) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) =>
          ContactOptionsDialog(viewModel: viewModel),
    );
  }

  @override
  State<ContactOptionsDialog> createState() => _ContactOptionsDialogState();
}

class _ContactOptionsDialogState extends State<ContactOptionsDialog> {
  bool _copiedEmail = false;

  Future<void> _copyEmail(String rawMailto) async {
    final String address = rawMailto.replaceFirst('mailto:', '');
    await Clipboard.setData(ClipboardData(text: address));
    if (!mounted) {
      return;
    }
    setState(() => _copiedEmail = true);
  }

  Future<void> _sharePortfolioLink() async {
    final ShareOutcome outcome = await widget.viewModel.sharePortfolio();
    if (mounted) {
      showShareFeedback(context, outcome);
    }
  }

  List<_ContactChannel> _buildChannels() {
    final List<SocialLink> links = widget.viewModel.snapshot.socialLinks;
    final List<_ContactChannel> channels = <_ContactChannel>[];
    for (final SocialLink link in links) {
      final _ContactChannel? channel = switch (link.kind) {
        SocialLinkKind.email => _ContactChannel(
          id: 'email',
          title: 'Email',
          subtitle: link.url.replaceFirst('mailto:', ''),
          url: link.url,
          icon: Icons.mail_outline_rounded,
          canCopyEmail: true,
        ),
        SocialLinkKind.linkedIn => _ContactChannel(
          id: 'linkedin',
          title: 'LinkedIn',
          subtitle: 'linkedin.com/in/makeshvineeth',
          url: link.url,
          icon: Icons.work_outline_rounded,
        ),
        SocialLinkKind.x => _ContactChannel(
          id: 'x',
          title: 'X (Twitter)',
          subtitle: '@makesh_vineeth',
          url: link.url,
          icon: Icons.alternate_email_rounded,
        ),
        SocialLinkKind.github => _ContactChannel(
          id: 'github',
          title: 'GitHub',
          subtitle: 'github.com/MakeshVineeth',
          url: link.url,
          icon: Icons.code_rounded,
        ),
        _ => null,
      };
      if (channel != null) {
        channels.add(channel);
      }
    }
    final ReleaseMetadata meta = widget.viewModel.snapshot.releaseMetadata;
    channels.add(
      _ContactChannel(
        id: 'resume',
        title: 'Resume (PDF)',
        subtitle: '${meta.resumeFileName} · Updated ${meta.resumeUpdatedLabel}',
        url: meta.resumeDownloadUrl,
        icon: Icons.download_rounded,
      ),
    );
    return channels;
  }

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles styles = PortfolioTextStyles.of(context);
    final List<_ContactChannel> channels = _buildChannels();

    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: colors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('GET IN TOUCH', style: styles.monoKicker),
                          const SizedBox(height: 4),
                          Semantics(
                            header: true,
                            child: Text(
                              'Connect with Vineeth Makesh',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: colors.inkPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const ValueKey<String>('contact-dialog-close'),
                      tooltip: 'Close contact options',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close_rounded, color: colors.inkPrimary),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose a preferred channel to reach out or share this profile.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                for (int i = 0; i < channels.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ContactChannelTile(
                      channel: channels[i],
                      colors: colors,
                      copiedEmail: _copiedEmail,
                      onTap: () => unawaited(
                        widget.viewModel.openExternalLink(channels[i].url),
                      ),
                      onCopyEmail: channels[i].canCopyEmail
                          ? () => unawaited(_copyEmail(channels[i].url))
                          : null,
                    ),
                  ),
                _ContactChannelTile(
                  channel: _ContactChannel(
                    id: 'share-portfolio',
                    title: 'Share Portfolio',
                    subtitle:
                        widget.viewModel.snapshot.releaseMetadata.portfolioUrl,
                    url: widget.viewModel.snapshot.releaseMetadata.portfolioUrl,
                    icon: Icons.share_rounded,
                  ),
                  colors: colors,
                  copiedEmail: _copiedEmail,
                  onTap: () => unawaited(_sharePortfolioLink()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactChannel {
  final String id;
  final String title;
  final String subtitle;
  final String url;
  final IconData icon;
  final bool canCopyEmail;

  const new({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.url,
    required this.icon,
    this.canCopyEmail = false,
  });
}

class _ContactChannelTile extends StatelessWidget {
  final _ContactChannel channel;
  final PortfolioColors colors;
  final bool copiedEmail;
  final VoidCallback onTap;
  final VoidCallback? onCopyEmail;

  const new({
    required this.channel,
    required this.colors,
    required this.copiedEmail,
    required this.onTap,
    this.onCopyEmail,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colors.surfaceMuted,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: ValueKey<String>('contact-option-${channel.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.badgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(channel.icon, size: 20, color: colors.badgeText),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      channel.title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontSize: 15, color: colors.inkPrimary),
                    ),
                    Text(
                      channel.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontSize: 13, color: colors.inkSecondary),
                    ),
                  ],
                ),
              ),
              if (onCopyEmail != null) ...<Widget>[
                IconButton(
                  key: const ValueKey<String>('contact-copy-email'),
                  tooltip: copiedEmail ? 'Email copied' : 'Copy email address',
                  onPressed: onCopyEmail,
                  icon: Icon(
                    copiedEmail ? Icons.check_rounded : Icons.copy_rounded,
                    size: 18,
                    color: copiedEmail ? colors.accent : colors.inkPrimary,
                  ),
                  style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                ),
              ],
              ExcludeSemantics(
                child: Icon(
                  Icons.arrow_outward_rounded,
                  size: 18,
                  color: colors.inkSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
