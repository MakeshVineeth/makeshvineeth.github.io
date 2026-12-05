import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/portfolio_snapshot.dart';
import '../../../../../domain/models/release_metadata.dart';
import '../../../../../domain/models/social_link.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../view_models/portfolio_view_model.dart';

/// Editorial dark-slate footer containing curated links and copyright notice.
class PortfolioFooterSection extends StatelessWidget {
  /// Creates a [PortfolioFooterSection].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioSnapshot snapshot = context.select(
      (PortfolioViewModel vm) => vm.snapshot,
    );
    final String brandName = snapshot.brandName;
    final ReleaseMetadata meta = snapshot.releaseMetadata;
    final List<SocialLink> links = snapshot.socialLinks;

    final List<SocialLink> navigableLinks = links
        .where((SocialLink link) => link.isNavigable)
        .toList(growable: false);
    final List<SocialLink> notices = links
        .where((SocialLink link) => !link.isNavigable)
        .toList(growable: false);

    return RepaintBoundary(
      child: ColoredBox(
        color: colors.footerBg,
        child: MaxWidthSection(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ExcludeSemantics(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/logos/makeshtech-logo.png',
                          width: 28,
                          height: 28,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Semantics(
                      header: true,
                      child: Text(
                        brandName,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(color: colors.footerText),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Engineering clean Android, Web, and Windows software with Flutter & .NET.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.footerMuted),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: navigableLinks
                      .map(
                        (SocialLink link) =>
                            _FooterActionButton(link: link, colors: colors),
                      )
                      .toList(growable: false),
                ),
                const SizedBox(height: 20),
                Divider(
                  height: 1,
                  color: colors.footerMuted.withValues(alpha: 0.25),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    for (final SocialLink notice in notices)
                      Text(
                        notice.kind == SocialLinkKind.copyright
                            ? '© ${DateTime.now().year} ${notice.label}'
                            : notice.label,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.footerMuted, fontSize: 13),
                      ),
                    Text(
                      '· Site updated ${meta.siteUpdatedLabel} (v${meta.siteVersion}) · Resume ${meta.resumeUpdatedLabel}',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colors.footerMuted, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'All company, university, and product logos displayed are trademarks of their respective owners and are used solely for identification; MakeshTech claims no ownership or authorship of third-party marks.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.footerMuted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterActionButton extends StatelessWidget {
  final SocialLink link;
  final PortfolioColors colors;

  const new({required this.link, required this.colors});

  IconData _iconForKind(SocialLinkKind kind) {
    return switch (kind) {
      SocialLinkKind.email => Icons.mail_outline_rounded,
      SocialLinkKind.privacy => Icons.shield_outlined,
      SocialLinkKind.playStore => Icons.shop_outlined,
      SocialLinkKind.linkedIn => Icons.work_outline_rounded,
      SocialLinkKind.x => Icons.alternate_email_rounded,
      SocialLinkKind.github => Icons.code_rounded,
      SocialLinkKind.copyright => Icons.copyright_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final String hint = link.kind == SocialLinkKind.email
        ? 'Opens email client'
        : 'Opens external link';

    return Semantics(
      hint: hint,
      child: TextButton.icon(
        onPressed: () => unawaited(
          context.read<PortfolioViewModel>().openExternalLink(link.url),
        ),
        style: TextButton.styleFrom(
          foregroundColor: colors.footerText,
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: colors.footerMuted.withValues(alpha: 0.28)),
          ),
        ),
        icon: ExcludeSemantics(child: Icon(_iconForKind(link.kind), size: 16)),
        label: Text(link.label),
      ),
    );
  }
}
