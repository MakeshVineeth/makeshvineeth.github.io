/// Top-level portfolio navigation tabs separating personal apps from career views.
enum const PortfolioSectionTab(final String label) {
  /// Personal Google Play Store and open-source software releases.
  projects('Projects'),

  /// Professional career progression, education timeline, and org impact.
  experience('Experience'),

  /// Categorized engineering skill sets and professional certifications.
  skills('Skills'),

  /// Recruiter-focused summary of current role, preferences, and credentials.
  quickFacts('Quick facts'),
}
