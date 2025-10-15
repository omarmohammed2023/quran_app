import 'package:sqflite/sqflite.dart';
import 'package:system_quran/sqldata/data/sqlift.dart';

import '../../../core/class/crud.dart';
import '../../../linkapi.dart';

class SubjectData {
  final Crud crud;
  SqlDB sqlDB = SqlDB();
  SubjectData(this.crud);

  Future getSubjects() async {
    var response = await crud.postData(AppLink.getSubjects, {});
    return response.fold((l) => l, (r) => r);
  }

  Future addSubject(String name, String description) async {
    var response = await crud.postData(AppLink.addSubject, {
      'name': name,
      'description': description,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future<List<Map<String, dynamic>>> getSubjectsFromLocal() async {
    Database? mydb = await sqlDB.db;
    if (mydb != null) {
      return await mydb.query("Subjects");
    }
    return [];
  }

  Future editSubject(String id, String name, String description) async {
    var response = await crud.postData(AppLink.editSubject, {
      'id': id,
      'name': name,
      'description': description,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future deleteSubject(String id) async {
    var response = await crud.postData(AppLink.deleteSubject, {'id': id});
    return response.fold((l) => l, (r) => r);
  }
}
