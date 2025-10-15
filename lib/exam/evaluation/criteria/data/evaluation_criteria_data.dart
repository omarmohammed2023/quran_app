import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/class/crud.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/linkapi.dart';
import 'package:system_quran/sqldata/data/sqlift.dart';

class EvaluationCriteriaData {
  final Crud crud = Crud();
  final SqlDB sqlDB = SqlDB();
  MyServices services = Get.find();

  Future getCriteria() async {
    var response = await crud.postData(AppLink.getCriterion, {
      "schoolId": services.sharedPreferences.getString("schoolId"),
    });
    return response.fold((l) => null, (r) => r);
  }

  Future<List<Map<String, dynamic>>> getCriteriaFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("evaluation_criteria") : [];
  }

  Future addCriterion(
      String description, double fullMark, double deductionValue) async {
    var response = await crud.postData(AppLink.addCriterion, {
      "description": description,
      "fullMark": fullMark.toString(),
      "deductionValue": deductionValue.toString(),
      "schoolId": services.sharedPreferences.getString("schoolId"),
    });
    return response.fold((l) => null, (r) => r);
  }

  Future editCriterion(String criterionId, String description, double fullMark,
      double deductionValue) async {
    var response = await crud.postData(AppLink.editCriterion, {
      "criterionId": criterionId,
      "description": description,
      "fullMark": fullMark.toString(),
      "deductionValue": deductionValue.toString(),
    });
    return response.fold((l) => null, (r) => r);
  }

  Future deleteCriterion(String criterionId) async {
    var response = await crud.postData(AppLink.deleteCriterion, {
      "criterionId": criterionId,
    });
    return response.fold((l) => null, (r) => r);
  }
}
