---
name: pii-scan
description: Scans tracked and staged repository files for accidentally committed PII (private emails, phone numbers, physical addresses, SSNs) and secrets (API keys, tokens, private keys, local machine paths). Run before every commit or push.
---

# PII & Secrets Scan Skill

## Workflow

Run this scan before staging or committing changes in `makeshvineeth.github.io`:

1. **Scan source, docs, web, and workflows for secrets & private keys**:
   - Windows PowerShell:
     ```powershell
     $files = Get-ChildItem -Path lib, test, web, docs, .github, .agents, AGENTS.md, CLAUDE.md, mkdocs.yml, pubspec.yaml, README.md -Recurse -File |
       Where-Object { $_.Extension -in '.dart','.html','.json','.yaml','.yml','.md','.txt','.dsl' }
     Select-String -Path $files -Pattern 'AIza[0-9A-Za-z\-_]{35}|sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]+|AKIA[0-9A-Z]{16}|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----|password\s*[:=]|secret\s*[:=]'
     ```
   - POSIX / Bash:
     ```bash
     grep -rnE "AIza[0-9A-Za-z\-_]{35}|sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]+|AKIA[0-9A-Z]{16}|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----" lib test web docs .github .agents AGENTS.md CLAUDE.md mkdocs.yml pubspec.yaml README.md
     ```

2. **Scan for unexpected PII (emails, phone numbers, local user paths)**:
   - Windows PowerShell:
     ```powershell
     Select-String -Path $files -Pattern '[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}|C:\\Users\\|/Users/|[0-9]{3}-[0-9]{2}-[0-9]{4}'
     ```

3. **Verify against Public Portfolio Allowlist**:
   - The only intentionally public email permitted in `curated_portfolio_repository.dart` and its corresponding unit/widget tests is `mailto:makeshvineeth9@gmail.com`.
   - Any other email address, private token, phone number, or local machine path (`C:\Users\...`) MUST be removed before committing.

4. **Verify `.gitignore` Coverage**:
   - Confirm `.gitignore` excludes `*.jks`, `*.keystore`, `*.p12`, `*.key`, `key.properties`, `local.properties`, `.env`, `.env.*`, `*.symbols`, `*.js.map`, `coverage/`, `.widget_preview/`, and `/build/`.
