String setTodayDate() {
  DateTime now = DateTime.now();
  String today =
      "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  return today;
}
