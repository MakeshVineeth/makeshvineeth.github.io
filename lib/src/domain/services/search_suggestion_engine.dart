import 'dart:math' as math;

import '../models/career_milestone.dart';
import '../models/certification_entry.dart';
import '../models/org_achievement.dart';
import '../models/portfolio_section_tab.dart';
import '../models/portfolio_snapshot.dart';
import '../models/project_entry.dart';
import '../models/recruiter_preferences.dart';
import '../models/search_suggestion.dart';
import '../models/skill_category_group.dart';
import 'fuzzy_search_engine.dart';
import 'highlighted_text_parser.dart';

/// Dynamically ranks recruiter-relevant search suggestions using TF-IDF scoring.
final class SearchSuggestionEngine {
  const SearchSuggestionEngine._();

  /// Generates ranked [SearchSuggestion] items derived solely from [snapshot].
  static List<SearchSuggestion> buildRankedSuggestions(
    PortfolioSnapshot snapshot, {
    int maxCount = 12,
  }) {
    final List<String> corpus = _buildDocumentCorpus(snapshot);
    final int corpusSize = math.max(1, corpus.length);
    final List<_CandidateTerm> candidates = _extractCandidates(snapshot);

    final Map<String, SearchSuggestion> bestByQuery =
        <String, SearchSuggestion>{};
    for (final _CandidateTerm candidate in candidates) {
      final String key = candidate.query.trim().toLowerCase();
      if (key.length < 2) {
        continue;
      }
      final int df = _documentFrequency(key, corpus);
      final double idf = 1.0 + math.log((corpusSize + 1.0) / (df + 1.0));
      final double score =
          candidate.baseWeight * idf * candidate.recencyMultiplier;

      final SearchSuggestion? existing = bestByQuery[key];
      if (existing == null || score > existing.score) {
        bestByQuery[key] = SearchSuggestion(
          query: candidate.query,
          label: candidate.label,
          targetTab: candidate.targetTab,
          categoryLabel: candidate.categoryLabel,
          score: score,
        );
      }
    }

    final List<SearchSuggestion> sorted = bestByQuery.values.toList()
      ..sort(
        (SearchSuggestion a, SearchSuggestion b) => b.score.compareTo(a.score),
      );
    return _selectDiverseTop(sorted, maxCount: maxCount);
  }

  /// Generates rotating placeholder hint strings from top ranked suggestions.
  static List<String> buildPlaceholderHints(PortfolioSnapshot snapshot) {
    final List<SearchSuggestion> ranked = buildRankedSuggestions(snapshot)
        .where((SearchSuggestion s) => s.query.length <= 20)
        .toList(growable: false);
    if (ranked.isEmpty) {
      return const <String>['Search projects, experience, skills, or facts…'];
    }
    final List<String> hints = <String>[];
    for (int i = 0; i < ranked.length; i += 3) {
      final List<String> slice = ranked
          .skip(i)
          .take(3)
          .map((SearchSuggestion s) => '"${s.query}"')
          .toList(growable: false);
      if (slice.length == 3) {
        hints.add('Search ${slice[0]}, ${slice[1]}, or ${slice[2]}…');
      } else if (slice.length == 2) {
        hints.add('Search ${slice[0]} or ${slice[1]}…');
      } else {
        hints.add('Search ${slice.first}…');
      }
    }
    return List<String>.unmodifiable(hints);
  }

  /// Combines [recentSearches] with [dynamicSuggestions] filtered by [query].
  static List<SearchSuggestion> filterForDropdown({
    required String query,
    required List<String> recentSearches,
    required List<SearchSuggestion> dynamicSuggestions,
    PortfolioSectionTab fallbackTab = PortfolioSectionTab.projects,
    int maxTotal = 8,
  }) {
    final List<SearchSuggestion> recentItems = recentSearches
        .map((String term) {
          final SearchSuggestion? known = _findMatchingKnown(
            term,
            dynamicSuggestions,
          );
          return SearchSuggestion(
            query: term,
            label: term,
            targetTab: known?.targetTab ?? fallbackTab,
            categoryLabel: 'Recent',
            score: 100.0,
            isRecent: true,
          );
        })
        .toList(growable: false);

    final String trimmed = query.trim();
    if (trimmed.isEmpty) {
      final Set<String> seen = <String>{};
      final List<SearchSuggestion> out = <SearchSuggestion>[];
      for (final SearchSuggestion item in recentItems.take(3)) {
        if (seen.add(item.query.toLowerCase())) {
          out.add(item);
        }
      }
      for (final SearchSuggestion item in dynamicSuggestions) {
        if (out.length >= maxTotal) {
          break;
        }
        if (seen.add(item.query.toLowerCase())) {
          out.add(item);
        }
      }
      return out;
    }

    final List<SearchSuggestion> pool = <SearchSuggestion>[
      ...recentItems,
      ...dynamicSuggestions,
    ];
    final List<SearchSuggestion> matched =
        FuzzySearchEngine.filterAndRank<SearchSuggestion>(
          query: trimmed,
          items: pool,
          fieldExtractor: (SearchSuggestion s) => <String>[
            s.query,
            s.label,
            s.categoryLabel,
            s.targetTab.label,
          ],
        );

    final Set<String> seen = <String>{};
    final List<SearchSuggestion> deduped = <SearchSuggestion>[];
    for (final SearchSuggestion item in matched) {
      if (deduped.length >= maxTotal) {
        break;
      }
      if (seen.add(item.query.toLowerCase())) {
        deduped.add(item);
      }
    }
    return deduped;
  }

  static SearchSuggestion? _findMatchingKnown(
    String term,
    List<SearchSuggestion> known,
  ) {
    final String lower = term.trim().toLowerCase();
    for (final SearchSuggestion item in known) {
      if (item.query.toLowerCase() == lower) {
        return item;
      }
    }
    return null;
  }

  static List<String> _buildDocumentCorpus(PortfolioSnapshot snapshot) {
    final List<String> docs = <String>[];
    for (final ProjectEntry project in snapshot.projects) {
      docs.add(
        '${project.title} ${project.summary} ${project.tags.join(' ')}'
            .toLowerCase(),
      );
    }
    for (final CareerMilestone milestone in snapshot.careerMilestones) {
      final String bullets = milestone.highlights
          .map(HighlightedTextParser.stripMarkers)
          .join(' ');
      docs.add(
        '${milestone.organization} ${milestone.roleTitle} ${milestone.summary} $bullets'
            .toLowerCase(),
      );
    }
    for (final OrgAchievement achievement in snapshot.orgAchievements) {
      docs.add(
        '${achievement.title} ${achievement.metric} ${achievement.categoryTag} ${HighlightedTextParser.stripMarkers(achievement.impact)}'
            .toLowerCase(),
      );
    }
    for (final SkillCategoryGroup group in snapshot.skillCategories) {
      docs.add('${group.title} ${group.skills.join(' ')}'.toLowerCase());
    }
    for (final CertificationEntry cert in snapshot.certifications) {
      docs.add('${cert.title} ${cert.issuer}'.toLowerCase());
    }
    final RecruiterPreferences prefs = snapshot.recruiterPreferences;
    if (!prefs.isEmpty) {
      final String locText = prefs.locations.map((e) => e.label).join(' ');
      final String arrText = prefs.workArrangements
          .map((e) => e.label)
          .join(' ');
      docs.add(
        '$locText $arrText ${prefs.joiningTimelineNote ?? ''}'.toLowerCase(),
      );
    }
    return docs;
  }

  static int _documentFrequency(String lowerTerm, List<String> corpus) {
    int count = 0;
    for (final String doc in corpus) {
      if (doc.contains(lowerTerm)) {
        count++;
      }
    }
    return count;
  }

  static List<_CandidateTerm> _extractCandidates(PortfolioSnapshot snapshot) {
    final List<_CandidateTerm> out = <_CandidateTerm>[];
    final int currentYear = snapshot.careerEndYear;

    _addQuickFactCandidates(snapshot, out);
    _addMilestoneCandidates(snapshot.careerMilestones, currentYear, out);
    _addSkillCandidates(snapshot.skillCategories, out);
    _addCertificationCandidates(snapshot.certifications, out);
    _addProjectCandidates(snapshot.projects, out);
    return out;
  }

  static void _addQuickFactCandidates(
    PortfolioSnapshot snapshot,
    List<_CandidateTerm> out,
  ) {
    final RecruiterPreferences prefs = snapshot.recruiterPreferences;
    if (prefs.joiningTimelineNote != null) {
      out.add(
        const _CandidateTerm(
          query: 'Notice period',
          label: 'Notice period & joining timeline',
          targetTab: PortfolioSectionTab.quickFacts,
          categoryLabel: 'Quick facts',
          baseWeight: 2.35,
          recencyMultiplier: 1.25,
        ),
      );
    }
    for (final PreferenceItem loc in prefs.locations) {
      if (loc.level == PreferenceLevel.first ||
          loc.level == PreferenceLevel.second) {
        final String city = loc.label.split(' ').first;
        out.add(
          _CandidateTerm(
            query: city,
            label: '$city (${loc.level.label})',
            targetTab: PortfolioSectionTab.quickFacts,
            categoryLabel: 'Quick facts',
            baseWeight: loc.level == PreferenceLevel.first ? 2.25 : 1.9,
            recencyMultiplier: 1.2,
          ),
        );
      }
    }
    for (final PreferenceItem arr in prefs.workArrangements) {
      if (arr.level == PreferenceLevel.first) {
        out.add(
          _CandidateTerm(
            query: arr.label,
            label: '${arr.label} work preference',
            targetTab: PortfolioSectionTab.quickFacts,
            categoryLabel: 'Quick facts',
            baseWeight: 2.0,
            recencyMultiplier: 1.15,
          ),
        );
      }
    }
  }

  static void _addMilestoneCandidates(
    List<CareerMilestone> milestones,
    int currentYear,
    List<_CandidateTerm> out,
  ) {
    for (final CareerMilestone m in milestones) {
      final int refYear = m.endYear ?? currentYear;
      final double age = math.max(0, currentYear - refYear).toDouble();
      final double recency = 1.0 + (0.35 / (1.0 + (age * 0.4)));
      final bool isWork = m.kind == CareerMilestoneKind.work;

      out.add(
        _CandidateTerm(
          query: m.organization,
          label: isWork
              ? '${m.organization} · ${m.eraShortLabel}'
              : m.organization,
          targetTab: PortfolioSectionTab.experience,
          categoryLabel: isWork ? 'Experience' : 'Education',
          baseWeight: isWork && m.endYear == null ? 2.3 : (isWork ? 1.8 : 1.75),
          recencyMultiplier: recency,
        ),
      );
    }
  }

  static void _addSkillCandidates(
    List<SkillCategoryGroup> groups,
    List<_CandidateTerm> out,
  ) {
    for (int gIdx = 0; gIdx < groups.length; gIdx++) {
      final SkillCategoryGroup group = groups[gIdx];
      final double groupBoost = 1.0 + (0.28 / (1.0 + gIdx * 0.35));
      for (int sIdx = 0; sIdx < group.skills.length && sIdx < 4; sIdx++) {
        final String skill = group.skills[sIdx];
        final double posWeight = 1.95 - (sIdx * 0.14);
        out.add(
          _CandidateTerm(
            query: skill,
            label: skill,
            targetTab: PortfolioSectionTab.skills,
            categoryLabel: group.title,
            baseWeight: posWeight,
            recencyMultiplier: groupBoost,
          ),
        );
      }
    }
  }

  static void _addCertificationCandidates(
    List<CertificationEntry> certs,
    List<_CandidateTerm> out,
  ) {
    for (int i = 0; i < certs.length; i++) {
      final CertificationEntry cert = certs[i];
      final double recency = 1.0 + (0.25 / (1.0 + i * 0.5));
      out.add(
        _CandidateTerm(
          query: cert.title,
          label: cert.title,
          targetTab: PortfolioSectionTab.skills,
          categoryLabel: 'Certification',
          baseWeight: i == 0 ? 2.15 : 1.75,
          recencyMultiplier: recency,
        ),
      );
    }
  }

  static void _addProjectCandidates(
    List<ProjectEntry> projects,
    List<_CandidateTerm> out,
  ) {
    for (final ProjectEntry project in projects) {
      final double impactBoost = 1.0 + (0.4 / math.max(1, project.impactRank));
      final String shortQuery = project.title.split(':').first.trim();
      out.add(
        _CandidateTerm(
          query: shortQuery,
          label: project.title,
          targetTab: PortfolioSectionTab.projects,
          categoryLabel: project.platformLabel,
          baseWeight: 1.95,
          recencyMultiplier: impactBoost,
        ),
      );
    }
  }

  static List<SearchSuggestion> _selectDiverseTop(
    List<SearchSuggestion> sorted, {
    required int maxCount,
  }) {
    final List<SearchSuggestion> selected = <SearchSuggestion>[];
    final Set<String> usedQueries = <String>{};

    // Round-robin pass guaranteeing representation from every portfolio tab
    for (final PortfolioSectionTab tab in PortfolioSectionTab.values) {
      for (final SearchSuggestion item in sorted) {
        if (item.targetTab == tab &&
            usedQueries.add(item.query.toLowerCase())) {
          selected.add(item);
          break;
        }
      }
    }

    for (final SearchSuggestion item in sorted) {
      if (selected.length >= maxCount) {
        break;
      }
      if (usedQueries.add(item.query.toLowerCase())) {
        selected.add(item);
      }
    }

    selected.sort(
      (SearchSuggestion a, SearchSuggestion b) => b.score.compareTo(a.score),
    );
    return List<SearchSuggestion>.unmodifiable(selected);
  }
}

class _CandidateTerm {
  final String query;
  final String label;
  final PortfolioSectionTab targetTab;
  final String categoryLabel;
  final double baseWeight;
  final double recencyMultiplier;

  const new({
    required this.query,
    required this.label,
    required this.targetTab,
    required this.categoryLabel,
    required this.baseWeight,
    required this.recencyMultiplier,
  });
}
