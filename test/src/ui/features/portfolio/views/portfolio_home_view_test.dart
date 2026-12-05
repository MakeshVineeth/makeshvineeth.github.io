import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makesh_gitpage/src/app.dart';
import 'package:makesh_gitpage/src/domain/models/launch_outcome.dart';
import 'package:makesh_gitpage/src/domain/models/share_outcome.dart';
import 'package:makesh_gitpage/src/domain/services/content_share_gateway.dart';
import 'package:makesh_gitpage/src/domain/services/external_link_gateway.dart';
import 'package:makesh_gitpage/src/domain/services/page_refresh_gateway.dart';
import 'package:makesh_gitpage/src/ui/core/theme/portfolio_palette.dart';
import 'package:makesh_gitpage/src/ui/features/portfolio/views/widgets/certification_card.dart';
import 'package:makesh_gitpage/src/ui/features/portfolio/views/widgets/contact_options_dialog.dart';
import 'package:makesh_gitpage/src/ui/features/portfolio/views/widgets/portfolio_top_bar.dart';
import 'package:makesh_gitpage/src/ui/features/portfolio/views/widgets/project_screenshot_gallery_dialog.dart';
import 'package:makesh_gitpage/src/ui/features/portfolio/views/widgets/resume_preview_dialog.dart';
import 'package:material_ui/material_ui.dart';

class _SpyExternalLinkGateway implements ExternalLinkGateway {
  final List<Uri> launched = <Uri>[];

  @override
  Future<LaunchOutcome> openExternalUri(Uri uri) async {
    launched.add(uri);
    return LaunchSucceeded(uri);
  }
}

class _SpyPageRefreshGateway implements PageRefreshGateway {
  int calls = 0;

  @override
  Future<void> refreshPage() async {
    calls++;
  }
}

class _SpyContentShareGateway implements ContentShareGateway {
  final List<SharePayload> shared = <SharePayload>[];

  @override
  Future<ShareOutcome> shareContent(SharePayload payload) async {
    shared.add(payload);
    return const ShareCompleted();
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('PortfolioHomeView widget & interaction tests', () {
    testWidgets(
      'renders hero, 7 flagship projects, category filters, secondary links, and a11y guidelines',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 1000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final _SpyExternalLinkGateway spyGateway = _SpyExternalLinkGateway();
        final _SpyPageRefreshGateway spyRefresh = _SpyPageRefreshGateway();
        final _SpyContentShareGateway spyShare = _SpyContentShareGateway();
        await tester.pumpWidget(
          Builder(
            builder: (BuildContext context) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: PortfolioApp(
                  linkGateway: spyGateway,
                  refreshGateway: spyRefresh,
                  shareGateway: spyShare,
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('MakeshTech Hub'), findsOneWidget);
        expect(find.text('6 apps'), findsOneWidget);
        expect(find.text('6 Open-Source'), findsOneWidget);
        expect(find.text('9 outcomes'), findsOneWidget);
        expect(find.text('6 certs'), findsOneWidget);
        expect(find.text('Site updated Dec 5, 2026 (v9.8.4)'), findsOneWidget);

        // TopBar Share Portfolio button shares canonical portfolio URL cleanly
        await tester.tap(
          find.byKey(const ValueKey<String>('nav-share-portfolio')),
        );
        await tester.pump();
        expect(spyShare.shared.last.url, 'https://makeshvineeth.github.io/');
        expect(find.text('Resume updated Nov 27, 2026'), findsOneWidget);
        expect(find.text('Our projects'), findsOneWidget);
        expect(
          tester
              .getSize(
                find.byKey(
                  const ValueKey<String>('portfolio-search-container'),
                ),
              )
              .width,
          lessThanOrEqualTo(580),
        );

        final Finder rootScrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text('Updated Nov 28, 2026'),
          250,
          scrollable: rootScrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('ContourGen: Survey Contour Map'), findsOneWidget);
        expect(find.text('SCCL Logging'), findsOneWidget);
        expect(find.text('Updated Nov 28, 2026'), findsOneWidget);

        // Verify Download Resume CTA launches direct Google Drive PDF download URL
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('hero-download-resume')),
          -250,
          scrollable: rootScrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('hero-download-resume')),
        );
        await tester.pump();
        expect(
          spyGateway.launched.last.toString(),
          'https://drive.google.com/uc?export=download&id=1PZhApkWV-UrkCDl6eCh3BGkMwxGG8nR7',
        );

        // Verify View PDF CTA opens the fit-to-width popup ResumePreviewDialog with zoom & Download PDF
        await tester.tap(
          find.byKey(const ValueKey<String>('hero-view-resume')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ResumePreviewDialog), findsOneWidget);
        expect(find.text('Resume viewer'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('resume-zoom-percent-label')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('resume-zoom-in-button')),
        );
        await tester.pump();
        expect(
          tester
              .widget<Text>(
                find.byKey(const ValueKey<String>('resume-zoom-percent-label')),
              )
              .data,
          '135%',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('resume-zoom-reset-button')),
        );
        await tester.pump();
        expect(
          tester
              .widget<Text>(
                find.byKey(const ValueKey<String>('resume-zoom-percent-label')),
              )
              .data,
          '100%',
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await tester.tap(
          find.byKey(const ValueKey<String>('resume-viewer-share')),
        );
        await tester.pump();
        expect(
          spyShare.shared.last.url,
          'https://drive.google.com/file/d/1PZhApkWV-UrkCDl6eCh3BGkMwxGG8nR7/view?usp=drivesdk',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('resume-viewer-close')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ResumePreviewDialog), findsNothing);

        // Switch project sort to Most Impactful (ContourGen leads Row 1) and back to Latest
        await tester.tap(find.byKey(const ValueKey<String>('sort-impact')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('sort-lastUpdated')),
        );
        await tester.pumpAndSettle();

        // Negative assertions: removed unmaintained side projects must not appear
        expect(find.text('CoWIN Track Availability'), findsNothing);
        expect(find.text('WikiPreview Fluent Plugin'), findsNothing);
        expect(find.text('DuckDuckGo Fluent Plugin'), findsNothing);
        expect(find.text('UsbEject Fluent Plugin'), findsNothing);
        expect(find.text('Grade Calculator'), findsNothing);

        // Filter by Utilities (Calculator Lite, Solid Color Fills, Flutter Clock, FluentPad)
        await tester.tap(
          find.byKey(const ValueKey<String>('filter-utilities')),
        );
        await tester.pumpAndSettle();
        final Finder scrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text('FluentPad'),
          250,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('Calculator Lite'), findsOneWidget);
        expect(find.text('Solid Color Fills'), findsOneWidget);
        expect(find.text('Flutter Clock'), findsOneWidget);
        expect(find.text('FluentPad'), findsOneWidget);
        expect(find.text('ContourGen: Survey Contour Map'), findsNothing);

        // Reset filter to All
        final Finder allFilter = find.byKey(
          const ValueKey<String>('filter-all'),
        );
        await tester.scrollUntilVisible(
          allFilter,
          -250,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(allFilter);
        await tester.pumpAndSettle();
        expect(find.text('ContourGen: Survey Contour Map'), findsOneWidget);

        // Default System theme follows test light brightness:
        // All 7 apps show real screenshots (ContourGen & FluentPad fall back
        // to their dark captures while dual-theme apps such as RPW show Light).
        expect(find.byIcon(Icons.brightness_auto_rounded), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('preview-screenshots-contourgen')),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.byKey(
            const ValueKey<String>('preview-screenshots-rpw-line-balancing'),
          ),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        final Finder rpwCardCounter = find.byKey(
          const ValueKey<String>('card-counter-rpw-line-balancing'),
        );
        expect(tester.widget<Text>(rpwCardCounter).data, '1 / 3');

        // Scroll/step directly inside the project card via chevron button
        await tester.tap(
          find.byKey(const ValueKey<String>('card-next-rpw-line-balancing')),
        );
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(rpwCardCounter).data, '2 / 3');
        expect(
          find.byKey(const ValueKey<String>('card-prev-rpw-line-balancing')),
          findsOneWidget,
        );

        // Scroll directly inside the project card via horizontal drag
        await tester.drag(
          find.byKey(
            const ValueKey<String>('card-screenshot-pager-rpw-line-balancing'),
          ),
          const Offset(-260, 0),
        );
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(rpwCardCounter).data, '3 / 3');

        await tester.tap(
          find.byKey(const ValueKey<String>('card-prev-rpw-line-balancing')),
        );
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(rpwCardCounter).data, '2 / 3');

        // Opening pop-up lightbox from slide 2 lands directly on slide 2 / 3
        await tester.tap(
          find.byKey(
            const ValueKey<String>('preview-screenshots-rpw-line-balancing'),
          ),
        );
        await tester.pumpAndSettle();
        final Finder galleryCounter = find.byKey(
          const ValueKey<String>('gallery-counter'),
        );
        expect(tester.widget<Text>(galleryCounter).data, '2 / 3');
        expect(
          find.text('Offline help guide and RPW engineering definitions'),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('gallery-prev-button')),
        );
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(galleryCounter).data, '1 / 3');
        expect(
          find.text(
            'Two-pane tablet view for inputs and balanced workstations',
          ),
          findsOneWidget,
        );

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.tap(
          find.byKey(const ValueKey<String>('gallery-zoom-in-button')),
        );
        await tester.pump();
        expect(
          tester
              .widget<Text>(
                find.byKey(
                  const ValueKey<String>('gallery-zoom-percent-label'),
                ),
              )
              .data,
          '140%',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('gallery-zoom-reset-button')),
        );
        await tester.pump();

        await tester.tap(
          find.byKey(const ValueKey<String>('gallery-close-button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ProjectScreenshotGalleryDialog), findsNothing);

        // Switch via 3-state menu to Dark theme: RPW switches to Dark screenshots (2 screens)
        await tester.tap(
          find.byKey(const ValueKey<String>('theme-mode-button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('theme-mode-dark')));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);

        await tester.scrollUntilVisible(
          find.byKey(
            const ValueKey<String>('preview-screenshots-rpw-line-balancing'),
          ),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(rpwCardCounter).data, '2 / 2');
        await tester.tap(
          find.byKey(
            const ValueKey<String>('preview-screenshots-rpw-line-balancing'),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(galleryCounter).data, '2 / 2');
        await tester.tap(
          find.byKey(const ValueKey<String>('gallery-prev-button')),
        );
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(galleryCounter).data, '1 / 2');
        expect(
          find.text(
            'High-contrast dark tablet mode with one-tap report export',
          ),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('gallery-close-button')),
        );
        await tester.pumpAndSettle();

        // Tap primary Play Store card link
        final Finder contourCard = find.byKey(
          const ValueKey<String>('project-card-contourgen'),
        );
        await tester.ensureVisible(contourCard);
        await tester.pumpAndSettle();
        await tester.tap(contourCard);
        await tester.pump();
        expect(
          spyGateway.launched.last.toString(),
          'https://play.google.com/store/apps/details?id=com.makeshtech.survey_contour_generator',
        );

        // Tap secondary GitHub link on the same card
        await tester.tap(
          find.byKey(const ValueKey<String>('secondary-link-contourgen')),
        );
        await tester.pump();
        expect(
          spyGateway.launched.last.toString(),
          'https://github.com/MakeshVineeth/survey-contour-generator',
        );

        // Top bar renders MakeshTech brand image and Contact opens multi-channel options
        expect(
          find.descendant(
            of: find.byType(PortfolioTopBar),
            matching: find.byType(Image),
          ),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('nav-contact-button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ContactOptionsDialog), findsOneWidget);
        expect(find.text('Email'), findsAtLeastNWidgets(1));
        expect(find.text('LinkedIn'), findsAtLeastNWidgets(1));
        expect(find.text('X (Twitter)'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>('contact-option-x')),
        );
        await tester.pump();
        expect(
          spyGateway.launched.last.toString(),
          'https://x.com/makesh_vineeth',
        );

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.tap(
          find.byKey(const ValueKey<String>('contact-dialog-close')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ContactOptionsDialog), findsNothing);

        // Jump back to top, verify fuzzy search filters projects, and check cross-tab jump chips
        await tester.tap(
          find.byKey(const ValueKey<String>('scroll-to-top-button')),
        );
        await tester.pumpAndSettle();

        final Finder searchField = find.byKey(
          const ValueKey<String>('portfolio-search-input'),
        );
        final double heroDyBeforeDropdown = tester
            .getTopLeft(find.text('Explore projects'))
            .dy;
        await tester.tap(searchField);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('portfolio-search-dropdown')),
          findsOneWidget,
        );
        // Floating overlay dropdown must cause zero vertical layout shift below the bar
        expect(
          tester.getTopLeft(find.text('Explore projects')).dy,
          heroDyBeforeDropdown,
        );
        await tester.enterText(searchField, 'contor');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('ContourGen: Survey Contour Map'),
          250,
          scrollable: rootScrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('ContourGen: Survey Contour Map'), findsOneWidget);
        expect(find.text('Calculate RPW: Line Balancing'), findsNothing);

        await tester.scrollUntilVisible(
          searchField,
          -250,
          scrollable: rootScrollable,
        );
        await tester.pumpAndSettle();
        await tester.enterText(searchField, 'a2ui');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('search-jump-skills')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('portfolio-search-clear')),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Calculator Lite'),
          250,
          scrollable: rootScrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('Calculator Lite'), findsOneWidget);

        // Switch to dedicated Experience tab: verifies split Sr. Associate & Associate cards
        await tester.tap(
          find.byKey(const ValueKey<String>('nav-tab-experience')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Vineeth Makesh'), findsOneWidget);
        expect(
          find.text('Senior Associate Software Developer'),
          findsOneWidget,
        );
        expect(find.text('Associate Software Developer'), findsOneWidget);
        expect(find.text('Promoted · Jul 2026'), findsOneWidget);
        expect(find.text('2026'), findsOneWidget);
        expect(find.text('2021 / 2023'), findsOneWidget);
        expect(find.text('Amity University'), findsOneWidget);
        expect(find.text('Calculator Lite'), findsNothing);

        await tester.tap(
          find.byKey(const ValueKey<String>('experience-view-resume')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ResumePreviewDialog), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('resume-viewer-download')),
        );
        await tester.pump();
        expect(
          spyGateway.launched.last.toString(),
          'https://drive.google.com/uc?export=download&id=1PZhApkWV-UrkCDl6eCh3BGkMwxGG8nR7',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('resume-viewer-close')),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('experience-share-resume')),
        );
        await tester.pump();
        expect(
          spyShare.shared.last.url,
          'https://drive.google.com/file/d/1PZhApkWV-UrkCDl6eCh3BGkMwxGG8nR7/view?usp=drivesdk',
        );

        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('org-link-saxo-senior-associate')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('org-link-saxo-senior-associate')),
        );
        await tester.pump();
        expect(spyGateway.launched.last.toString(), 'https://www.home.saxo/');

        await tester.scrollUntilVisible(
          find.text('Summer Intern — Application Security'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Summer Intern — Application Security'),
          findsOneWidget,
        );
        expect(find.text('Grade · 8.02'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Grade · 9.58'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Grade · 9.58'), findsOneWidget);

        // Clickable EXPERIENCE and EDUCATION pills jump within the same page
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('timeline-jump-education')),
          -300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('timeline-jump-education')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Grade · 8.02'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('timeline-jump-experience')),
          -300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('timeline-jump-experience')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(
            const ValueKey<String>('org-outcomes-saxo-senior-associate'),
          ),
          findsOneWidget,
        );

        // Jump from latest Saxo card into extensible Company Impact sub-view
        await tester.tap(
          find.byKey(
            const ValueKey<String>('org-outcomes-saxo-senior-associate'),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('impact-org-all')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('impact-org-saxo-bank')),
          findsOneWidget,
        );
        expect(find.text('100 MB → 10 MB'), findsOneWidget);
        expect(find.text('RenovateBot dependency automation'), findsOneWidget);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.tap(
          find.byKey(const ValueKey<String>('experience-mode-timeline')),
        );
        await tester.pumpAndSettle();

        // Tapping brand header navigates cleanly from Experience back to Projects home
        await tester.tap(find.byKey(const ValueKey<String>('nav-brand-home')));
        await tester.pumpAndSettle();
        expect(find.text('MakeshTech Hub'), findsOneWidget);

        // Switch to dedicated Skills tab: verifies A2UI, AG-UI, OutSystems, certs & O11 link
        await tester.tap(find.byKey(const ValueKey<String>('nav-tab-skills')));
        await tester.pumpAndSettle();
        expect(find.text('AI-Native Dev'), findsOneWidget);
        expect(find.text('A2UI'), findsOneWidget);
        expect(find.text('AG-UI (AGUI)'), findsOneWidget);
        expect(find.text('Custom MCP Servers'), findsOneWidget);
        expect(find.text('MCP (Elasticsearch)'), findsOneWidget);
        expect(find.text('MCP (Databricks)'), findsOneWidget);
        expect(find.text('Firebase (Firestore)'), findsOneWidget);
        expect(find.text('OutSystems (O11)'), findsOneWidget);
        expect(find.text('Calculator Lite'), findsNothing);

        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('cert-link-outsystems-o11')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('cert-link-outsystems-o11')),
        );
        await tester.pump();
        expect(
          spyGateway.launched.last.toString(),
          'https://www.outsystems.com/profile/mce6annazf/learn',
        );

        // Open certificate lightbox preview and verify close button
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('cert-preview-outsystems-o11')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('cert-preview-outsystems-o11')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CertificationPreviewDialog), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('cert-zoom-in-button')),
        );
        await tester.pump();
        expect(
          tester
              .widget<Text>(
                find.byKey(const ValueKey<String>('cert-zoom-percent-label')),
              )
              .data,
          '140%',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('cert-dialog-close')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CertificationPreviewDialog), findsNothing);

        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('cert-preview-cisco-cyber')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('cert-preview-cisco-cyber')),
          findsOneWidget,
        );
        expect(
          find.byKey(
            const ValueKey<String>('cert-preview-cisco-intro-cybersecurity'),
          ),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.byKey(
            const ValueKey<String>('cert-preview-indian-servers-android'),
          ),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(
            const ValueKey<String>('cert-preview-indian-servers-android'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('cert-preview-klu-merit-rank-1')),
          findsOneWidget,
        );
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('cert-preview-klu-merit-rank-1')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('cert-preview-klu-merit-rank-1')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CertificationPreviewDialog), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('cert-dialog-close')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CertificationPreviewDialog), findsNothing);

        await tester.scrollUntilVisible(
          find.text(
            'Academic Award — Best Academic Performance (KL University Annual Fest)',
          ),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Academic Award — Best Academic Performance (KL University Annual Fest)',
          ),
          findsOneWidget,
        );
        expect(find.text('English · Full professional'), findsOneWidget);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        // Switch to Quick facts tab and verify dynamic current role & preferences
        await tester.tap(
          find.byKey(const ValueKey<String>('nav-tab-quickFacts')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Hiring preferences at a glance'), findsOneWidget);
        expect(
          find.text('Senior Associate Software Developer · Saxo Bank'),
          findsOneWidget,
        );
        expect(find.text('Hyderabad'), findsOneWidget);
        expect(find.text('Bengaluru (Bangalore)'), findsOneWidget);
        expect(find.text('Hybrid'), findsOneWidget);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        // Return to Projects tab and test floating bottom/top jump controls & footer
        await tester.tap(
          find.byKey(const ValueKey<String>('nav-tab-projects')),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('scroll-to-bottom-button')),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Email'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Email'));
        await tester.pump();
        expect(
          spyGateway.launched.last.toString(),
          'mailto:makeshvineeth9@gmail.com',
        );

        final String copyrightText = '© ${DateTime.now().year} MakeshTech Inc.';
        await tester.ensureVisible(find.text(copyrightText));
        await tester.pumpAndSettle();
        final int launchedBeforeCopyright = spyGateway.launched.length;
        await tester.tap(find.text(copyrightText));
        await tester.pump();
        expect(spyGateway.launched.length, launchedBeforeCopyright);
        expect(
          find.textContaining('trademarks of their respective owners'),
          findsOneWidget,
        );

        // Jump back to top using floating control & verify pull-to-refresh triggers PageRefreshGateway
        await tester.tap(
          find.byKey(const ValueKey<String>('scroll-to-top-button')),
        );
        await tester.pumpAndSettle();
        await tester.fling(
          find.byType(CustomScrollView),
          const Offset(0, 420),
          1200,
        );
        await tester.pumpAndSettle();
        expect(spyRefresh.calls, greaterThanOrEqualTo(1));

        // Jump to bottom on a 1280x920 desktop viewport so Row 3 & footer render cleanly
        tester.view.physicalSize = const Size(1280, 920);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('scroll-to-bottom-button')),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      },
    );

    testWidgets(
      'animates active year pill with reset on scroll and fades smoothly between tabs',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(size: Size(1280, 900)),
            child: PortfolioApp(
              linkGateway: _SpyExternalLinkGateway(),
              refreshGateway: _SpyPageRefreshGateway(),
              initialThemeMode: ThemeMode.light,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        // Switch from Projects to Experience with smooth fade transition
        await tester.tap(
          find.byKey(const ValueKey<String>('nav-tab-experience')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 160));
        await tester.pump(const Duration(milliseconds: 260));
        expect(find.text('Vineeth Makesh'), findsOneWidget);

        Color? pillFill(String keyName) {
          final AnimatedContainer widget = tester.widget<AnimatedContainer>(
            find.byKey(ValueKey<String>(keyName)),
          );
          return (widget.decoration as BoxDecoration?)?.color;
        }

        // First year pill ('2026') is active blue while '2025' is inactive white
        expect(pillFill('timeline-year-pill-0'), PortfolioColors.light.accent);
        expect(pillFill('timeline-year-pill-1'), PortfolioColors.light.surface);

        // Scroll past first role so active indicator advances to '2025' and resets '2026'
        final Finder scrollable = find.byType(Scrollable).first;
        final ScrollPosition position = tester
            .state<ScrollableState>(scrollable)
            .position;
        final Finder pill1Finder = find.byKey(
          const ValueKey<String>('timeline-year-pill-1'),
        );
        final double pill1Dy = tester.getCenter(pill1Finder).dy;
        position.jumpTo(
          (position.pixels + (pill1Dy - 450)).clamp(
            0.0,
            position.maxScrollExtent,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(pillFill('timeline-year-pill-0'), PortfolioColors.light.surface);
        expect(pillFill('timeline-year-pill-1'), PortfolioColors.light.accent);
        expect(pillFill('timeline-year-pill-2'), PortfolioColors.light.surface);

        // Dispose widget tree cleanly before periodic timers finish
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'navigates to suggestion target tab and filters on desktop/web tap without unfocusing first',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          Builder(
            builder: (BuildContext context) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: PortfolioApp(
                  linkGateway: _SpyExternalLinkGateway(),
                  refreshGateway: _SpyPageRefreshGateway(),
                  initialThemeMode: ThemeMode.light,
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        final Finder searchInput = find.byKey(
          const ValueKey<String>('portfolio-search-input'),
        );
        await tester.tap(searchInput);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('portfolio-search-dropdown')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('search-suggestion-0')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('portfolio-search-dropdown')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey<String>('portfolio-search-clear')),
          findsOneWidget,
        );
        expect(find.text('Hiring preferences at a glance'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>('portfolio-search-clear')),
        );
        await tester.pumpAndSettle();

        await tester.tap(searchInput);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('portfolio-search-dropdown')),
          findsOneWidget,
        );
        expect(
          tester
              .getSize(find.byKey(const ValueKey<String>('search-recent-0')))
              .height,
          tester
              .getSize(
                find.byKey(const ValueKey<String>('search-suggestion-0')),
              )
              .height,
        );

        await tester.tap(find.text('ContourGen: Survey Contour Map').first);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('portfolio-search-dropdown')),
          findsNothing,
        );
        expect(find.text('ContourGen: Survey Contour Map'), findsOneWidget);
        expect(find.text('Calculate RPW: Line Balancing'), findsNothing);
      },
      variant: const TargetPlatformVariant(<TargetPlatform>{
        TargetPlatform.windows,
      }),
    );
  });
}
