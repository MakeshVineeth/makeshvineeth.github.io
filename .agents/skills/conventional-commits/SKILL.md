---
name: conventional-commits
description: Formats and validates git commit messages according to Conventional Commits 1.0.0 before committing or squashing changes in MakeshTech Hub. Use whenever preparing a commit, squashing a feature branch, or reviewing commit history.
---

# Conventional Commits 1.0.0 Skill

## Format

```text
<type>[optional (<scope>)][optional !]: <short imperative description>

[optional body explaining why, not how]

[optional footer(s): BREAKING CHANGE: ... / Refs: ...]
```

## Allowed Types

| Type | When to Use |
|---|---|
| `feat` | New user-facing feature, UI redesign, or capability |
| `fix` | Bug fix, layout overflow fix, or security patch |
| `refactor` | Architectural or internal code restructuring without behavior change |
| `docs` | Updates to `README.md`, `AGENTS.md`, `mkdocs.yml`, or `docs/` |
| `test` | Adding or updating unit, widget, architecture, or responsive tests |
| `chore` | Dependency updates, CI/CD workflows, tooling, or `gh-pages` deployment |
| `style` | Formatting (`dart format`) or lint-only fixes with no semantic change |

## Repository Scopes

Prefer one of: `portfolio`, `ui`, `architecture`, `security`, `web`, `docs`, `ci`, `deps`, `tests`.

## Rules

1. Keep the subject line ≤ 72 characters, lowercase after the colon, imperative mood (`add`, `redesign`, `fix`, not `added` or `fixes`), and no trailing period.
2. Separate subject from body with a blank line when a body is included.
3. For feature branches, squash intermediate WIP commits into one clean Conventional Commit before merging to `master`.
4. Always run `.agents/skills/pii-scan/SKILL.md`, `flutter analyze --fatal-infos`, and `flutter test` before committing.

## Examples

- `feat(portfolio): redesign UI with MVVM architecture, C4 PNGs, and MkDocs`
- `fix(security): reject query parameters in mailto URIs`
- `docs(architecture): update C4 Structurizr DSLs and PNG diagrams`
