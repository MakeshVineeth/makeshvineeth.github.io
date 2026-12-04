import '../entities/portfolio_content.dart';

/// Contract for loading portfolio content without coupling domain to data sources.
abstract interface class PortfolioRepository {
  PortfolioContent getPortfolioContent();
}
