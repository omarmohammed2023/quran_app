String formatDateWithDay(String date) {
  if (date.isEmpty) return 'غير متوفر';

  try {
    DateTime parsedDate = DateTime.parse(date);
    String dayName = _getDayName(parsedDate.weekday);
    return '$dayName , ${parsedDate.toIso8601String().split('T').first} '; // اليوم, التاريخ
  } catch (e) {
    return 'تاريخ غير صالح';
  }
}

String _getDayName(int weekday) {
  switch (weekday) {
    case 1:
      return 'الاثنين';
    case 2:
      return 'الثلاثاء';
    case 3:
      return 'الأربعاء';
    case 4:
      return 'الخميس';
    case 5:
      return 'الجمعة';
    case 6:
      return 'السبت';
    case 7:
      return 'الأحد';
    default:
      return 'غير معروف';
  }
}
