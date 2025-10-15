import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/core/service/services.dart';

import '../../../../../core/class/crud.dart';
import '../../linkapi.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';

import '../../sqldata/data/sqlift.dart';

class StudentData {
  final Crud crud;
  StudentData(this.crud);
  MyServices myServices = Get.find();
  final SqlDB sqlDB = SqlDB();

  Future<List<Map<String, dynamic>>> getStudentsFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("student") : [];
  }

  Future<List<Map<String, dynamic>>> getParentFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("parents") : [];
  }

  Future getStudents(String schoolId) async {
    var response = await crud.postData(AppLink.getStudent, {"schoolID": schoolId});
    return response.fold((l) => l, (r) => r);
  }

  Future editPostData(
    String studentId,
    String studentName,
    String dateOfBirth,
    String gender,
    String classId,
    String isActive,
    String isGenitive,
    String schoolName,
    String parentId,
    String typeOfRelation,
    String imageName,
    String schoolID,
    String schoolNameQuran,
  ) async {
    var response = await crud.postData(AppLink.editStudent, {
      'student_id': studentId,
      'student_name': studentName,
      'date_of_birth': dateOfBirth,
      'student_algans': gender,
      'class_id': classId,
      'is_active': isActive,
      'is_genitive': isGenitive,
      'school_name': schoolName,
      'PARENT_ID': parentId,
      'Type_of_relation': typeOfRelation,
      "student_image": imageName,
      'school_ID': schoolID,
      'school_Name_Quran': schoolNameQuran,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future deleteStudent(String studentId, String imageName) async {
    var response = await crud.postData(AppLink.deleteStudent, {
      'student_id': studentId,
      'imageName': imageName,
      "school_Name_Quran": myServices.sharedPreferences.getString("schoolName")
    });
    return response.fold((l) => l, (r) => r);
  }

  Future getDataStudent() async {
    var response = await crud.postData(AppLink.getDataStudent, {
      'teacher_id': myServices.sharedPreferences.getString("teacherId") ?? "",
      'role': myServices.sharedPreferences.getString("role"),
      "schoolID": myServices.sharedPreferences.getString("schoolId")
    });
    print(myServices.sharedPreferences.getString("role"));
    return response.fold((l) => l, (r) => r);
  }

  Future postRequestWithFail(
    String url,
    Map<String, dynamic> data,
    File file,
  ) async {
    var request = http.MultipartRequest("POST", Uri.parse(url));
    var length = await file.length();
    var stream = http.ByteStream(file.openRead());
    var multipartFile = http.MultipartFile("student_image", stream, length, filename: basename(file.path));
    request.files.add(multipartFile);
    data.forEach((key, value) {
      request.fields[key] = value.toString();
    });

    try {
      var myrequest = await request.send();
      var response = await http.Response.fromStream(myrequest);
      print(response.body);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("Error ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      print("Error Catch: $e");
    }
  }
}
