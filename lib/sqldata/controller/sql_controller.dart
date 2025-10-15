import 'package:get/get.dart';

import '../data/sqlift.dart';

class DataController extends GetxController {
  final SqlDB sqlDB = SqlDB();

  var sessions = [].obs;
  var students = [].obs;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  Future<void> fetchData() async {
    students.value = await sqlDB.getStudents();
    sessions.value = await sqlDB.getSessions();
  }
}
