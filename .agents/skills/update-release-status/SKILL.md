---
name: update-release-status
description: Updates the application version, website release timestamp, and public PDF resume link/freshness metadata from Google Drive before releasing MakeshTech Hub. Use before every commit or deployment that ships code, resume, or project updates.
---

# Update Release Status & Resume Link Skill

## Workflow

Follow these steps whenever publishing a new portfolio build or refreshing resume metadata:

1. **Sync Site Version & Release Date**:
   - Bump `version` in `pubspec.yaml` (`X.Y.Z+N`) and update `CACHE_NAME` in `web/sw.js` (e.g., `'makeshtech-hub-vX-Y-Z'`).
   - Update `ReleaseMetadata.siteVersion` and `ReleaseMetadata.siteUpdatedLabel` (formatted as `MMM d, yyyy`, e.g., `Dec 5, 2026`) in `lib/src/data/repositories/curated_portfolio_repository.dart`.
2. **Safely Resolve the Latest Public PDF Resume from Google Drive**:
   - Inspect the current `resumeViewUrl` file ID in `curated_portfolio_repository.dart` with `gdrive readonly info <FILE_ID> --json` to read its `parents` folder ID.
   - List files inside that folder using `gdrive readonly ls <PARENT_FOLDER_ID> --json`.
   - **Strict Filter Rules (NEVER download or expose source files blindly)**:
     - Include **only** entries where:
       1. `mimeType == "application/pdf"`
       2. `name` matches `Vineeth_Makesh_Resume_*.pdf` (exclude `.typ`, `.tex`, drafts, or temporary files)
       3. `permissions` / `shared` confirms public link access (`type == "anyone"` with `role == "reader"`).
   - Pick the newest matching PDF by `modifiedTime`.
   - Update `ReleaseMetadata` in `curated_portfolio_repository.dart` with:
     - `resumeFileName`: exact matching PDF filename
     - `resumeUpdatedLabel`: formatted `modifiedTime` (`MMM d, yyyy`)
     - `resumeViewUrl`: `https://drive.google.com/file/d/<FILE_ID>/view?usp=drivesdk`
     - `resumeDownloadUrl`: `https://drive.google.com/uc?export=download&id=<FILE_ID>`
     - Regenerate high-DPI `assets/resume/resume-page-*.webp` previews from the downloaded PDF whenever the resume updates so the in-app PDF viewer stays synced.
   - **Privacy Rule**: Never commit private Google Drive folder IDs or personal email addresses outside the `mailto:makeshvineeth9@gmail.com` allowlist.
3. **Verify**:
   - Run `.agents/skills/pii-scan/SKILL.md` across all tracked files.
   - Run `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze --fatal-infos`, `flutter test --coverage`, and `flutter build web --release --wasm`.
