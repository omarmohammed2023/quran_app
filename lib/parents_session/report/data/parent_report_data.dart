import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/service/services.dart';

import '../../../../../core/class/crud.dart';
import '../../../linkapi.dart';
import '../../../sqldata/data/sqlift.dart';

class ParentStuReportsData {
  final Crud crud;
  MyServices myServices = Get.find();
  ParentStuReportsData(this.crud);

  final SqlDB sqlDB = SqlDB();

  Future<List<Map<String, dynamic>>> getReportsFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("daily_report") : [];
  }

  /// 2. جلب تقارير الأبناء من الخادم
  Future getReportsFromServer(
      String studentId, String fromDate, String toDate) async {
    var response = await crud.postData(AppLink.getStudentReports, {
      'student_id': studentId,
      'from_date': fromDate,
      'to_date': toDate,
      'school_id':
          myServices.sharedPreferences.getString("schoolId").toString(),
    });
    return response.fold((l) => l, (r) => r);
  }

  /// 4. جلب بيانات تقارير بين تاريخين معينين من قاعدة البيانات المحلية
  Future<List<Map<dynamic, dynamic>>> getReportsBetweenDatesFromLocal(
      String studentId, String fromDate, String toDate) async {
    List<Map<dynamic, dynamic>> result = await sqlDB.readData('''
    SELECT * FROM daily_report
    WHERE student_id = '$studentId'
    AND date BETWEEN '$fromDate' AND '$toDate'
  ORDER BY date DESC
  ''');
    print(result);
    return result;
  }

  /// 5. حذف بيانات تقارير محلية (اختياري)
  Future<void> clearLocalReports() async {
    Database? mydb = await sqlDB.db;
    if (mydb != null) {
      await mydb.delete("reports");
    }
  }
}
