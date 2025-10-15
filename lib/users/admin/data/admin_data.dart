import '../../../../../core/class/crud.dart';
import '../../../linkapi.dart';

class AdminData {
  final Crud crud;
  AdminData(this.crud);

  // دالة لإضافة مدير جديد
  Future postData(String adminName, String? phone, String email,
      String isActive, String dateAdding) async {
    var response = await crud.postData(AppLink.addAdmin, {
      'name': adminName,
      'phone': phone,
      'email': email,
      'isActive': isActive,
      'date_adding': dateAdding,
    });
    return response.fold((l) => l, (r) => r);
  }

  // دالة للحصول على جميع المدراء
  Future getAdmins() async {
    var response = await crud.postData(AppLink.getAdmins, {});
    return response.fold((l) => l, (r) => r);
  }

  Future getSchool({String? centerId}) async {
    var response = await crud.postData(AppLink.getSchool, {
      "centerId": centerId ?? "",
    });
    return response.fold((l) => l, (r) => r);
  }

  // دالة لتعديل بيانات المدير
  Future editPostData(String adminId, String adminName, String? phone,
      String email, String isActive, String dateAdding) async {
    var response = await crud.postData(AppLink.editAdmin, {
      'adminId': adminId,
      'name': adminName,
      'phone': phone,
      'email': email,
      'isActive': isActive,
      'date_adding': dateAdding,
    });

    return response.fold((l) => l, (r) => r);
  }

  // دالة لحذف مدير
  Future deleteAdmin(String adminId) async {
    var response = await crud.postData(AppLink.deleteAdmin, {
      'adminId': adminId,
    });

    return response.fold((l) => l, (r) => r);
  }
}
