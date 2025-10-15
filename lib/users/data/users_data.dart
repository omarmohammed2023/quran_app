import 'package:get/get.dart';
import 'package:system_quran/core/service/services.dart';

import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';

class UserData {
  final Crud crud;
  MyServices myServices = Get.find();
  UserData(this.crud);

  // إضافة مستخدم
  Future addUser({
    required String username,
    required String name,
    required String password,
    required String role,
    String? linkId,
    required String status,
    required String dateAdding,
  }) async {
    var response = await crud.postData(AppLink.addUser, {
      'username': username,
      'name': name,
      'password': password,
      'role': role,
      'linkId': linkId,
      'isActive': status,
      'dataAdding': dateAdding,
      'schoolID': myServices.sharedPreferences.getString("schoolId").toString(),
    });

    return response.fold((l) => l, (r) => r);
  }

  // جلب جميع المستخدمين
  Future getUsers() async {
    var response = await crud.postData(AppLink.getUsers, {
      'schoolID': myServices.sharedPreferences.getString("schoolId").toString()
    });
    return response.fold((l) => l, (r) => r);
  }

  // جلب المدرسين فقط
  Future getTeachers() async {
    var response = await crud.postData(AppLink.getTecher, {
      'schoolID': myServices.sharedPreferences.getString("schoolId").toString()
    });
    return response.fold((l) => l, (r) => r);
  }

  Future getParents() async {
    var response = await crud.postData(AppLink.getParent, {
      'schoolID': myServices.sharedPreferences.getString("schoolId").toString()
    });
    return response.fold((l) => l, (r) => r);
  }

  Future getAdmin() async {
    var response = await crud.postData(AppLink.getAdmins, {});
    return response.fold((l) => l, (r) => r);
  }

  Future getManagers() async {
    var response = await crud.postData(AppLink.getManagers, {});
    return response.fold((l) => l, (r) => r);
  }

  Future editUser({
    required String userId,
    required String username,
    required String name,
    required String password,
    required String role,
    String? linkId,
    required String status,
    required String dateAdding,
  }) async {
    var response = await crud.postData(AppLink.editUser, {
      'user_id': userId,
      'username': username,
      'name': name,
      'password': password,
      'role': role,
      'linkId': linkId,
      'isActive': status,
      'dataAdding': dateAdding,
    });

    return response.fold((l) => l, (r) => r);
  }

  // حذف مستخدم
  Future deleteUser(String userId) async {
    var response = await crud.postData(AppLink.deleteUser, {
      'userId': userId,
    });

    return response.fold((l) => l, (r) => r);
  }
}
