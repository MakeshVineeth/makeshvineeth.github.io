// C4 Level 3 — Component View (Structurizr DSL)
// Full workspace definition: workspace.dsl

workspace "MakeshTech Hub — Components" {
    model {
        targets = softwareSystem "External Targets" "Verified HTTPS and mailto destinations."

        portfolioSpa = container "Portfolio Flutter SPA" "Feature-first MVVM layered application." {
            topBarHero = component "PortfolioHomeView, TopBar & Hero" "Sticky navigation, theme toggle, hero CTA, and typewriter tagline." "Flutter UI"
            showcaseFooter = component "ProjectsShowcaseSection & Footer" "Category filter chips, 1/2/3-col grid, cards, and footer." "Flutter UI"
            viewModel = component "PortfolioViewModel" "ChangeNotifier managing category filter, theme mode, and link commands." "Provider / MVVM"
            domain = component "Domain Models & Interfaces" "ProjectCategory, ProjectEntry, SocialLink, PortfolioSnapshot, LaunchOutcome." "Pure Dart"
            security = component "UrlSecurityPolicy" "Pure-Dart https & mailto allowlist and sanitization." "Pure Dart"
            repository = component "CuratedPortfolioRepository" "Provides immutable curated portfolio snapshot." "Data Layer"
            gateway = component "UrlLauncherGateway" "Executes platform launchUrl with _blank isolation." "url_launcher"
        }

        topBarHero -> viewModel "Reads snapshot & toggles theme"
        showcaseFooter -> viewModel "Selects ProjectCategory & triggers openExternalLink"
        viewModel -> security "Validates raw URL via parseAllowedUri"
        viewModel -> repository "Loads PortfolioSnapshot"
        viewModel -> gateway "Delegates validated Uri"
        repository -> domain "Constructs domain models"
        gateway -> domain "Returns sealed LaunchOutcome"
        gateway -> targets "Opens external browser tab or mail client" "HTTPS / mailto:"
    }

    views {
        component portfolioSpa "Components" {
            include *
            autoLayout tb
        }
    }
}
