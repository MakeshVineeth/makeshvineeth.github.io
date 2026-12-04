// C4 Level 1 — System Context View (Structurizr DSL)
// Full workspace definition: workspace.dsl

workspace "MakeshTech Hub — System Context" {
    model {
        visitor = person "Portfolio Visitor" "Recruiter, engineer, or open-source user."
        developer = person "Maintainer" "Pushes updates to GitHub master."
        hub = softwareSystem "MakeshTech Hub" "Flutter Web engineering portfolio."
        github = softwareSystem "GitHub Pages & Repos" "Static CDN and source code repositories."
        playStore = softwareSystem "Google Play Store" "Published Android applications."
        social = softwareSystem "LinkedIn & Mail Client" "Professional profile and mailto contact."

        visitor -> hub "Browses curated projects and filters" "HTTPS"
        developer -> github "Pushes source and triggers CI" "Git / HTTPS"
        hub -> github "Opens repos and web demos" "HTTPS (_blank)"
        hub -> playStore "Opens Play Store app listings" "HTTPS (_blank)"
        hub -> social "Opens LinkedIn or mailto contact" "HTTPS / mailto:"
    }

    views {
        systemContext hub "SystemContext" {
            include *
            autoLayout lr
        }
    }
}
