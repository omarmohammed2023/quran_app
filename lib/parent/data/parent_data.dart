import 'package:sqflite/sqflite.dart';
import 'package:system_quran/sqldata/data/sqlift.dart';

import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';

class ParentData {
  final Crud crud;
  SqlDB sqlDB = SqlDB();
  ParentData(this.crud);

  Future<List<Map<String, dynamic>>> getParentsFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("parents") : [];
  }

  // إضافة ولي أمر
  Future postData(
    String parentName,
    String work,
    String addressWork,
    String addressHome,
    String phone,
    String? tel2, // يمكن أن يكون فارغًا
    String schoolID,
  ) async {
    var response = await crud.postData(AppLink.addParent, {
      'parent_name': parentName,
      'parentName': parentName,
      'work': work,
      'addressWork': addressWork,
      'addressHome': addressHome,
      'tel': phone,
      'tel2': tel2,
      'school_ID': schoolID,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future getParents(String schoolId) async {
    var response =
        await crud.postData(AppLink.getParent, {"schoolID": schoolId});
    return response.fold((l) => l, (r) => r);
  }

  Future editPostData(
    String parentId,
    String parentName,
    String work,
    String addressWork,
    String addressHome,
    String phone,
    String? tel2, // يمكنك أن يكون فارغًا
    String? schoolID, // يمكنك أن يكون فارغًا
  ) async {
    var response = await crud.postData(AppLink.editParent, {
      'parentId': parentId,
      'parentName': parentName,
      'work': work,
      'addressWork': addressWork,
      'addressHome': addressHome,
      'tel': phone,
      'tel2': tel2,
      'school_ID': schoolID,
    });
    return response.fold((l) => l, (r) => r);
  }

  // حذف ولي أمر
  Future deleteParent(String parentId) async {
    var response = await crud.postData(AppLink.deleteParent, {
      'parentId': parentId,
    });
    return response.fold((l) => l, (r) => r);
  }
}
