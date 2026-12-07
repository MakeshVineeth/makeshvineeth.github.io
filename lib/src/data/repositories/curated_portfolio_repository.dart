import '../../domain/models/career_milestone.dart';
import '../../domain/models/certification_entry.dart';
import '../../domain/models/org_achievement.dart';
import '../../domain/models/portfolio_snapshot.dart';
import '../../domain/models/project_category.dart';
import '../../domain/models/project_entry.dart';
import '../../domain/models/project_screenshot.dart';
import '../../domain/models/recruiter_preferences.dart';
import '../../domain/models/release_metadata.dart';
import '../../domain/models/skill_category_group.dart';
import '../../domain/models/social_link.dart';
import '../../domain/repositories/portfolio_catalog_repository.dart';

/// Static repository serving MakeshTech Hub's curated releases and credentials.
class CuratedPortfolioRepository implements PortfolioCatalogRepository {
  /// Creates a [CuratedPortfolioRepository].
  const CuratedPortfolioRepository();

  @override
  PortfolioSnapshot loadPortfolio() {
    return const PortfolioSnapshot(
      appTitle: 'MakeshTech Hub',
      brandName: 'MakeshTech',
      eyebrowLabel: 'Software engineering portfolio',
      headline: 'MakeshTech Hub',
      subtitle: 'Production Google Play releases, engineering calculators, and Open-Source Flutter & Windows apps built with clean architecture.',
      engineerName: 'Vineeth Makesh',
      careerSummary: 'Software engineer with nearly 4 years at Saxo Bank shipping multi-region fintech systems across Europe, Asia, and Australia — from regulatory platforms built from scratch to real-time Kafka pipelines on Kubernetes. Daily stack spans .NET, SQL, Flutter, A2UI/AG-UI, Claude Code, MCP servers, spec-driven development, OpenTelemetry/Grafana, Veracode, and Helm, alongside 6 Flutter apps on Google Play.',
      taglineMessages: <String>[
        'Welcome to MakeshTech Hub.',
        'Explore our production Google Play & Open-Source Flutter apps.',
        'Built for engineers, surveyors, and everyday utility.',
      ],
      releaseMetadata: ReleaseMetadata(
        siteVersion: '9.9.3',
        siteUpdatedLabel: 'Dec 7, 2026',
        resumeFileName: 'Vineeth_Makesh_Resume_Dec-2026.pdf',
        resumeUpdatedLabel: 'Dec 7, 2026',
        resumeViewUrl: 'https://drive.google.com/file/d/1Si49D9aR2pH8hxyOLL2Ic5-xGac5wHsq/view?usp=drivesdk',
        resumeDownloadUrl: 'https://drive.google.com/uc?export=download&id=1Si49D9aR2pH8hxyOLL2Ic5-xGac5wHsq',
        portfolioUrl: 'https://makeshvineeth.github.io/',
        resumePreviewPages: <String>['assets/resume/resume-page-1.webp'],
      ),
      projects: <ProjectEntry>[
        ProjectEntry(
          id: 'sccl-logging',
          title: 'SCCL Logging',
          summary: 'Field-to-cloud geophysical GP logging tool built for exploration geophysicists to capture and retrieve operational logistics.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.sccl_logging',
          primaryCategory: ProjectCategory.engineering,
          categories: <ProjectCategory>{ProjectCategory.engineering},
          tags: <String>['Flutter', 'Cloud', 'Geophysics'],
          platformLabel: 'Play Store',
          lastUpdatedLabel: 'Nov 28, 2026',
          lastUpdatedSortKey: 20261128,
          impactRank: 4,
          lightScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/sccl-logging-light-01.webp',
              caption: 'Tablet borehole logging form with validation and area picker',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/sccl-logging-light-02.webp',
              caption: 'Two-column searchable Cloud Firestore logging history',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/sccl-logging-light-03.webp',
              caption:
                  'Desktop & Chromebook workspace layout with navigation rail',
            ),
          ],
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/sccl-logging-dark-01.webp',
              caption:
                  'Dark export summary with date range filters and live totals',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/sccl-logging-dark-02.webp',
              caption: 'Low-glare dark borehole logging form for field work',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/sccl-logging-dark-03.webp',
              caption: 'Dark multi-column history explorer with search',
            ),
          ],
        ),
        ProjectEntry(
          id: 'contourgen',
          title: 'ContourGen: Survey Contour Map',
          summary: 'Survey contour map generator building TIN and Delaunay surfaces from Excel data with DXF, AutoLISP, and Civil 3D export.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.survey_contour_generator',
          primaryCategory: ProjectCategory.engineering,
          categories: <ProjectCategory>{
            ProjectCategory.engineering,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'TIN/Delaunay', 'DXF Export'],
          platformLabel: 'Play Store',
          secondaryUrl:
              'https://github.com/MakeshVineeth/survey-contour-generator',
          secondaryLabel: 'GitHub',
          isFeatured: true,
          lastUpdatedLabel: 'Nov 27, 2026',
          lastUpdatedSortKey: 20261127,
          impactRank: 1,
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/contourgen-dark-01.webp',
              caption:
                  'Interactive TIN & contour canvas with borehole elevations',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/contourgen-dark-02.webp',
              caption: 'Terrain slope overview and live Delaunay visualizer',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/contourgen-dark-03.webp',
              caption: 'AutoLISP, Civil 3D, DXF R12, and PNG export dialog',
            ),
          ],
        ),
        ProjectEntry(
          id: 'calculator-lite',
          title: 'Calculator Lite',
          summary: 'Fast, privacy-focused Open-Source calculator with Calculator, History, and live Currency Conversion tabs.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.calculator_lite',
          primaryCategory: ProjectCategory.utilities,
          categories: <ProjectCategory>{
            ProjectCategory.utilities,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'Open-Source', 'Currency'],
          platformLabel: 'Play Store',
          secondaryUrl: 'https://github.com/MakeshVineeth/calculator_lite',
          secondaryLabel: 'GitHub',
          isFeatured: true,
          lastUpdatedLabel: 'Nov 27, 2026',
          lastUpdatedSortKey: 20261127,
          impactRank: 2,
          lightScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/calculator-lite-light-01.webp',
              caption:
                  'Unified 8-column scientific keypad on widescreen tablets',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/calculator-lite-light-02.webp',
              caption: 'Live exchange rates across 180+ world currencies',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/calculator-lite-light-03.webp',
              caption:
                  'Searchable calculation history with Excel (.xlsx) export',
            ),
          ],
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/calculator-lite-dark-01.webp',
              caption: 'True AMOLED dark scientific keypad in landscape',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/calculator-lite-dark-02.webp',
              caption: 'Dark blurred currency selector with country flags',
            ),
          ],
        ),
        ProjectEntry(
          id: 'solid-color-fills',
          title: 'Solid Color Fills',
          summary: 'Minimal Open-Source wallpaper utility to craft and apply custom solid colors to Home and Lock screens.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.solid_color_fills',
          primaryCategory: ProjectCategory.utilities,
          categories: <ProjectCategory>{
            ProjectCategory.utilities,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'Open-Source', 'Wallpapers'],
          platformLabel: 'Play Store',
          secondaryUrl: 'https://github.com/MakeshVineeth/solid_color_fills',
          secondaryLabel: 'GitHub',
          lastUpdatedLabel: 'Nov 27, 2026',
          lastUpdatedSortKey: 20261127,
          impactRank: 3,
          lightScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/solid-color-fills-light-01.webp',
              caption: 'Adaptive tablet collections grid with live search',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/solid-color-fills-light-02.webp',
              caption: 'Large-screen 4-column wallpaper swatch library',
            ),
          ],
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/solid-color-fills-dark-01.webp',
              caption: 'True AMOLED dark collections browser',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/solid-color-fills-dark-02.webp',
              caption: 'Material tone studio with instant color swatches',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/solid-color-fills-dark-03.webp',
              caption: 'Infinite random solid-color feed in dark theme',
            ),
          ],
        ),
        ProjectEntry(
          id: 'rpw-line-balancing',
          title: 'Calculate RPW: Line Balancing',
          summary: 'Offline assembly line balancing calculator using the Helgeson-Birnie Ranked Positional Weight (RPW) method for Android, Web, and Desktop.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.rpw',
          primaryCategory: ProjectCategory.engineering,
          categories: <ProjectCategory>{
            ProjectCategory.engineering,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'RPW Method', 'Offline'],
          platformLabel: 'Play Store',
          secondaryUrl:
              'https://makeshvineeth.github.io/ranked_positional_weight_method',
          secondaryLabel: 'Web App',
          isFeatured: true,
          lastUpdatedLabel: 'Nov 24, 2026',
          lastUpdatedSortKey: 20261124,
          impactRank: 5,
          lightScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-light-01.webp',
              caption:
                  'Two-pane tablet view for inputs and balanced workstations',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-light-02.webp',
              caption: 'Offline help guide and RPW engineering definitions',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-light-03.webp',
              caption: 'Mobile workstation results and efficiency summary',
            ),
          ],
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-dark-01.webp',
              caption:
                  'High-contrast dark tablet mode with one-tap report export',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-dark-02.webp',
              caption: 'Dark Material 3 results summary on mobile',
            ),
          ],
        ),
        ProjectEntry(
          id: 'flutter-clock',
          title: 'Flutter Clock',
          summary: 'Online world clock displaying real-time global time zones and corresponding country flags via WorldTimeAPI.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.clock',
          primaryCategory: ProjectCategory.utilities,
          categories: <ProjectCategory>{
            ProjectCategory.utilities,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'WorldTimeAPI', 'Open-Source'],
          platformLabel: 'Play Store',
          secondaryUrl: 'https://github.com/MakeshVineeth/world_clock',
          secondaryLabel: 'GitHub',
          lastUpdatedLabel: 'Nov 21, 2026',
          lastUpdatedSortKey: 20261121,
          impactRank: 6,
          lightScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/flutter-clock-light-01.webp',
              caption: 'Daytime sunset lake scene with bold tabular numerals',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/flutter-clock-light-02.webp',
              caption: 'Searchable global timezone list with crisp SVG country flags',
            ),
          ],
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/flutter-clock-dark-01.webp',
              caption: 'Starry mountain nightstand display after sunset',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/flutter-clock-dark-02.webp',
              caption: 'High-contrast dark world clock across time zones',
            ),
          ],
        ),
        ProjectEntry(
          id: 'fluent-pad',
          title: 'FluentPad',
          summary: 'Lightweight modern notepad application built with C# and Universal Windows Platform (UWP).',
          url: 'https://github.com/MakeshVineeth/FluentPad',
          primaryCategory: ProjectCategory.utilities,
          categories: <ProjectCategory>{
            ProjectCategory.utilities,
            ProjectCategory.openSource,
          },
          tags: <String>['C#', 'UWP', 'Desktop'],
          platformLabel: 'GitHub',
          lastUpdatedLabel: 'Dec 15, 2022',
          lastUpdatedSortKey: 20221215,
          impactRank: 7,
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/fluent-pad-dark-01.webp',
              caption:
                  'Fluent Design UWP Notepad interface in dark Acrylic mode',
              alignTop: true,
            ),
          ],
        ),
      ],
      careerMilestones: <CareerMilestone>[
        CareerMilestone(
          id: 'saxo-senior-associate',
          yearMarker: '2026',
          eraShortLabel: 'Sr. Associate',
          periodLabel: 'Jul 2026 – Present',
          organization: 'Saxo Bank',
          organizationSubtitle:
              'Danish licensed fintech bank · Gurugram, India',
          organizationUrl: 'https://www.home.saxo/',
          logoAssetPath: 'assets/logos/saxo-bank.png',
          roleTitle: 'Senior Associate Software Developer',
          officialTitle: 'Software Engineer · Regulatory Reporting',
          promotionBadge: 'Promoted · Jul 2026',
          summary: 'Leading BDRC regulatory architecture modernization, CRS monolith decomposition, AI Studio automation, and enterprise security governance.',
          highlights: <String>[
            'Rebuilt BDRC (queried by the Dutch Ministry of Justice), replacing SSIS, Windows VMs, and Tomcat with **Kafka-fed staging tables**, a **nightly Kubernetes CronJob**, and **self-authored Helm charts**.',
            'Exposed a dedicated hostname behind **SSO & SailPoint governance**, passing external **DNV penetration testing with zero findings**.',
            'Cut CRS monolith CI build from **1h 45m to under 30 min (15 min best case)** by eliminating test-discovery stalls with tuned **`.runsettings`** while **decomposing 72+ projects**.',
            'Built an internal **AI Studio** converting multi-format specs, scanning PII, publishing to **Confluence**, and filing **Azure DevOps stories**.',
            'Maintained clean **Veracode, Sysdig, and SonarQube** compliance via CVE patching, **Docker base-image upgrades**, area-level **RenovateBot (automerge & grouped rules)**, and a PowerShell Delinea Secret Server tool.',
          ],
          kind: CareerMilestoneKind.work,
          startYear: 2026,
          startMonth: 7,
        ),
        CareerMilestone(
          id: 'saxo-associate',
          yearMarker: '2025',
          eraShortLabel: 'Associate',
          periodLabel: 'Jul 2025 – Jun 2026',
          organization: 'Saxo Bank',
          organizationSubtitle:
              'Danish licensed fintech bank · Gurugram, India',
          organizationUrl: 'https://www.home.saxo/',
          logoAssetPath: 'assets/logos/saxo-bank.png',
          roleTitle: 'Associate Software Developer',
          officialTitle: 'Software Engineer · Platform & Streaming',
          promotionBadge: 'Promoted · Jul 2025',
          summary: 'Engineered high-throughput .NET 10 Kafka workers, launched the team’s first FluxCD pre-production environments, and sped up regulatory grids.',
          highlights: <String>[
            'Built a **.NET 10 Kafka worker across 7 real-time topics** rewriting **4 SQL stored procedures** into **streaming LINQ C# processors** with **column-level verification** and Protobuf SlimRecord deserialization (**100 MB → 10 MB**).',
            'Launched the team’s **first pre-production environments** (monthly swapping servers) with **FluxCD Kustomizations** and PowerShell installers.',
            'Reduced Common Dashboard UI load across **14+ regulatory authorities** (spanning **millions of daily records**) from **30+ s timeouts to sub-second** via SQL Query Store indexing, caching, parallel calls, and **keyset pagination**.',
            'Built the **KDE3 regulatory module** from scratch in **one sprint** (**XSD-driven XML pipeline**, feature-flagged mock data).',
          ],
          kind: CareerMilestoneKind.work,
          startYear: 2025,
          startMonth: 7,
          endYear: 2026,
          endMonth: 6,
        ),
        CareerMilestone(
          id: 'saxo-junior-developer',
          yearMarker: '2023',
          eraShortLabel: 'Junior Dev',
          periodLabel: 'Jul 2023 – Jun 2025',
          organization: 'Saxo Bank',
          organizationSubtitle:
              'Danish licensed fintech bank · Gurugram, India',
          organizationUrl: 'https://www.home.saxo/',
          logoAssetPath: 'assets/logos/saxo-bank.png',
          roleTitle: 'Junior Software Developer',
          officialTitle: 'Software Engineer · Global Compliance',
          promotionBadge: 'Full-Time · Jul 2023',
          summary: 'Architected the SFTR regulatory reporting platform from scratch and delivered compliance releases across five global jurisdictions.',
          highlights: <String>[
            'Architected SFTR from **0 → 1**: **.NET Core AKS microservice**, OpenAPI gateway to **gRPC backend**, and **4-screen OutSystems UI** with full audit trail.',
            'Shipped compliance releases across **5 global jurisdictions** including **~1,000 JFSA backloaded positions**, EMIR Refit, HKMA, ASIC, and MiFID.',
            'Upgraded services from **.NET 6 → .NET 8**, adopted **Central Package Management across 10+ projects**, and moved gRPC TLS certs to the OS store with **DNS-based failover**.',
            'Achieved **zero Veracode findings** for DORA readiness, migrated remaining **WinForms apps to OutSystems**, and rolled out section-level **OutSystems RBAC** with **OAuth token handling**.',
          ],
          kind: CareerMilestoneKind.work,
          startYear: 2023,
          startMonth: 7,
          endYear: 2025,
          endMonth: 6,
        ),
        CareerMilestone(
          id: 'saxo-intern',
          yearMarker: '2023',
          eraShortLabel: 'Intern',
          periodLabel: 'Jan 2023 – Jun 2023',
          organization: 'Saxo Bank',
          organizationSubtitle:
              'Danish licensed fintech bank · Gurugram, India',
          organizationUrl: 'https://www.home.saxo/',
          logoAssetPath: 'assets/logos/saxo-bank.png',
          roleTitle: 'Software Engineering Intern',
          officialTitle: 'Student Intern · Regulatory Tech',
          summary: 'Pioneered OutSystems low-code adoption for the regulatory reporting department, replacing legacy React and WinForms tooling.',
          highlights: <String>[
            'Built **20+ reusable OutSystems blocks** forming the foundational UI and logic library for all subsequent team applications.',
            'Wrote **gRPC and OpenAPI services in .NET**, backed by automated **unit tests**.',
          ],
          kind: CareerMilestoneKind.work,
          startYear: 2023,
          startMonth: 1,
          endYear: 2023,
          endMonth: 6,
        ),
        CareerMilestone(
          id: 'tcs-ion-summer-intern',
          yearMarker: '2022',
          eraShortLabel: 'TCS Intern',
          periodLabel: 'Jun 2022 – Aug 2022',
          organization: 'TCS iON',
          organizationSubtitle: 'Tata Consultancy Services · India',
          organizationUrl: 'https://www.tcsion.com/',
          logoAssetPath: 'assets/logos/tcs-ion.png',
          roleTitle: 'Summer Intern — Application Security',
          officialTitle: 'Security Intern · Remote Internship (210 hrs)',
          summary: 'Completed a 210-hour web security internship focused on OWASP Top 10 vulnerabilities and automated DAST testing.',
          highlights: <String>[
            'Studied the **OWASP Top 10** and executed **manual & automated penetration tests** on deliberately vulnerable web apps using **OWASP ZAP, Burp Suite, and Nessus**.',
          ],
          kind: CareerMilestoneKind.work,
          startYear: 2022,
          startMonth: 6,
          endYear: 2022,
          endMonth: 8,
        ),
        CareerMilestone(
          id: 'amity-mca',
          yearMarker: '2021',
          eraShortLabel: 'MCA (IT)',
          periodLabel: 'Aug 2021 – Jun 2023',
          organization: 'Amity University',
          organizationSubtitle: 'Noida, Uttar Pradesh, India',
          organizationUrl: 'https://www.amity.edu/',
          logoAssetPath: 'assets/logos/amity-university.png',
          roleTitle:
              'Master of Computer Applications in Information Technology',
          promotionBadge: 'Grade · 8.02',
          summary: 'Postgraduate engineering degree focused on enterprise software architecture, distributed systems, and secure database design.',
          highlights: <String>[
            'Graduated with **8.02 grade** while completing the **Saxo Bank internship** and publishing initial **Google Play Flutter releases**.',
            '**Activities & Societies**: Participated in **NGO-related community activities**.',
          ],
          kind: CareerMilestoneKind.education,
          startYear: 2021,
          startMonth: 8,
          endYear: 2023,
          endMonth: 6,
        ),
        CareerMilestone(
          id: 'klu-bca',
          yearMarker: '2017',
          eraShortLabel: 'BCA Cloud',
          periodLabel: 'Jul 2017 – Aug 2020',
          organization: 'Koneru Lakshmaiah Education Foundation',
          organizationSubtitle: 'KL University · Vijayawada, India',
          organizationUrl: 'https://www.kluniversity.in/',
          logoAssetPath: 'assets/logos/kl-university.png',
          roleTitle: 'Bachelor of Computer Applications in Cloud Technology & Information Security',
          promotionBadge: 'Grade · 9.58',
          summary: 'Undergraduate specialization in cloud infrastructure, application security principles, and foundational software engineering.',
          highlights: <String>[
            'Received the **Academic Award for Best Academic Performance** at the college annual fest (**9.58 grade**).',
            '**Activities & Societies**: Event host, **Workshop Promotions**, and member of **KL Radio Club**.',
            'Built core foundations in **cloud computing**, **application security**, and **object-oriented engineering**.',
          ],
          kind: CareerMilestoneKind.education,
          startYear: 2017,
          startMonth: 7,
          endYear: 2020,
          endMonth: 8,
        ),
      ],
      orgAchievements: <OrgAchievement>[
        OrgAchievement(
          id: 'ach-kafka-memory',
          metric: '100 MB → 10 MB',
          title: 'BDRC SQL to C# Kafka migration',
          organization: 'Saxo Bank',
          categoryTag: '.NET 10 & Protobuf',
          impact: 'Rewrote **4 SQL stored procedures** into **streaming LINQ C# processors** across **7 Kafka topics** with **column-level verification**, cutting batch memory **90%** (**100 MB → 10 MB**).',
        ),
        OrgAchievement(
          id: 'ach-crs-build',
          metric: '1h 45m → < 30m',
          title: 'CRS monolith CI build acceleration',
          organization: 'Saxo Bank',
          categoryTag: 'Azure DevOps CI',
          impact: 'Eliminated **10–15 min** test-discovery stalls with tuned **`.runsettings`** (**15 min best case**) while decomposing a **72+ project monolith**.',
        ),
        OrgAchievement(
          id: 'ach-dashboard-perf',
          metric: '30s+ → sub-second',
          title: 'Regulatory UI keyset pagination & grids',
          organization: 'Saxo Bank',
          categoryTag: 'SQL Query Store',
          impact: 'Turned **30+ second timeouts into sub-second loads** across **14+ authorities** and **millions of daily records** via **keyset pagination**, indexing, caching, and parallel APIs.',
        ),
        OrgAchievement(
          id: 'ach-security-dora',
          metric: 'Zero findings',
          title: 'DNV pen-test & DORA SAST compliance',
          organization: 'Saxo Bank',
          categoryTag: 'Security & SailPoint',
          impact: 'Passed external **DNV penetration testing with zero findings** behind SSO/SailPoint governance and cleared **100% of Veracode DORA issues**.',
        ),
        OrgAchievement(
          id: 'ach-jurisdictions',
          metric: '5 jurisdictions',
          title: 'Global regulatory & KDE3 delivery',
          organization: 'Saxo Bank',
          categoryTag: 'Fintech Compliance',
          impact: 'Shipped multi-region releases including **~1,000 production position loads** and built the **KDE3 XSD/XML module** from scratch in **one sprint**.',
        ),
        OrgAchievement(
          id: 'ach-ai-studio',
          metric: 'AI Studio',
          title: 'Agentic spec-to-ADO delivery pipeline',
          organization: 'Saxo Bank',
          categoryTag: 'AI-Native Dev',
          impact: 'Built an internal **agentic pipeline** converting specs of any format, scanning **PII**, publishing docs, and creating **Azure DevOps stories**.',
        ),
        OrgAchievement(
          id: 'ach-sftr-platform',
          metric: '0 → 1 platform',
          title: 'SFTR self-service platform on AKS',
          organization: 'Saxo Bank',
          categoryTag: 'Kubernetes & gRPC',
          impact: 'Architected **.NET Core AKS microservices**, an OpenAPI-to-**gRPC** gateway, and self-service workflows replacing **error-prone manual edits**.',
        ),
        OrgAchievement(
          id: 'ach-outsystems-blocks',
          metric: '20+ blocks',
          title: 'OutSystems low-code foundation',
          organization: 'Saxo Bank',
          categoryTag: 'Platform Adoption',
          impact: 'Built **20+ reusable UI and logic components**, retiring legacy desktop forms and powering **every subsequent team application**.',
        ),
        OrgAchievement(
          id: 'ach-renovate-bot',
          metric: 'Area-level CI',
          title: 'RenovateBot dependency automation',
          organization: 'Saxo Bank',
          categoryTag: 'DevOps & Security',
          impact: 'Proposed and rolled out multi-repo **RenovateBot** with **automerge policies**, grouped package rules, release-note PR bodies, and resolved branch-update permission blockers.',
        ),
      ],
      skillCategories: <SkillCategoryGroup>[
        SkillCategoryGroup(
          id: 'ai-native-dev',
          title: 'AI-Native Dev',
          subtitle: 'Agentic UI protocols, workflows, evaluations, and MCP integrations',
          skills: <String>[
            'A2UI',
            'AG-UI (AGUI)',
            'Claude Code',
            'OpenCode',
            'LiteLLM',
            'GitHub Copilot',
            'RAG',
            'Spec-Driven Development',
            'Agentic AI Workflows',
            'Agent Skills & Evals',
            'Custom MCP Servers',
            'MCP (Azure DevOps)',
            'MCP (Confluence)',
            'MCP (SonarQube)',
            'MCP (Elasticsearch)',
            'MCP (Databricks)',
          ],
        ),
        SkillCategoryGroup(
          id: 'backend-messaging',
          title: 'Backend & Messaging',
          subtitle: 'Distributed services, streaming workers, and automation',
          skills: <String>[
            'C#',
            '.NET (6 / 8 / 10)',
            'ASP.NET Core',
            'gRPC',
            'REST APIs',
            'Apache Kafka',
            'Microservices & Distributed Systems',
            'PowerShell',
          ],
        ),
        SkillCategoryGroup(
          id: 'apis-data',
          title: 'APIs & Data',
          subtitle: 'Contracts, relational tuning, and cloud storage',
          skills: <String>[
            'OpenAPI',
            'SQL Server (Performance Tuning, Query Store)',
            'Firebase (Firestore)',
            'Azure Blob Storage',
          ],
        ),
        SkillCategoryGroup(
          id: 'devops-platform',
          title: 'DevOps & Platform',
          subtitle: 'Container orchestration, packaging, and CI/CD pipelines',
          skills: <String>[
            'Microsoft Azure',
            'Docker',
            'Kubernetes (AKS & On-Prem)',
            'k9s',
            'Helm Charts',
            'Azure DevOps CI/CD',
            'Git',
            'Linux (WSL)',
          ],
        ),
        SkillCategoryGroup(
          id: 'gitops-policy',
          title: 'GitOps & Policy',
          subtitle:
              'Declarative cluster state, policy enforcement, and secrets',
          skills: <String>[
            'FluxCD (Kustomize)',
            'Cilium (Hubble)',
            'Kyverno',
            'Sealed Secrets',
            'Delinea Secret Server',
            'Azure Key Vault',
          ],
        ),
        SkillCategoryGroup(
          id: 'observability',
          title: 'Observability',
          subtitle: 'Structured telemetry, tracing, and log aggregation',
          skills: <String>[
            'Grafana',
            'Elasticsearch',
            'Kibana',
            'OpenTelemetry',
            'Serilog',
          ],
        ),
        SkillCategoryGroup(
          id: 'app-security',
          title: 'Application Security',
          subtitle: 'SAST scanning, CVE patching, identity, and pen-test prep',
          skills: <String>[
            'Veracode (SAST)',
            'Sysdig',
            'SonarQube',
            'CVE Remediation',
            'OWASP Top 10',
            'OWASP ZAP',
            'Burp Suite',
            'Nessus',
            'Kali Linux',
            'VAPT',
            'SailPoint / OAuth SSO',
            'Entra ID (OAuth 2.0 / SSO)',
          ],
        ),
        SkillCategoryGroup(
          id: 'engineering-practices',
          title: 'Engineering Practices',
          subtitle:
              'Modular design, documentation, and internal developer portals',
          skills: <String>[
            'SOLID',
            'Design Patterns',
            'TDD / BDD',
            'Secure Coding',
            'ADRs',
            'C4 Model',
            'Backstage (Catalog & TechDocs)',
          ],
        ),
        SkillCategoryGroup(
          id: 'frontend-mobile',
          title: 'Frontend & Mobile',
          subtitle:
              'Cross-platform apps, responsive web, and enterprise low-code',
          skills: <String>[
            'Flutter',
            'OutSystems (O11)',
            'WPF',
            'HTML5',
            'CSS3',
          ],
        ),
      ],
      certifications: <CertificationEntry>[
        CertificationEntry(
          id: 'outsystems-o11',
          title: 'OutSystems Associate Reactive Developer (O11)',
          issuer: 'OutSystems',
          issuedDate: 'Issued Jan 26, 2025',
          credentialUrl: 'https://www.outsystems.com/profile/mce6annazf/learn',
          credentialLabel: 'Verify credential',
          imageAssetPath: 'assets/certs/outsystems-o11-cert.webp',
        ),
        CertificationEntry(
          id: 'tcs-ion-dast',
          title: 'TCS iON Remote Internship — Advanced DAST Web Security (210 hrs)',
          issuer: 'Tata Consultancy Services (TCS iON)',
          issuedDate: 'Issued Aug 9, 2022',
          imageAssetPath: 'assets/certs/tcs-ion-dast-internship-cert.webp',
        ),
        CertificationEntry(
          id: 'cisco-cyber',
          title: 'Cisco Cybersecurity Essentials',
          issuer: 'Cisco Networking Academy',
          issuedDate: 'Issued Jun 11, 2022',
          imageAssetPath:
              'assets/certs/cisco-cybersecurity-essentials-cert.webp',
        ),
        CertificationEntry(
          id: 'cisco-intro-cybersecurity',
          title: 'Cisco Introduction to Cybersecurity',
          issuer: 'Cisco Networking Academy',
          issuedDate: 'Issued Jun 11, 2022',
          imageAssetPath: 'assets/certs/cisco-intro-cybersecurity-cert.webp',
        ),
        CertificationEntry(
          id: 'indian-servers-android',
          title: 'Android Application Development Internship',
          issuer: 'Indian Servers',
          issuedDate: 'Issued Jun 29, 2019',
          imageAssetPath:
              'assets/certs/indian-servers-android-internship-cert.webp',
        ),
        CertificationEntry(
          id: 'klu-merit-rank-1',
          title: 'Certificate of Merit — 1st Rank, BCA',
          issuer: 'Koneru Lakshmaiah Education Foundation',
          issuedDate: 'Issued Mar 16, 2019',
          imageAssetPath: 'assets/certs/klu-merit-rank-1-cert.webp',
        ),
      ],
      honors: <String>[
        'Academic Award — Best Academic Performance (KL University Annual Fest)',
      ],
      spokenLanguages: <String>[
        'English · Full professional',
        'Hindi · Professional working',
        'Telugu · Native / bilingual',
      ],
      recruiterPreferences: RecruiterPreferences(
        locations: <PreferenceItem>[
          PreferenceItem(label: 'Hyderabad', level: PreferenceLevel.first),
          PreferenceItem(
            label: 'Bengaluru (Bangalore)',
            level: PreferenceLevel.second,
          ),
          PreferenceItem(
            label: 'Gurugram (Gurgaon)',
            level: PreferenceLevel.open,
          ),
          PreferenceItem(label: 'Noida', level: PreferenceLevel.open),
          PreferenceItem(label: 'Vijayawada', level: PreferenceLevel.open),
          PreferenceItem(
            label: 'Visakhapatnam (Vizag)',
            level: PreferenceLevel.open,
          ),
          PreferenceItem(label: 'Pune', level: PreferenceLevel.open),
          PreferenceItem(label: 'Chennai', level: PreferenceLevel.lowest),
        ],
        workArrangements: <PreferenceItem>[
          PreferenceItem(label: 'Hybrid', level: PreferenceLevel.first),
          PreferenceItem(
            label: 'On-site (5 days/week)',
            level: PreferenceLevel.second,
          ),
          PreferenceItem(label: 'Remote', level: PreferenceLevel.lowest),
        ],
        joiningTimelineNote:
            'Standard notice period applies (details shared on request)',
      ),
      socialLinks: <SocialLink>[
        SocialLink(
          label: 'Email',
          kind: SocialLinkKind.email,
          url: 'mailto:makeshvineeth9@gmail.com',
        ),
        SocialLink(
          label: 'LinkedIn',
          kind: SocialLinkKind.linkedIn,
          url: 'https://www.linkedin.com/in/makeshvineeth/',
        ),
        SocialLink(
          label: 'X (@makesh_vineeth)',
          kind: SocialLinkKind.x,
          url: 'https://x.com/makesh_vineeth',
        ),
        SocialLink(
          label: 'GitHub',
          kind: SocialLinkKind.github,
          url: 'https://github.com/MakeshVineeth',
        ),
        SocialLink(
          label: 'Play Store',
          kind: SocialLinkKind.playStore,
          url: 'https://play.google.com/store/apps/dev?id=6977904785627641800',
        ),
        SocialLink(
          label: 'Privacy policy',
          kind: SocialLinkKind.privacy,
          url: 'https://makeshvineeth.github.io/privacy_policy/',
        ),
        SocialLink(label: 'MakeshTech Inc.', kind: SocialLinkKind.copyright),
      ],
    );
  }
}
