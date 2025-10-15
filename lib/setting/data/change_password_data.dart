import 'package:get/get.dart';
import 'package:system_quran/core/service/services.dart';

import '../../core/class/crud.dart';
import '../../linkapi.dart';

class ChangePasswordData {
  final Crud crud;
  MyServices myServices = Get.find();

  ChangePasswordData(this.crud);

  Future<dynamic> changePassword(String oldPassword, String newPassword) async {
    String role = myServices.sharedPreferences.getString("role") ?? "";
    String id = "";

    if (role == "teacher") {
      id = myServices.sharedPreferences.getString("teacherId") ?? "";
    } else if (role == "manager") {
      id = myServices.sharedPreferences.getString("managerId") ?? "";
    }

    var response = await crud.postData(AppLink.changePassword, {
      "old_password": oldPassword,
      "new_password": newPassword,
      "role": role,
      "id": id,
    });
    return response;
  }
}
