import '../../domain/models/career_milestone.dart';
import '../../domain/models/certification_entry.dart';
import '../../domain/models/org_achievement.dart';
import '../../domain/models/portfolio_snapshot.dart';
import '../../domain/models/project_category.dart';
import '../../domain/models/project_entry.dart';
import '../../domain/models/project_screenshot.dart';
import '../../domain/models/skill_category_group.dart';
import '../../domain/models/social_link.dart';
import '../../domain/repositories/portfolio_catalog_repository.dart';

/// Static repository serving MakeshTech Hub's curated Google Play releases.
class CuratedPortfolioRepository implements PortfolioCatalogRepository {
  /// Creates a [CuratedPortfolioRepository].
  const CuratedPortfolioRepository();

  @override
  PortfolioSnapshot loadPortfolio() {
    return const PortfolioSnapshot(
      appTitle: 'MakeshTech Hub',
      brandName: 'MakeshTech',
      eyebrowLabel: 'SOFTWARE ENGINEERING PORTFOLIO',
      headline: 'MakeshTech Hub',
      subtitle: 'Production Google Play releases, engineering calculators, and open-source Flutter & Windows apps built with clean architecture.',
      engineerName: 'Vineeth Makesh',
      careerSummary: 'Software engineer with nearly 4 years at Saxo Bank building and shipping fintech systems end-to-end, from regulatory platforms built from scratch to real-time Kafka pipelines running on Kubernetes. Daily workflow spans .NET, SQL, Flutter, Claude Code, MCP servers, Veracode hardening, and Helm delivery to production.',
      taglineMessages: <String>[
        'Welcome to MakeshTech Hub.',
        'Explore our production Google Play & open-source Flutter apps.',
        'Built for engineers, surveyors, and everyday utility.',
      ],
      projects: <ProjectEntry>[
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
          id: 'calculator-lite',
          title: 'Calculator Lite',
          summary: 'Fast, privacy-focused open-source calculator with Calculator, History, and live Currency Conversion tabs.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.calculator_lite',
          primaryCategory: ProjectCategory.utilities,
          categories: <ProjectCategory>{
            ProjectCategory.utilities,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'Open Source', 'Currency'],
          platformLabel: 'Play Store',
          secondaryUrl: 'https://github.com/MakeshVineeth/calculator_lite',
          secondaryLabel: 'GitHub',
          isFeatured: true,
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
          summary: 'Minimal open-source wallpaper utility to craft and apply custom solid colors to Home and Lock screens.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.solid_color_fills',
          primaryCategory: ProjectCategory.utilities,
          categories: <ProjectCategory>{
            ProjectCategory.utilities,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'Open Source', 'Wallpapers'],
          platformLabel: 'Play Store',
          secondaryUrl: 'https://github.com/MakeshVineeth/solid_color_fills',
          secondaryLabel: 'GitHub',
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
          id: 'flutter-clock',
          title: 'Flutter Clock',
          summary: 'Online World Clock displaying real-time global time zones and corresponding country flags via WorldTimeAPI.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.clock',
          primaryCategory: ProjectCategory.utilities,
          categories: <ProjectCategory>{
            ProjectCategory.utilities,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'WorldTimeAPI', 'Open Source'],
          platformLabel: 'Play Store',
          secondaryUrl: 'https://github.com/MakeshVineeth/world_clock',
          secondaryLabel: 'GitHub',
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
          id: 'sccl-logging',
          title: 'SCCL Logging',
          summary: 'Field-to-cloud geophysical GP logging tool built for Exploration Geophysicists to capture and retrieve operational logistics.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.sccl_logging',
          primaryCategory: ProjectCategory.engineering,
          categories: <ProjectCategory>{ProjectCategory.engineering},
          tags: <String>['Flutter', 'Cloud', 'Geophysics'],
          platformLabel: 'Play Store',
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
          id: 'fluent-pad',
          title: 'FluentPad',
          summary: 'Lightweight modern Notepad application built with C# and Universal Windows Platform (UWP).',
          url: 'https://github.com/MakeshVineeth/FluentPad',
          primaryCategory: ProjectCategory.utilities,
          categories: <ProjectCategory>{
            ProjectCategory.utilities,
            ProjectCategory.openSource,
          },
          tags: <String>['C#', 'UWP', 'Desktop'],
          platformLabel: 'GitHub',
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
              'Danish Licensed Fintech Bank · Gurugram, India',
          organizationUrl: 'https://www.home.saxo/',
          logoAssetPath: 'assets/logos/saxo-bank.png',
          roleTitle: 'Senior Associate Software Developer',
          officialTitle: 'Software Engineer · Regulatory Reporting',
          promotionBadge: 'Promoted · Jul 2026',
          summary: 'Leading BDRC regulatory architecture modernization, CRS monolith decomposition, AI Studio automation, and enterprise security governance.',
          highlights: <String>[
            'Rebuilt BDRC (queried by the Dutch Ministry of Justice): replaced SSIS pipelines, on-prem Windows servers, and Apache Tomcat with Kafka-fed staging tables, a nightly Kubernetes CronJob, and self-authored Helm charts.',
            'Gave the Ministry API a dedicated external hostname and moved the internal dashboard behind SSO with SailPoint access governance; passed external DNV penetration testing with zero findings.',
            'Cut the CRS reporting monolith build from 1h 45m to under 30 min (15 min best case) via tuned .runsettings on Azure DevOps agents while decomposing 72+ projects.',
            'Built an AI Studio for the regulatory reporting team converting multi-format specs, scanning for PII, publishing to Confluence, and creating Azure DevOps stories.',
            'Kept production services passing Veracode, Sysdig, and SonarQube with CVE patching, RenovateBot rollout, and a PowerShell Delinea Secret Server manager.',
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
              'Danish Licensed Fintech Bank · Gurugram, India',
          organizationUrl: 'https://www.home.saxo/',
          logoAssetPath: 'assets/logos/saxo-bank.png',
          roleTitle: 'Associate Software Developer',
          officialTitle: 'Software Engineer · Platform & Streaming',
          promotionBadge: 'Promoted · Jul 2025',
          summary: 'Engineered high-throughput .NET 10 Kafka workers, launched the team’s first FluxCD pre-production environments, and sped up regulatory grids.',
          highlights: <String>[
            'Built a .NET 10 Kafka worker across 7 real-time topics using Protobuf SlimRecord deserialization (cutting batch memory 100 MB → 10 MB) with O(1) in-memory dimension joins.',
            'Introduced the team’s first pre-production test environments (monthly swapping platform servers) with FluxCD Kustomizations and PowerShell service installers.',
            'Optimized the Common Dashboard UI spanning 14+ regulatory authorities from 30+ second timeouts to sub-second via SQL Query Store indexing, caching, and parallel calls.',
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
              'Danish Licensed Fintech Bank · Gurugram, India',
          organizationUrl: 'https://www.home.saxo/',
          logoAssetPath: 'assets/logos/saxo-bank.png',
          roleTitle: 'Junior Software Developer',
          officialTitle: 'Software Engineer · Global Compliance',
          promotionBadge: 'Full-Time · Jul 2023',
          summary: 'Architected the SFTR regulatory reporting platform from scratch and delivered compliance releases across five global jurisdictions.',
          highlights: <String>[
            'Architected the SFTR platform (.NET Core microservice on AKS with Helm, authenticated OpenAPI gateway to gRPC backend, and 4-screen OutSystems UI with full audit trail).',
            'Shipped regulatory features across EMIR EU Refit, JFSA go-live backloading (~1,000 positions), HKMA data-quality filters, ASIC UI migration, and MiFID fixes.',
            'Migrated gRPC TLS certificates to the OS certificate store with DNS-based failover, adopted Central Package Management, and upgraded .NET 6 → .NET 8.',
            'Achieved zero Veracode findings across the compliance codebase for DORA readiness and rolled out section-level OutSystems RBAC.',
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
              'Danish Licensed Fintech Bank · Gurugram, India',
          organizationUrl: 'https://www.home.saxo/',
          logoAssetPath: 'assets/logos/saxo-bank.png',
          roleTitle: 'Software Engineering Intern',
          officialTitle: 'Student Intern · Regulatory Tech',
          summary: 'Pioneered OutSystems low-code adoption for the regulatory reporting department, replacing legacy React and WinForms tooling.',
          highlights: <String>[
            'Built 20+ reusable OutSystems reactive UI and logic blocks that remain the foundational base for subsequent department applications.',
          ],
          kind: CareerMilestoneKind.work,
          startYear: 2023,
          startMonth: 1,
          endYear: 2023,
          endMonth: 6,
        ),
        CareerMilestone(
          id: 'amity-mca',
          yearMarker: '2021',
          eraShortLabel: 'MCA (IT)',
          periodLabel: '2021 – 2023',
          organization: 'Amity University',
          organizationSubtitle: 'Noida, Uttar Pradesh, India',
          organizationUrl: 'https://www.amity.edu/',
          logoAssetPath: 'assets/logos/amity-university.png',
          roleTitle:
              'Master of Computer Applications in Information Technology',
          summary: 'Postgraduate engineering degree focused on enterprise software architecture, distributed systems, and secure database design.',
          highlights: <String>[
            'Completed postgraduate coursework alongside industry internship and initial open-source Flutter releases.',
          ],
          kind: CareerMilestoneKind.education,
          startYear: 2021,
          startMonth: 7,
          endYear: 2023,
          endMonth: 6,
        ),
        CareerMilestone(
          id: 'klu-bca',
          yearMarker: '2017',
          eraShortLabel: 'BCA Cloud',
          periodLabel: '2017 – 2020',
          organization: 'Koneru Lakshmaiah Education Foundation',
          organizationSubtitle: 'KL University · Vijayawada, India',
          organizationUrl: 'https://www.kluniversity.in/',
          logoAssetPath: 'assets/logos/kl-university.png',
          roleTitle: 'Bachelor of Computer Applications in Cloud Technology & Information Security',
          summary: 'Undergraduate specialization in cloud infrastructure, application security principles, and foundational software engineering.',
          highlights: <String>[
            'Built early foundations in cloud computing, networking security, and object-oriented software development.',
          ],
          kind: CareerMilestoneKind.education,
          startYear: 2017,
          startMonth: 7,
          endYear: 2020,
          endMonth: 5,
        ),
      ],
      orgAchievements: <OrgAchievement>[
        OrgAchievement(
          id: 'ach-kafka-memory',
          metric: '100 MB → 10 MB',
          title: '10x Kafka Batch Memory Reduction',
          organization: 'Saxo Bank',
          categoryTag: '.NET 10 & Protobuf',
          impact: 'Built slim Protobuf deserializers (5 of 50+ fields per event across 7 real-time topics) with O(1) in-memory dimension joins.',
        ),
        OrgAchievement(
          id: 'ach-crs-build',
          metric: '1h 45m → < 30m',
          title: 'CRS Monolith CI Build Acceleration',
          organization: 'Saxo Bank',
          categoryTag: 'Azure DevOps CI',
          impact: 'Eliminated 10–15 min Azure DevOps test-discovery stalls via tuned .runsettings (15 min best case) while decomposing 72+ projects.',
        ),
        OrgAchievement(
          id: 'ach-dashboard-perf',
          metric: '30s+ → Sub-second',
          title: 'Common Dashboard Grid Optimization',
          organization: 'Saxo Bank',
          categoryTag: 'SQL Query Store',
          impact: 'Eliminated timeouts across 14+ regulatory authorities via Query Store profiling, clustered indexing, caching, and parallel API calls.',
        ),
        OrgAchievement(
          id: 'ach-security-dora',
          metric: 'Zero Findings',
          title: 'DNV Pen-Test & DORA SAST Compliance',
          organization: 'Saxo Bank',
          categoryTag: 'Security & SailPoint',
          impact: 'Passed external DNV penetration testing on the Dutch Ministry API behind SSO/SailPoint and cleared all Veracode DORA findings.',
        ),
        OrgAchievement(
          id: 'ach-jurisdictions',
          metric: '5 Jurisdictions',
          title: 'Global Regulatory Feature Delivery',
          organization: 'Saxo Bank',
          categoryTag: 'FinTech Compliance',
          impact: 'Delivered EMIR EU Refit, JFSA go-live backloading (~1,000 positions), HKMA data-quality filters, ASIC migration, and MiFID fixes.',
        ),
        OrgAchievement(
          id: 'ach-ai-studio',
          metric: 'AI Studio',
          title: 'Agentic Spec-to-ADO Delivery Pipeline',
          organization: 'Saxo Bank',
          categoryTag: 'AI-Native Dev',
          impact: 'Built an internal AI studio converting documents of any format, scanning for PII, publishing to Confluence, and creating ADO stories.',
        ),
        OrgAchievement(
          id: 'ach-sftr-platform',
          metric: '0 → 1 Platform',
          title: 'SFTR Self-Service Platform on AKS',
          organization: 'Saxo Bank',
          categoryTag: 'Kubernetes & gRPC',
          impact: 'Architected .NET Core AKS microservices, OpenAPI-to-gRPC gateway, and OutSystems audit-trail workflows replacing manual JSON edits.',
        ),
        OrgAchievement(
          id: 'ach-outsystems-blocks',
          metric: '20+ Blocks',
          title: 'OutSystems Low-Code Foundation',
          organization: 'Saxo Bank',
          categoryTag: 'Platform Adoption',
          impact: 'Pioneered department low-code adoption replacing WinForms/React; reusable UI & logic blocks power all subsequent apps.',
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
            'GitHub Copilot',
            'Agent Skills & Evals',
            'MCP (Azure DevOps)',
            'MCP (Confluence)',
            'MCP (SonarQube)',
          ],
        ),
        SkillCategoryGroup(
          id: 'backend-messaging',
          title: 'Backend & Messaging',
          subtitle: 'Distributed services, streaming workers, and automation',
          skills: <String>[
            'C#',
            '.NET (6 / 8 / 10)',
            'gRPC',
            'Apache Kafka',
            'PowerShell',
          ],
        ),
        SkillCategoryGroup(
          id: 'apis-data',
          title: 'APIs & Data',
          subtitle: 'Contracts, relational tuning, and cloud storage',
          skills: <String>['OpenAPI', 'SQL Server', 'Azure Blob Storage'],
        ),
        SkillCategoryGroup(
          id: 'devops-platform',
          title: 'DevOps & Platform',
          subtitle: 'Container orchestration, packaging, and CI/CD pipelines',
          skills: <String>[
            'Docker',
            'Kubernetes (AKS)',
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
            'CVE Remediation',
            'OWASP Top 10',
            'BurpSuite',
            'Entra ID (App Registrations)',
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
          skills: <String>['Flutter', 'OutSystems (O11)', 'HTML5', 'CSS3'],
        ),
      ],
      certifications: <CertificationEntry>[
        CertificationEntry(
          id: 'outsystems-o11',
          title: 'OutSystems Associate Reactive Developer (O11)',
          issuer: 'OutSystems',
          issuedDate: 'Issued Jan 26, 2025',
          credentialUrl: 'https://www.outsystems.com/profile/mce6annazf/learn',
          credentialLabel: 'Verify Credential',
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
          title: 'Cisco Cyber Security Essentials',
          issuer: 'Cisco Networking Academy',
        ),
      ],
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
          label: 'Privacy Policy',
          kind: SocialLinkKind.privacy,
          url: 'https://makeshvineeth.github.io/privacy_policy/',
        ),
        SocialLink(
          label: '© 2026 MakeshTech Inc.',
          kind: SocialLinkKind.copyright,
        ),
      ],
    );
  }
}
