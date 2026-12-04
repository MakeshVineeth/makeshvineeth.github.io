workspace "MakeshTech Hub" "Software engineering portfolio built with Flutter Web, MVVM, and WebAssembly." {

    !identifiers hierarchical

    model {
        visitor = person "Portfolio Visitor" "Recruiter, engineer, or open-source user browsing MakeshTech Hub."
        developer = person "Maintainer" "Publishes updates via GitHub and GitHub Actions."

        makeshTechHub = softwareSystem "MakeshTech Hub" "Responsive Flutter Web engineering portfolio showcasing applications and open-source tools." {
            webShell = container "Web Shell & PWA Bootstrap" "Static HTML5, CSP, SEO/OG tags, manifest, and flutter_bootstrap.js." "HTML5 / CSS / JS"
            portfolioSpa = container "Portfolio Flutter SPA" "Client-side Material 3 portfolio compiled to WebAssembly and JS fallback." "Flutter 3 / Dart 3" {
                homeView = component "PortfolioHomeView & Sections" "Sticky top bar, hero, category filter showcase, project cards, and footer." "Flutter Material UI"
                viewModel = component "PortfolioViewModel" "Manages category filtering, theme mode, and outbound link outcomes." "ChangeNotifier / Provider"
                domainCore = component "Domain Models & Security Policy" "Pure-Dart entities, sealed LaunchOutcome, and UrlSecurityPolicy." "Pure Dart 3"
                curatedRepo = component "CuratedPortfolioRepository" "Single source of truth for 7 flagship apps (6 Google Play + FluentPad) and 5 social links." "Dart Repository"
                launcherGateway = component "UrlLauncherGateway" "Validates and opens external HTTPS (_blank) and mailto URIs." "url_launcher"
            }
        }

        githubPages = softwareSystem "GitHub Pages CDN" "Serves the static WebAssembly and JS bundle over HTTPS." "External Hosting"
        githubActions = softwareSystem "GitHub Actions CI/CD" "Runs static analysis, tests, and Wasm builds on push to master." "External CI/CD"
        externalTargets = softwareSystem "Project & Profile Destinations" "GitHub repositories, Google Play Store listings, LinkedIn, and email clients." "External Systems"

        prodEnv = deploymentEnvironment "Production" {
            deploymentNode "Visitor Browser" "Modern browser with WasmGC/JS support" "Chrome / Safari / Firefox / Edge" {
                containerInstance webShell
                containerInstance portfolioSpa
            }
            deploymentNode "GitHub Pages Edge" "Static HTTPS hosting (gh-pages branch)" "GitHub Pages" {
                infrastructureNode cdn "Edge Static CDN" "Serves index.html, main.dart.wasm, main.dart.js, and assets."
            }
        }

        visitor -> makeshTechHub "Browses projects and opens links" "HTTPS"
        makeshTechHub -> externalTargets "Launches verified project and contact URLs" "HTTPS (_blank) / mailto:"
        developer -> githubActions "Pushes commits to master" "Git / HTTPS"
        githubActions -> githubPages "Deploys pruned Wasm + JS bundle" "gh-pages"
        githubPages -> webShell "Serves static shell and assets" "HTTPS"

        visitor -> webShell "Loads portfolio URL" "HTTPS"
        webShell -> portfolioSpa "Boots Skwasm/Wasm or CanvasKit/JS runtime"
        portfolioSpa -> externalTargets "Opens validated destination" "Browser Window API"

        homeView -> viewModel "Observes state & dispatches commands"
        viewModel -> domainCore "Evaluates UrlSecurityPolicy & LaunchOutcome"
        viewModel -> curatedRepo "Reads PortfolioSnapshot"
        viewModel -> launcherGateway "Delegates validated URI launch"
        curatedRepo -> domainCore "Returns immutable domain entities"
        launcherGateway -> domainCore "Returns sealed LaunchOutcome"
        launcherGateway -> externalTargets "Invokes url_launcher" "HTTPS / mailto:"
    }

    views {
        systemContext makeshTechHub "SystemContext" "C4 Level 1: System Context for MakeshTech Hub." {
            include *
            autoLayout lr
        }

        container makeshTechHub "Containers" "C4 Level 2: Container architecture of MakeshTech Hub." {
            include *
            autoLayout lr
        }

        component portfolioSpa "Components" "C4 Level 3: Clean MVVM component structure." {
            include *
            autoLayout tb
        }

        deployment makeshTechHub "Production" "Deployment" "C4 Level 4: GitHub Pages production deployment." {
            include *
            autoLayout lr
        }

        styles {
            element "Person" {
                shape Person
                background #0F172A
                color #FFFFFF
            }
            element "Software System" {
                background #2563EB
                color #FFFFFF
            }
            element "External Hosting" {
                background #0F766E
                color #FFFFFF
            }
            element "External CI/CD" {
                background #334155
                color #FFFFFF
            }
            element "External Systems" {
                background #64748B
                color #FFFFFF
            }
            element "Container" {
                background #1D4ED8
                color #FFFFFF
            }
            element "Component" {
                background #0369A1
                color #FFFFFF
            }
        }
    }
}
