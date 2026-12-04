// C4 Level 2 — Container View (Structurizr DSL)
// Full workspace definition: workspace.dsl

workspace "MakeshTech Hub — Containers" {
    model {
        visitor = person "Portfolio Visitor" "Uses any modern desktop or mobile browser."
        cdn = softwareSystem "GitHub Pages Edge CDN" "Serves static gh-pages assets over HTTPS."
        targets = softwareSystem "External Project & Profile Targets" "GitHub, Play Store, LinkedIn, Email."

        hub = softwareSystem "MakeshTech Hub" "Flutter Web SPA with CSP hardening." {
            webShell = container "Web Shell & Bootstrap" "index.html, CSP, Referrer-Policy, manifest.json, flutter_bootstrap.js." "HTML5 / CSS / JS"
            flutterSpa = container "Portfolio Flutter SPA" "Material 3 MVVM portfolio compiled to WebAssembly + JS fallback." "Dart 3 / Flutter"
            googleFonts = container "Typography Assets" "Plus Jakarta Sans, Inter, and JetBrains Mono font runtime." "google_fonts"
        }

        visitor -> webShell "Requests https://makeshvineeth.github.io/" "HTTPS"
        cdn -> webShell "Delivers static HTML, Wasm, and JS" "HTTPS"
        webShell -> flutterSpa "Selects dart2wasm (Skwasm) or dart2js (CanvasKit)"
        flutterSpa -> googleFonts "Loads typography under CSP connect-src/font-src" "HTTPS"
        flutterSpa -> targets "Opens validated URLs via _blank / mailto:" "Browser API"
    }

    views {
        container hub "Containers" {
            include *
            autoLayout lr
        }
    }
}
