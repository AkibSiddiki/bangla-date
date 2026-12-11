/// Application configuration constants.
///
/// Override [githubRepo] at build time with:
/// `flutter build apk --release --dart-define=GITHUB_REPO=your-user/your-repo`
const String githubRepo = String.fromEnvironment(
  'GITHUB_REPO',
  defaultValue: 'AkibSiddiki/bangla-date',
);
