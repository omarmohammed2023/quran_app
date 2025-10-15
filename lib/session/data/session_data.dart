import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/service/services.dart';

import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';
import '../../sqldata/data/sqlift.dart';

class SessionData {
  final Crud crud;
  SessionData(this.crud);
  final SqlDB sqlDB = SqlDB();

  Future<List<Map<String, dynamic>>> getSessionsFromLocal() async {
    Database? mydb = await sqlDB.db;
    var res = await mydb!.query("session_create");
    print(res);
    // ignore: unnecessary_null_comparison
    return mydb != null ? await mydb.query("session_create") : [];
  }

  Future postData(
      String sessionName,
      String sessionDataCreate,
      String sessionLocation,
      String sessionDataStudy,
      String sessionType,
      String sessionTypeCat,
      String? sessionNote,
      String schoolID) async {
    var response = await crud.postData(AppLink.addSession, {
      'sessionName': sessionName,
      'sessionDataCreate': sessionDataCreate,
      'sessionLocation': sessionLocation,
      'sessionDataStudy': sessionDataStudy,
      'sessionType': sessionType,
      'sessionTypeCat': sessionTypeCat,
      'sessionNote': sessionNote,
      'schoolId':
          Get.find<MyServices>().sharedPreferences.getString("schoolId"),
    });
    return response.fold((l) => l, (r) => r);
  }

  Future getSessions() async {
    var response = await crud.postData(AppLink.getSession, {
      'schoolID':
          Get.find<MyServices>().sharedPreferences.getString("schoolId"),
    });
    return response.fold((l) => l, (r) => r);
  }

  Future editPostData(
      String sessionId,
      String sessionName,
      String sessionDataCreate,
      String sessionLocation,
      String sessionDataStudy,
      String sessionType,
      String sessionTypeCat,
      String? sessionNote,
      String schoolID) async {
    var response = await crud.postData(AppLink.editSession, {
      'sessionId': sessionId,
      'sessionName': sessionName,
      'sessionDataCreate': sessionDataCreate,
      'sessionLocation': sessionLocation,
      'sessionDataStudy': sessionDataStudy,
      'sessionType': sessionType,
      'sessionTypeCat': sessionTypeCat,
      'sessionNote': sessionNote,
      'schoolId': schoolID,
    });

    return response.fold((l) => l, (r) => r);
  }

  Future deleteSession(String sessionId) async {
    var response = await crud.postData(AppLink.deleteSession, {
      'sessionId': sessionId,
    });

    return response.fold((l) => l, (r) => r);
  }
}
