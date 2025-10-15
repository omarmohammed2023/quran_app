import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/service/services.dart';

import '../../../../../core/class/crud.dart';
import '../../../linkapi.dart';
import '../../../sqldata/data/sqlift.dart';

class ParentStuData {
  final Crud crud;
  MyServices myServices = Get.find();
  ParentStuData(this.crud);

  final SqlDB sqlDB = SqlDB();
/////////////////
  Future<List<Map<String, dynamic>>> getAttendanceFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("attendance") : [];
  }

  ///
  // 1. جلب بيانات الأبناء من قاعدة البيانات المحلية
  Future<List<Map<String, dynamic>>> getStudentsFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("student") : [];
  }

  Future getStudentsFromServer() async {
    var response = await crud.postData(AppLink.getParentStudents, {
      'parentId': myServices.sharedPreferences.getString("parentId").toString(),
      'schoolId': myServices.sharedPreferences.getString("schoolId").toString(),
    });
    return response.fold((l) => l, (r) => r);
  }

  // 3. تحديث بيانات الأبناء محليًا بعد الحصول عليها من الخادم
  Future<void> saveStudentsToLocal(List<dynamic> students) async {
    Database? mydb = await sqlDB.db;

    if (mydb != null) {
      await mydb.delete("student"); // تفريغ الجدول أولاً
      for (var student in students) {
        await mydb.insert("student", {
          'student_id': student['id'],
          'name': student['name'],
          'session_id': student['session_id'],
          'school_id': myServices.sharedPreferences.getString("schoolId"),
        });
      }
    }
  }

  Future getAttendanceForParent() async {
    var response = await crud.postData(AppLink.getParentStudents, {
      'schoolID': myServices.sharedPreferences.getString("schoolId").toString(),
      'role': myServices.sharedPreferences.getString("role").toString(),
      'parent_id': myServices.sharedPreferences.getString("parentId"),
    });
    return response.fold((l) => l, (r) => r);
  }

  // 4. جلب بيانات حضور الأبناء بين تاريخين معينين
  Future<List<Map<dynamic, dynamic>>> getAttendanceBetweenDates(
      String studentId, String forDate, String toDate) async {
    List<Map<dynamic, dynamic>> result = await sqlDB.readData('''
    SELECT * FROM attendance
    WHERE student_id = '$studentId'
    AND date_day BETWEEN '$forDate' AND '$toDate'
    ORDER BY date_day ASC
  ''');
    print(result);
    return result;
  }

  // 5. حذف بيانات محلية (اختياري)
  Future<void> clearLocalStudents() async {
    Database? mydb = await sqlDB.db;
    if (mydb != null) {
      await mydb.delete("student");
    }
  }
}
