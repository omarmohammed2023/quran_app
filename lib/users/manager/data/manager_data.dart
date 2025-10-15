import '../../../../../core/class/crud.dart';
import '../../../linkapi.dart';

class ManagerData {
  final Crud crud;
  ManagerData(this.crud);

  // دالة لإضافة مدير جديد
  Future postData(
    String managerName,
    String schoolId,
    String? phone,
    String email,
    String isActive,
    String dateAdding,
    bool isCenterManager, // تمت إضافة البارامتر الجديد
  ) async {
    var response = await crud.postData(AppLink.addManager, {
      'name': managerName,
      'schoolId': schoolId,
      'phone': phone,
      'email': email,
      'isActive': isActive,
      'date_adding': dateAdding,
      'is_center_manager': isCenterManager ? '1' : '0', // إضافة الحقل الجديد
    });
    return response.fold((l) => l, (r) => r);
  }

  // دالة للحصول على جميع المديرين
  Future getManagers() async {
    var response = await crud.postData(AppLink.getManagers, {});
    return response.fold((l) => l, (r) => r);
  }

  // دالة لتعديل بيانات المدير
  Future editPostData(
    String managerId,
    String managerName,
    String schoolId,
    String? phone,
    String email,
    String isActive,
    String dateAdding,
    bool isCenterManager,
  ) async {
    var response = await crud.postData(AppLink.editManager, {
      'managerId': managerId,
      'name': managerName,
      'schoolId': schoolId,
      'phone': phone,
      'email': email,
      'isActive': isActive,
      'date_adding': dateAdding,
      'is_center_manager': isCenterManager ? '1' : '0',
    });

    return response.fold((l) => l, (r) => r);
  }

  // دالة لحذف مدير
  Future deleteManager(String managerId) async {
    var response = await crud.postData(AppLink.deleteManager, {
      'managerId': managerId,
    });

    return response.fold((l) => l, (r) => r);
  }
}
