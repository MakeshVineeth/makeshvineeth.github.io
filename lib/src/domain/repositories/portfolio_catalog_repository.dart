import '../models/portfolio_snapshot.dart';

/// Contract for loading the curated portfolio catalog.
abstract interface class PortfolioCatalogRepository {
  /// Returns the immutable [PortfolioSnapshot] to display.
  PortfolioSnapshot loadPortfolio();
}
