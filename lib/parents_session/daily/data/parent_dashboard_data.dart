import 'package:get/get.dart';
import 'package:system_quran/core/class/crud.dart';
import '../../../core/service/services.dart';
import '../../../linkapi.dart';
import '../../../sqldata/data/sqlift.dart';

class ParentDashboardData {
  final Crud crud;
  ParentDashboardData(this.crud);

  final SqlDB sqlDB = SqlDB();

  Future getStudentData({required String studentId}) async {
    var response = await crud.postData(AppLink.getParentAttendance, {
      'parent_id':
          Get.find<MyServices>().sharedPreferences.getString("parentId"),
      'school_id':
          Get.find<MyServices>().sharedPreferences.getString("schoolId"),
      'student_id': studentId, // إضافة معرّف الطالب
      'role': 'parent'
    });
    return response.fold((l) => l, (r) => r);
  }
}
