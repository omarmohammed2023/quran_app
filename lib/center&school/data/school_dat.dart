import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart';
import 'package:http/http.dart' as http;

import '../../../../../core/class/crud.dart';

import '../../linkapi.dart';

class SchoolData {
  final Crud crud;
  SchoolData(this.crud);

  // إضافة مدرسة مع الصورة
  Future postRequestWithFail(
    String url,
    Map<String, dynamic> data,
    File file,
  ) async {
    var request = http.MultipartRequest("POST", Uri.parse(url));
    var length = await file.length();
    var stream = http.ByteStream(file.openRead());
    var multipartFile = http.MultipartFile("school_image", stream, length,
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

  Future addSchool(
    String schoolName,
    String schoolNameEn,
    String schoolPhone,
    String schoolAddress,
    String schoolEmail,
    String centerId,
    String isBoy,
    String schoolDate,
    String schoolStatus,
    String studentCount,
    String teacherCount,
    String schoolNotes,
    String classroomCount,
    File schoolImage,
    String folderName,
  ) async {
    return await postRequestWithFail(
        AppLink.addSchool,
        {
          'schoolName': schoolName,
          'schoolNameEn': schoolNameEn,
          'FolderName': folderName,
          'schoolPhone': schoolPhone,
          'schoolAddress': schoolAddress,
          'schoolEmail': schoolEmail,
          'centerId': centerId,
          'isBoy': isBoy,
          'date_adding': schoolDate,
          'schoolStatus': schoolStatus,
          'studentCount': studentCount,
          'teacherCount': teacherCount,
          'schoolNotes': schoolNotes,
          'classroomCount': classroomCount,
        },
        schoolImage);
  }

  Future editSchool(
    String schoolId,
    String schoolName,
    String schoolNameEn,
    String schoolPhone,
    String schoolAddress,
    String schoolEmail,
    String centerId,
    String isBoy,
    String schoolDate,
    String schoolStatus,
    String studentCount,
    String teacherCount,
    String schoolNotes,
    String classroomCount,
    File? schoolImage,
    String textSchoolImage,
    String imageOld,
  ) async {
    if (schoolImage != null) {
      return await postRequestWithFail(
          AppLink.editSchool,
          {
            'schoolId': schoolId,
            'schoolName': schoolName,
            'schoolNameEn': schoolNameEn,
            'schoolPhone': schoolPhone,
            'schoolAddress': schoolAddress,
            'schoolEmail': schoolEmail,
            'centerId': centerId,
            'isBoy': isBoy,
            'date_adding': schoolDate,
            'schoolStatus': schoolStatus,
            'studentCount': studentCount,
            'teacherCount': teacherCount,
            'schoolNotes': schoolNotes,
            'classroomCount': classroomCount,
            'school_image': imageOld,
            'school_Name_Quran': "images_school",
          },
          schoolImage);
    } else {
      var response = await crud.postData(AppLink.editSchool, {
        'schoolId': schoolId,
        'schoolName': schoolName,
        'schoolNameEn': schoolNameEn,
        'schoolPhone': schoolPhone,
        'schoolAddress': schoolAddress,
        'schoolEmail': schoolEmail,
        'centerId': centerId,
        'date_adding': schoolDate,
        'schoolStatus': schoolStatus,
        'studentCount': studentCount,
        'teacherCount': teacherCount,
        'schoolNotes': schoolNotes,
        'classroomCount': classroomCount,
        "school_image": textSchoolImage,
        'school_Name_Quran': "images_school",
      });
      return response.fold((l) => l, (r) => r);
    }
  }

  Future deleteSchool(String schoolId, String imageName) async {
    var response = await crud.postData(AppLink.deleteSchool, {
      'schoolId': schoolId,
      'imageName': imageName,
      "school_Name_Quran": "images_school"
    });

    return response.fold((l) => l, (r) => r);
  }

  // جلب المدارس
  Future getSchools() async {
    var response = await crud.postData(AppLink.getSchool, {});
    return response.fold((l) => l, (r) => r);
  }
}
