import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/sqldata/data/sqlift.dart';
import '../../../../../core/class/crud.dart';
import '../../core/service/services.dart';
import '../../linkapi.dart';

class TeacherData {
  final Crud crud;
  TeacherData(this.crud);
  SqlDB sqlDB = SqlDB();
  Future<List<Map<String, dynamic>>> getTeachersFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("teacher") : [];
  }

  Future postData(
    String teacherName,
    String gender,
    String canAddStudents,
    String dateOfBirth,
    String identityType,
    String identityNum,
    String qualification,
    String qualificationDate,
    String scoilState,
    String childrenCount,
    String lastJob,
    String workAddress,
    String homeAddress,
    String phone,
    String imageName,
    String schoolID,
    String schoolNameQuran,
  ) async {
    var response = await crud.postData(AppLink.addTecher, {
      'teacher_name': teacherName, // تعديل الاسم
      'gender': gender, // تأكد من أن هذا هو النوع (مذكر/مؤنث) المطلوب
      'can_add_students':
          canAddStudents, // تأكد من أن هذا هو النوع (مذكر/مؤنث) المطلوب
      'date_of_birth': dateOfBirth, // تعديل الاسم
      'identity_type': identityType, // تعديل الاسم
      'identity_num': identityNum, // تعديل الاسم
      'qualification': qualification,
      'qualification_date': qualificationDate, // تعديل الاسم
      'scoil_state': scoilState, // تعديل الاسم
      'children_count': childrenCount, // تعديل الاسم
      'last_job': lastJob,
      'work_address': workAddress, // تعديل الاسم
      'home_address': homeAddress, // تعديل الاسم
      'phone': phone,
      'image_Name': imageName,
      'school_id': schoolID,
      'schoolName': schoolNameQuran,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future getTeachers() async {
    var response = await crud.postData(AppLink.getTecher, {
      "schoolID": Get.find<MyServices>().sharedPreferences.getString("schoolId")
    });
    return response.fold((l) => l, (r) => r);
  }

  Future editPostData(
    String teacherId,
    String teacherName,
    String gender,
    String canAddStudents,
    String dateOfBirth,
    String identityType,
    String identityNum,
    String qualification,
    String qualificationDate,
    String scoilState,
    String childrenCount,
    String lastJob,
    String workAddress,
    String homeAddress,
    String phone,
    String imageName,
    String schoolID,
    String schoolNameQuran,
  ) async {
    var response = await crud.postData(AppLink.editTecher, {
      'teacher_id': teacherId, // تعديل الاسم
      'teacher_name': teacherName, // تعديل الاسم
      'gender': gender,
      'can_add_students': canAddStudents,
      'date_of_birth': dateOfBirth, // تعديل الاسم
      'identity_type': identityType, // تعديل الاسم
      'identity_num': identityNum, // تعديل الاسم
      'qualification': qualification,
      'qualification_date': qualificationDate, // تعديل الاسم
      'scoil_state': scoilState, // تعديل الاسم
      'children_count': childrenCount, // تعديل الاسم
      'last_job': lastJob,
      'work_address': workAddress, // تعديل الاسم
      'home_address': homeAddress, // تعديل الاسم
      'phone': phone,
      'teacher_image': imageName,
      'school_id': schoolID,
      'school_Name_Quran': schoolNameQuran,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future deleteTeacher(String teacherId, String imageName) async {
    print(Get.find<MyServices>().sharedPreferences.getString("schoolName"));
    var response = await crud.postData(AppLink.deleteTecher, {
      'TeacherId': teacherId,
      'imageName': imageName,
      "school_Name_Quran":
          Get.find<MyServices>().sharedPreferences.getString("schoolName")
    });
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
    var multipartFile = http.MultipartFile("teacher_image", stream, length,
        filename: basename(file.path));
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
