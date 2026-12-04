// C4 Level 4 — Deployment View (Structurizr DSL)
// Full workspace definition: workspace.dsl

workspace "MakeshTech Hub — Deployment" {
    model {
        developer = person "Maintainer" "Commits to master."
        ci = softwareSystem "GitHub Actions" "Runs flutter analyze, test, and build web --wasm."

        hub = softwareSystem "MakeshTech Hub" {
            webShell = container "Web Shell" "index.html + flutter_bootstrap.js" "HTML5"
            spa = container "Flutter Wasm/JS SPA" "main.dart.wasm + main.dart.js" "Flutter Web"
        }

        prod = deploymentEnvironment "Production" {
            deploymentNode "GitHub Pages Hosting" "gh-pages branch" "GitHub CDN" {
                infrastructureNode staticAssets "Pruned Static Bundle" "Excludes .symbols and .js.map files."
            }
            deploymentNode "Visitor Device Browser" "Desktop, Tablet, or Mobile" "Chrome / Firefox / Safari / Edge" {
                containerInstance webShell
                containerInstance spa
            }
        }

        developer -> ci "git push origin master"
        ci -> staticAssets "Publishes pruned build/web/"
        staticAssets -> webShell "Serves over HTTPS"
    }

    views {
        deployment hub "Production" "Deployment" {
            include *
            autoLayout lr
        }
    }
}
