import 'footer_link.dart';
import 'project.dart';

/// Aggregate domain model containing all static content rendered on the hub.
class PortfolioContent {
  const PortfolioContent({
    required this.appTitle,
    required this.headerMessages,
    required this.projectsSectionTitle,
    required this.projects,
    required this.footerLinks,
  });

  final String appTitle;
  final List<String> headerMessages;
  final String projectsSectionTitle;
  final List<Project> projects;
  final List<FooterLink> footerLinks;
}
