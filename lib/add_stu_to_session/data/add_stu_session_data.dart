import 'package:get/get.dart';
import 'package:system_quran/core/service/services.dart';

import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';

class StudentSessionData {
  final Crud crud;
  MyServices myServices = Get.find();
  StudentSessionData(this.crud);

  Future postData(String studentId, String sessionId, String schoolId,
      String dateAdded, String notes) async {
    var response = await crud.postData(AppLink.addStudentSessions, {
      'studentId': studentId,
      'sessionId': sessionId,
      'schoolId': schoolId,
      'joinDate': dateAdded,
      'notes': notes,
    });

    return response.fold((l) => l, (r) => r);
  }

  Future editPostData(
    String oldSessionId,
    String newSessionId,
    String studentId,
  ) async {
    var response = await crud.postData(AppLink.editStudentSessions, {
      'oldSessionId': oldSessionId,
      'newSessionId': newSessionId,
      'studentId': studentId,
      'schoolId': myServices.sharedPreferences.getString("schoolId").toString(),
    });

    return response.fold((l) => l, (r) => r);
  }

  Future getStudentSessions() async {
    var response = await crud.postData(AppLink.getStudentSessions, {
      'schoolId': myServices.sharedPreferences.getString("schoolId").toString()
    });
    return response.fold((l) => l, (r) => r);
  }

  Future getStudentBySessions(String sessionId) async {
    var response = await crud.postData(AppLink.getStudentBySessions, {
      'sessionId': sessionId,
      'schoolId': myServices.sharedPreferences.getString("schoolId").toString()
    });
    return response.fold((l) => l, (r) => r);
  }

  Future deleteStudentSession(String id) async {
    var response = await crud.postData(AppLink.deleteStudentSessions, {
      'id': id,
    });

    return response.fold((l) => l, (r) => r);
  }
}
