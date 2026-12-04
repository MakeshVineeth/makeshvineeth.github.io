# Architecture & C4 Model

MakeshTech Hub follows the Flutter **UI / ViewModel / Repository / Service** MVVM architecture with strict pure-Dart isolation for `domain/` and `core/security/`.

## Structurizr DSL Sources

All four C4 views are modeled in [Structurizr DSL](https://structurizr.com/dsl):

- Full Workspace: [workspace.dsl](c4/workspace.dsl)
- Level 1 Context: [context.dsl](c4/context.dsl)
- Level 2 Container: [container.dsl](c4/container.dsl)
- Level 3 Component: [component.dsl](c4/component.dsl)
- Level 4 Deployment: [deployment.dsl](c4/deployment.dsl)

---

## C4 Level 1 — System Context

![C4 System Context Diagram](images/c4-context.png)

## C4 Level 2 — Container Diagram

![C4 Container Diagram](images/c4-container.png)

## C4 Level 3 — Component Diagram

![C4 Component Diagram](images/c4-component.png)

## C4 Level 4 — Deployment Diagram

![C4 Deployment Diagram](images/c4-deployment.png)
