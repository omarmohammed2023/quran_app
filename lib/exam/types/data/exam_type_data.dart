import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/linkapi.dart';
import 'package:system_quran/sqldata/data/sqlift.dart';

class ExamTypeData {
  final Crud crud = Crud();
  final SqlDB sqlDB = SqlDB();
  MyServices services = Get.find();

  Future getExamTypes() async {
    var response = await crud.postData(AppLink.getTypeExam, {
      "schoolId": services.sharedPreferences.getString("schoolId"),
    });
    return response.fold((l) => null, (r) => r); // إرجاع الاستجابة كما هي
  }

  Future<List<Map<String, dynamic>>> getExamTypesFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("exam_types") : [];
  }

  Future addExamType(String typeName) async {
    var response = await crud.postData(AppLink.addTypeExam, {
      "typeName": typeName,
      "schoolId": services.sharedPreferences.getString("schoolId"),
    });
    return response.fold((l) => null, (r) => r);
  }

  Future editExamType(String examTypeId, String typeName) async {
    var response = await crud.postData(AppLink.editTypeExam, {
      "examTypeId": examTypeId,
      "typeName": typeName,
    });
    return response.fold((l) => null, (r) => r);
  }

  Future deleteExamType(String examTypeId) async {
    var response = await crud.postData(AppLink.deleteTypeExam, {
      "examTypeId": examTypeId,
    });
    return response.fold((l) => null, (r) => r);
  }
}
