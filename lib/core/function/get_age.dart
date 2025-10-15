String getAge(String? dateOfBirth) {
  if (dateOfBirth == null || dateOfBirth.isEmpty) return 'غير متوفر';
  final dob = DateTime.parse(dateOfBirth);
  final now = DateTime.now();
  final years = now.year -
      dob.year -
      (now.month < dob.month || (now.month == dob.month && now.day < dob.day)
          ? 1
          : 0);
  final months = (now.month - dob.month + 12) % 12;
  return "$years سنة و $months شهر";
}
