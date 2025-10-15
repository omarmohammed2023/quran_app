import 'dart:convert';

import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/service/services.dart';
import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';
import '../../sqldata/data/sqlift.dart';
import 'package:http/http.dart' as http;

import '../../sqldata/function/sync_Info.dart';

class PlanData {
  final Crud crud;
  PlanData(this.crud);
  MyServices myServices = Get.find();
  final SqlDB sqlDB = SqlDB();

  // استرجاع الخطط من قاعدة البيانات المحلية
  Future<List<Map<String, dynamic>>> getPlansFromLocal() async {
    Database? mydb = await sqlDB.db;
    var res = await mydb!.query("plans");
    print(res);
    // ignore: unnecessary_null_comparison
    return mydb != null ? res : [];
  }

  Future<void> uploadLocalPlans() async {
    Database? mydb = await sqlDB.db;
    final unsyncedPlans = await mydb!.query('plans', where: 'is_synced = 1');

    if (unsyncedPlans.isEmpty) return;

    final url = Uri.parse(AppLink.uploadPlans);
    final response = await http.post(
      url,
      body: jsonEncode(unsyncedPlans),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      await mydb.update('plans', {'is_synced': 0}, where: 'is_synced = 1');
    }
  }

  Future<void> downloadServerPlans() async {
    Database? db = await sqlDB.db;
    final lastSync = await SyncInfo().getLastSyncTime("plans");

    final response = await http.post(
      Uri.parse(AppLink.downloadPlans),
      body: {'last_sync': lastSync},
    );
    //حصل خطا انضاف ال قواعد ابيانات بيانات متكرره احذفها
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      data = data['plans'];

      for (var plan in data) {
        final existing = await db!.query('plans', where: 'id = ?', whereArgs: [plan['id']]);

        if (existing.isEmpty) {
          await db.insert('plans', {
            ...plan,
            'is_synced': 0,
          });
        } else {
          await db.update(
            'plans',
            {...plan, 'is_synced': 0},
            where: 'id = ?',
            whereArgs: [plan['id']],
          );
        }
      }

      await db!.insert(
          'sync_info',
          {
            'table_name': 'plans',
            'last_sync': DateTime.now().toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  // إضافة خطة جديدة
  Future postData(
    String studentId,
    String planType,
    String fromSura,
    String fromAyah,
    String toSura,
    String toAyah,
    String startDate,
    String endDate,
    String notes,
  ) async {
    var response = await crud.postData(AppLink.addPlan, {
      'studentId': studentId,
      'planType': planType,
      'fromSura': fromSura,
      'fromAyah': fromAyah,
      'toSura': toSura,
      'toAyah': toAyah,
      'startDate': startDate,
      'endDate': endDate,
      'notes': notes,
      'schoolId': myServices.sharedPreferences.getString("schoolId"),
    });
    return response.fold((l) => l, (r) => r);
  }

  // استرجاع الخطط من السيرفر
  Future getPlans() async {
    var response = await crud.postData(AppLink.getPlan, {
      'schoolId': myServices.sharedPreferences.getString("schoolId").toString(),
      'role': myServices.sharedPreferences.getString("role").toString(),
      'teacher_id': myServices.sharedPreferences.getString("teacherId").toString()
    });
    return response.fold((l) => l, (r) => r);
  }

  // تعديل خطة موجودة
  Future editPostData(
    String planId,
    int studentId,
    String planType,
    int fromSura,
    int fromAyah,
    int toSura,
    int toAyah,
    String startDate,
    String endDate,
    String notes,
    int schoolId,
    int statePlan, // ✅ تم إضافة هذا
  ) async {
    var response = await crud.postData(AppLink.editPlan, {
      'planId': planId,
      'studentId': studentId,
      'planType': planType,
      'fromSura': fromSura,
      'fromAyah': fromAyah,
      'toSura': toSura,
      'toAyah': toAyah,
      'startDate': startDate,
      'endDate': endDate,
      'notes': notes,
      'schoolId': schoolId,
      'statePlan': statePlan, // ✅ تم إرسال الحالة
    });

    return response.fold((l) => l, (r) => r);
  }

  // حذف خطة
  Future deletePlan(String planId) async {
    var response = await crud.postData(AppLink.deletePlan, {
      'planId': planId,
    });

    return response.fold((l) => l, (r) => r);
  }
}
