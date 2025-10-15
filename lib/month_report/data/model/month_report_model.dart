class MonthlyReport {
  final String studentName;
  final int attendanceCount;
  final int absenceCount;
  final int permissionCount; // عدد الاستئذان
  final int lateCount; // عدد التأخير

  MonthlyReport({
    required this.studentName,
    required this.attendanceCount,
    required this.absenceCount,
    required this.permissionCount,
    required this.lateCount,
  });

  // حساب إجمالي الأيام
  int get totalDays => attendanceCount + absenceCount;

  // نسبة الحضور
  double get attendancePercentage =>
      totalDays > 0 ? (attendanceCount / totalDays) * 100 : 0.0;

  // نسبة الغياب
  double get absencePercentage =>
      totalDays > 0 ? (absenceCount / totalDays) * 100 : 0.0;

  // تقرير شامل بنسبة الحضور
  String get attendanceSummary {
    return 'نسبة الحضور: ${attendancePercentage.toStringAsFixed(1)}%, نسبة الغياب: ${absencePercentage.toStringAsFixed(1)}%';
  }
}
