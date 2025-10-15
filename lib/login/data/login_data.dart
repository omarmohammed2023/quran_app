import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';

class LoginData {
  final Crud crud;

  LoginData(this.crud);

  Future login(String userName, String password) async {
    var response = await crud.postData(AppLink.login, {
      'userName': userName,
      'password': password,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future loginParent(String userName, String password) async {
    var response = await crud.postData(AppLink.loginParent, {
      'schoolId': userName,
      'parentPhone': password,
    });
    return response.fold((l) => l, (r) => r);
  }

  // إعادة تعيين كلمة المرور
  Future resetPassword(String email) async {
    var response = await crud.postData(AppLink.resetPassword, {
      'email': email,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future getSchools() async {
    var response = await crud.postData(AppLink.getSchool, {});
    return response.fold((l) => l, (r) => r);
  }
  // // تسجيل مستخدم جديد (اختياري إذا أردت إضافة التسجيل)
  // Future register(String name, String email, String password) async {
  //   var response = await crud.postData(AppLink.register, {
  //     'name': name,
  //     'email': email,
  //     'password': password,
  //   });
  //   return response.fold((l) => l, (r) => r);
  // }
}
