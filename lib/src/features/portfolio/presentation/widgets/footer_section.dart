import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/footer_link.dart';
import '../controllers/portfolio_controller.dart';

/// Dark charcoal horizontal footer bar matching exact spacing, typography,
/// and link behavior while rendering non-clickable copyright text safely.
class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  static const TextStyle _labelStyle = TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: AppConstants.footerFontSize,
    color: AppConstants.foregroundColor,
  );

  @override
  Widget build(BuildContext context) {
    final List<FooterLink> links = context.select(
      (PortfolioController controller) => controller.content.footerLinks,
    );

    return Container(
      color: AppConstants.footerBackground,
      padding: const EdgeInsets.all(AppConstants.footerPadding),
      child: ListView.builder(
        scrollCacheExtent: const ScrollCacheExtent.pixels(2000),
        scrollDirection: Axis.horizontal,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        itemCount: links.length,
        itemBuilder: (BuildContext context, int index) {
          return _FooterItem(link: links[index], labelStyle: _labelStyle);
        },
      ),
    );
  }
}

class _FooterItem extends StatelessWidget {
  const _FooterItem({required this.link, required this.labelStyle});

  final FooterLink link;
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    final Widget label = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: Text(link.label, style: labelStyle),
    );

    if (!link.isClickable) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: label,
        ),
      );
    }

    return Semantics(
      link: true,
      label: link.label,
      child: TextButton(
        style: TextButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () => unawaited(
          context.read<PortfolioController>().openUrl(link.url),
        ),
        child: label,
      ),
    );
  }
}
