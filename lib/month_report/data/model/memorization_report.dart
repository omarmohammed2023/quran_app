class MemorizationReport {
  final String studentName;
  final String memorizationStartSurah;
  final String memorizationEndSurah;
  final int memorizationDays;
  final String reviewStartSurah;
  final String reviewEndSurah;
  final int reviewDays;

  MemorizationReport({
    required this.studentName,
    required this.memorizationStartSurah,
    required this.memorizationEndSurah,
    required this.memorizationDays,
    required this.reviewStartSurah,
    required this.reviewEndSurah,
    required this.reviewDays,
  });
}
