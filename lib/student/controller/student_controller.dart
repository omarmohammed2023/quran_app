import 'dart:convert';
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';

import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:system_quran/session/data/model/session_model.dart';
import 'package:system_quran/session/data/session_data.dart';
import '../../core/function/get_age.dart';
import '../../core/service/services.dart';
import '../../../../linkapi.dart';
import '../../homePage/controller/homepage_controller.dart';
import '../../session/controller/session_controller.dart';
import '../data/model/data_student.dart';
import '/parent/data/model/parent_model.dart';
import '../../core/class/crud.dart';
import '../../core/class/statusrequest.dart';
import '../../core/constant/routes.dart';
import '../../core/function/checkinternet.dart';
import '../../core/function/handingdatacontroller.dart';
import '../../sqldata/data/sqlift.dart';
import '../data/model/class_model.dart';
import '../data/model/student_model.dart';
import '../data/model/type_relation_model.dart';
import '../data/student_data.dart';

class StudentController extends GetxController {
  final TextEditingController studentNameController = TextEditingController();
  final TextEditingController dateOfBirthController = TextEditingController();
  final TextEditingController identityNumController = TextEditingController();
  final TextEditingController classIdController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController parentIdController = TextEditingController();
  final TextEditingController schoolNameController = TextEditingController();
  final List<RelationTypeModel> relationType = [
    RelationTypeModel(id: '1', name: 'أب'),
    RelationTypeModel(id: '2', name: 'أم'),
    RelationTypeModel(id: '3', name: 'أخ'),
    RelationTypeModel(id: '4', name: 'محرم'),
    RelationTypeModel(id: '5', name: 'قريب'),
    RelationTypeModel(id: '6', name: 'جار'),
    RelationTypeModel(id: '7', name: 'صاحب'),
    RelationTypeModel(id: '8', name: 'غير'),
  ];
  RxString? selectedRelationTypeId = ''.obs;
  List<ParentModel> parent = <ParentModel>[].obs;
  final InternetChecker internetChecker = Get.find<InternetChecker>();
  String? result;
  RxString? selectedParentId = ''.obs;
  RxBool gender = true.obs;
  RxBool isActive = true.obs;
  RxList<StudentModel> students = <StudentModel>[].obs;
  RxList<DataStudentModel> dataStudents = <DataStudentModel>[].obs;
  RxList<SessionModel> session = <SessionModel>[].obs;
  RxString selectedSession = ''.obs;
  RxList<DataStudentModel> filteredStudents = <DataStudentModel>[].obs;
  RxList<StudentModel> searchStudents = <StudentModel>[].obs;
  RxList<DataStudentModel> allStudents = <DataStudentModel>[].obs;
  RxList<DataStudentModel> allStudentsList = <DataStudentModel>[].obs;
  StudentData studentData;
  MyServices myServices = Get.find();
  final List<ClassModel> classes = [
    ClassModel(id: '1', name: 'التمهيدي'),
    ClassModel(id: '2', name: 'الصف الأول'),
    ClassModel(id: '3', name: 'الصف الثاني'),
    ClassModel(id: '4', name: 'الصف الثالث'),
    ClassModel(id: '5', name: 'الصف الرابع'),
    ClassModel(id: '6', name: 'الصف الخامس'),
    ClassModel(id: '7', name: 'الصف السادس'),
    ClassModel(id: '8', name: 'الصف السابع'),
    ClassModel(id: '9', name: 'الصف الثامن'),
    ClassModel(id: '10', name: 'الصف التاسع'),
    ClassModel(id: '11', name: 'الأول ثانوي'),
    ClassModel(id: '12', name: 'الثاني ثانوي'),
    ClassModel(id: '13', name: 'الثالث ثانوي'),
    ClassModel(id: '14', name: 'جامعي'),
    ClassModel(id: '15', name: 'متوقف'),
    ClassModel(id: '16', name: 'غير'),
    ClassModel(id: '17', name: 'دراسات عليا'),
  ];
  RxString? selectedIdentityId = ''.obs;
  final ScrollController scrollController = ScrollController();

  void scrollToTop() {
    scrollController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  GlobalKey<FormState> formState = GlobalKey<FormState>();
  StudentModel? dataEditStudent;
  StatusRequest statusRequest = StatusRequest.none;
  bool isEditImage = false;

  RxString btnAddText = "أضافة".obs;
  StudentController() : studentData = StudentData(Get.put(Crud()));
  // var pickedImage = ''.obs;

  File? myFile;
  var selectedImage = ''.obs;
  SqlDB sqlDB = SqlDB();
  RxInt visibleCount = 20.obs;
  var isLoadingMore = false.obs;
  void showAll() async {
    if (isLoadingMore.value) return;
    isLoadingMore.value = true;

    await Future.delayed(Duration(milliseconds: 300));

    int total = searchStudents.isEmpty ? students.length : searchStudents.length;
    visibleCount.value = total;

    isLoadingMore.value = false;
  }

  void filterStudents(String query) {
    if (query.isEmpty) {
      // إذا كان النص فارغًا، اعرض جميع الطلاب
      searchStudents.assignAll(students);
    } else {
      // فلترة الطلاب بناءً على النص المدخل
      searchStudents
          .assignAll(students.where((student) => student.studentName.toLowerCase().contains(query.toLowerCase())));
    }
    update();
  }

  @override
  void onInit() async {
    Future.delayed(Duration(milliseconds: 500));
    fetchStudents();
    internetChecker.registerCallback(_handleInternetChange);
    super.onInit();
    SessionController(SessionData(Crud())).getSessions();
    var localSessions = await SessionData(Crud()).getSessionsFromLocal();
    session.assignAll(
      localSessions.map((data) => SessionModel.fromJson(data)).toList(),
    );
  }

  @override
  void onClose() {
    internetChecker.unregisterCallback(_handleInternetChange);
    super.onClose();
  }

  void _handleInternetChange(bool isConnected) {
    if (isConnected) {
      print("📶 الاتصال بالإنترنت متاح الآن في شاشة الطلاب.");
      fetchStudents();
    } else {
      print("🚫 الاتصال بالإنترنت مفقود في شاشة الطلاب.");
    }
  }

  void filterStudentsBySession(String sessionId) {
    filteredStudents.assignAll(
      allStudents.where((student) => student.sessionId == sessionId).toList(),
    );
  }

  Future<List<DataStudentModel>> filterStudentsPrint(
    String filterType, {
    String? sessionId,
    String? classId,
  }) async {
    await getDataStudent(skipSessionFilter: true);
    allStudentsList.assignAll(allStudents);
    switch (filterType) {
      case 'disciplined':
        return allStudentsList.where((student) => student.isActive && student.isGenitive).toList();

      case 'all':
        return allStudentsList;
      case 'session':
        if (sessionId != null) {
          return allStudentsList.where((student) => student.sessionId == sessionId).toList()
            ..sort((a, b) => a.sessionId.compareTo(b.sessionId)); // ← الترتيب هنا
        }
        break;

      case 'by_class':
        if (classId != null) {
          return allStudentsList.where((student) => student.classId == classId).toList();
        }
        break;
    }
    return allStudentsList;
  }

  Future<void> getDataStudent({bool skipSessionFilter = false}) async {
    final sharedPreferences = Get.find<MyServices>().sharedPreferences;

    try {
      statusRequest = StatusRequest.loading;
      update();

      bool isConn = await checkInternet();

      if (isConn) {
        var response = await studentData.getDataStudent();
        if (response is Map && response['status'] == 'success') {
          var data = response['dataStudentAll'];
          if (data is List) {
            await sharedPreferences.setString(
              'dataStudents',
              json.encode(data),
            );

            try {
              allStudents.assignAll(
                data.map((data) => DataStudentModel.fromJson(data)).toList(),
              );

              if (!skipSessionFilter) {
                if (selectedSession.value.isNotEmpty) {
                  filterStudentsBySession(selectedSession.value);
                } else {
                  filteredStudents.assignAll(allStudents);
                }
              }
            } catch (e) {
              print('Error processing session data: $e');
            }
          }
        }
      } else {
        String? cachedData = sharedPreferences.getString('dataStudents');
        if (cachedData != null) {
          try {
            List<dynamic> cachedList = json.decode(cachedData);

            allStudents.assignAll(
              cachedList.map((data) => DataStudentModel.fromJson(data)).toList(),
            );

            if (!skipSessionFilter) {
              if (selectedSession.value.isNotEmpty) {
                filterStudentsBySession(selectedSession.value);
              } else {
                filteredStudents.assignAll(allStudents);
              }
            }
          } catch (e) {
            print('Error processing cached data: $e');
          }
        } else {
          Get.snackbar(
            "خطأ",
            "لا توجد بيانات مخزنة لعرضها.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      print("خطأ عام: $e");
    } finally {
      statusRequest = StatusRequest.success;
      update();
    }
  }

  void editDataStudent(StudentModel student) {
    btnAddText.value = "تعديل";
    isEditImage = true;
    dataEditStudent = student;
    studentNameController.text = student.studentName;
    gender.value = student.gender == "1" ? true : false;
    dateOfBirthController.text = student.dateOfBirth.toString();
    selectedIdentityId!.value = student.classId;
    schoolNameController.text = student.schoolName;
    selectedParentId!.value = student.parentId;
    selectedRelationTypeId!.value = student.typeOfRelation;
    isActive.value = student.isActive == "1" ? true : false;
    if (student.studentImage!.isNotEmpty) {
      selectedImage.value = student.studentImage!;
    } else {
      selectedImage.value = '';
    }
    update();
  }

  Future<void> goToParent() async {
    final result = await Get.toNamed(
      AppRoutes.parentScreen,
      arguments: {'goForStudent': true},
    );
    print('Result from parent screen: $result'); // طباعة النتيجة
    if (result != null) {
      if (result is String) {
        fetchStudents();
        selectedParentId!.value = result; // تعيين القيمة
        update();
        print('Selected Parent ID: $selectedParentId');
      } else {
        print('Result is not a String: $result'); // طباعة نوع النتيجة
      }
    }
  }

  Future<void> selectDate(BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      controller.text = "${pickedDate.toLocal()}".split(' ')[0];
    }
  }

  Future<void> _saveStudentsLocally(List<Map<String, dynamic>> sessionData) async {
    Database? mydb = await sqlDB.db;
    await mydb!.transaction((txn) async {
      await txn.delete("student");
      for (var stu in sessionData) {
        await txn.insert("student", stu);
      }
    });
  }

  Future<void> fetchStudents() async {
    statusRequest = StatusRequest.loading;
    update();
    var localStudents = await studentData.getStudentsFromLocal();
    students.assignAll(
      localStudents.map((data) => StudentModel.fromJson(data)).toList(),
    );
    var localParent = await studentData.getParentFromLocal();
    parent.assignAll(
      localParent.map((data) => ParentModel.fromJson(data)).toList(),
    );

    bool isConn = await checkInternet();
    if (isConn) {
      var response = await studentData.getStudents(
        myServices.sharedPreferences.getString("schoolId").toString(),
      );

      if (response is Map && response['status'] == 'success') {
        var data = response['data'];
        var parentData = response['parentData'];
        if (parentData is List) {
          parent.assignAll(
            parentData.map((data) => ParentModel.fromJson(data)).toList(),
          );
        } else {
          print('Expected parent data to be a List, but got: ${parentData.runtimeType}');
          Get.snackbar(
            "خطأ",
            "تنسيق بيانات اولياء الامور غير صحيح.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
        if (data is List) {
          try {
            var studentData = data.cast<Map<String, dynamic>>();
            students.assignAll(
              data.map((data) => StudentModel.fromJson(data)).toList(),
            );

            await _saveStudentsLocally(studentData);
          } catch (e) {
            print('Error processing session data: $e');
            Get.snackbar(
              "خطأ",
              "حدث خطأ أثناء معالجة البيانات.$e",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          }
        } else {
          Get.snackbar(
            "خطأ",
            "تنسيق بيانات الطلاب غير صحيح.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } else {
        Get.snackbar(
          "خطأ",
          "لم يتم تحميل الطلاب.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } else {
      // Get.snackbar(
      //   "خطأ",
      //   "لا يوجد اتصال بالإنترنت.",
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      // );
    }
    statusRequest = StatusRequest.success;

    update();
  }

  Future<void> addStudent(BuildContext context) async {
    var response;
    if (formState.currentState!.validate()) {
      if (myFile == null) {
        Get.snackbar(
          "خطأ",
          "يرجى اختيار صورة الطالب.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      statusRequest = StatusRequest.loading;
      update();
      response = await studentData.postRequestWithFail(
          AppLink.addStudent,
          {
            'student_name': studentNameController.text,
            'date_of_birth': dateOfBirthController.text,
            'student_algans': gender.value == true ? "1" : "0",
            'class_id': selectedIdentityId!.value,
            'is_active': isActive.value ? "1" : "0",
            'is_genitive': "0",
            'school_name': schoolNameController.text,
            'PARENT_ID': selectedParentId!.value,
            'Type_of_relation': selectedRelationTypeId!.value,
            'school_ID': myServices.sharedPreferences.getString("schoolId"),
            "school_Name_Quran": myServices.sharedPreferences.getString("schoolName"),
          },
          myFile!);

      statusRequest = handlingData(response);
      if (StatusRequest.success == statusRequest) {
        if (response is Map) {
          if (response['status'] == 'success') {
            Get.snackbar(
              "نجاح",
              "تم إضافة الطالب بنجاح!",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
            clearForm();
            await fetchStudents();
          } else {
            Get.defaultDialog(
              title: "تحذير",
              middleText: "حدث خطأ أثناء إضافة الطالب.\n ${response['message']}",
              textConfirm: "موافق",
              onConfirm: () {
                Get.back();
              },
            );
            statusRequest = StatusRequest.failure;
          }
        } else {
          Get.defaultDialog(
            title: "تحذير",
            middleText: "خطأ في القيمة الراجعه من قواعد البيانات  \n ${response['message'] ?? ""}",
            textConfirm: "موافق",
            onConfirm: () {
              Get.back();
            },
          );
        }
      } else {
        Get.snackbar(
          "$statusRequest",
          "حدث خطأ أثناء إضافة الطالب. حاول مرة أخرى.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }

      update();
    } else {
      Get.snackbar(
        "خطأ",
        "يرجى التحقق من صحة البيانات المدخلة.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> addOrEdit(BuildContext context) async {
    bool isConn = await checkInternet();
    if (isConn) {
      if (dataEditStudent == null) {
        addStudent(context);
      } else {
        editStudent(dataEditStudent!);
      }
    } else {
      Get.snackbar('خطأ', "يجب توفر الاتصال بالإنترنت عمل اضافة او تعديل الطالب.");
    }
  }

  Future<void> editStudent(StudentModel student) async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();
      ////////////////////
      var response;
      if (myFile == null) {
        response = await studentData.editPostData(
            student.studentId.toString(),
            studentNameController.text,
            dateOfBirthController.text,
            gender.value == true ? "1" : "0",
            selectedIdentityId!.value,
            isActive.value == true ? "1" : "0",
            // "1",
            student.isGenitive,
            schoolNameController.text,
            selectedParentId!.value,
            selectedRelationTypeId!.value,
            student.studentImage!,
            myServices.sharedPreferences.getString("schoolId").toString(),
            myServices.sharedPreferences.getString("schoolName").toString());
      } else {
        response = await studentData.postRequestWithFail(
            AppLink.editStudent,
            {
              "student_id": student.studentId.toString(),
              'student_name': studentNameController.text,
              'date_of_birth': dateOfBirthController.text,
              'student_algans': gender.value == true ? "1" : "0",
              'class_id': selectedIdentityId!.value,
              'is_active': isActive.value == true ? "1" : "0",
              'is_genitive': student.isGenitive,
              'school_name': schoolNameController.text,
              'PARENT_ID': selectedParentId!.value,
              'student_image': student.studentImage,
              'Type_of_relation': selectedRelationTypeId!.value,
              'school_ID': myServices.sharedPreferences.getString("schoolId"),
              "school_Name_Quran": myServices.sharedPreferences.getString("schoolName").toString(),
            },
            myFile!);
      }
      statusRequest = handlingData(response);
      if (StatusRequest.success == statusRequest) {
        if (response is Map) {
          if (response['status'] != 'success') {
            btnAddText.value = "أضافة";
            Get.defaultDialog(
              title: "تحذير",
              middleText: "حدث خطأ أثناء تعديل الطالب.",
              textConfirm: "موافق",
              onConfirm: () {
                Get.back();
              },
            );
            statusRequest = StatusRequest.failure;
          } else {
            dataEditStudent = null;
            Get.snackbar(
              "نجاح",
              "تم تعديل الطالب بنجاح",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
            clearForm();
            isEditImage = false;
            await fetchStudents();
          }
        } else {
          Get.snackbar(
            "$statusRequest",
            "حدث خطأ أثناء تعديل الطالب. حاول مرة أخرى.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } else {
        print(response);
      }

      update();
    } else {
      Get.snackbar(
        "خطأ",
        "يرجى التحقق من صحة البيانات المدخلة.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void clearForm() {
    dataEditStudent = null;
    studentNameController.clear();
    dateOfBirthController.clear();
    selectedParentId!.value = '';
    selectedRelationTypeId!.value = '';
    identityNumController.clear();
    selectedIdentityId!.value = '';
    phoneController.clear();
    schoolNameController.clear();
    myFile = null;
    selectedImage.value = "";
    selectedIdentityId!.value = "";
    btnAddText.value = "أضافة";
  }

  Future<void> deleteStudent(String studentId, String imageName) async {
    final isConnected = await checkInternet();

    if (!isConnected) {
      Get.snackbar('خطأ', "يجب توفر الاتصال بالإنترنت لحذف الطالب.");
      clearForm();
      return;
    }

    // تأكيد الحذف من المستخدم
    Get.defaultDialog(
      title: "تحذير",
      middleText: "هل تريد الاستمرار في حذف الطالب؟",
      textConfirm: "موافق",
      textCancel: "إلغاء",
      onConfirm: () async {
        try {
          var response = await studentData.deleteStudent(studentId, imageName);

          // التحقق من نوع الاستجابة
          if (response is Map) {
            final status = response['status'];
            final message = response['message'] ?? "";

            if (status == 'success') {
              Get.back(); // إغلاق نافذة التأكيد
              Get.defaultDialog(
                title: "نجاح",
                middleText: "تم حذف الطالب بنجاح!",
                textConfirm: "موافق",
                backgroundColor: Colors.green,
                onConfirm: Get.back,
              );
              await fetchStudents();
            } else if (status == 'failure' && message.contains("الصورة")) {
              // الصورة غير موجودة - تأكيد الحذف بدونها
              Get.back(); // إغلاق النافذة الحالية
              _showImageNotFoundDialog(studentId);
            } else {
              _showError(message.isNotEmpty ? message : "فشل حذف الطالب.");
            }
          } else {
            _showError("البيانات العائدة من السيرفر غير صالحة.");
          }
        } catch (e) {
          _showError("حدث خطأ غير متوقع: $e");
        } finally {
          clearForm();
        }
      },
    );
  }

  void _showImageNotFoundDialog(String studentId) {
    Get.defaultDialog(
      title: "تحذير",
      middleText: "لم يتم العثور على صورة لهذا الطالب، هل تريد الاستمرار بالحذف؟",
      textConfirm: "نعم، احذف الطالب",
      textCancel: "إلغاء",
      onConfirm: () async {
        try {
          var response = await studentData.deleteStudent(studentId, "");
          if (response is Map && response['status'] == 'success') {
            Get.back(); // إغلاق نافذتين
            Get.back();
            Get.snackbar("نجاح", "تم حذف الطالب بنجاح!", backgroundColor: Colors.green, colorText: Colors.white);
            await fetchStudents();
          } else {
            _showError("فشل حذف الطالب بدون صورة.");
          }
        } catch (e) {
          _showError("حدث خطأ أثناء حذف الطالب بدون صورة: $e");
        }
      },
    );
  }

  void _showError(String message) {
    Get.snackbar("خطأ", message,
        snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red, colorText: Colors.white);
  }

  Future<File> compressImage(File imageFile) async {
    Uint8List imageBytes = await imageFile.readAsBytes();
    final img.Image? image = img.decodeImage(imageBytes);

    if (image == null) {
      throw Exception("تعذر قراءة الصورة. تحقق من صحة الملف.");
    }
    int quality = 80;
    Uint8List compressedBytes = Uint8List.fromList(img.encodeJpg(image, quality: quality));

    // كتابة الصورة المضغوطة إلى ملف جديد
    File compressedFile = File(imageFile.path);
    await compressedFile.writeAsBytes(compressedBytes);

    // التحقق من حجم الصورة
    if (compressedFile.lengthSync() > 2 * 1024 * 1024) {
      // إذا كانت الصورة أكبر من 2 ميجابايت، يمكن تقليل الجودة أكثر
      quality = 70; // أو أي قيمة أخرى
      compressedBytes = Uint8List.fromList(img.encodeJpg(image, quality: quality));
      await compressedFile.writeAsBytes(compressedBytes);
    }

    return compressedFile;
  }

  ////////pdf///////////
  ///
  Future<pw.Font?> _loadArabicFont() async {
    try {
      final data = await rootBundle.load('assets/fonts/Amiri/Amiri-Regular.ttf');
      return pw.Font.ttf(data);
    } catch (e) {
      debugPrint('Font load error: $e');
      return null;
    }
  }

  Future<pw.MemoryImage> _loadSchoolLogo() async {
    Uint8List bytes;
    final prefs = HomepageController().myServices.sharedPreferences;
    final imageName = prefs.getString('schoolImage');

    if (imageName != null && imageName.isNotEmpty) {
      try {
        final res = await http.get(Uri.parse('${AppLink.apiImageRoute}images_school/$imageName'));
        if (res.statusCode == 200) {
          bytes = res.bodyBytes;
        } else {
          throw Exception('Status ${res.statusCode}');
        }
      } catch (_) {
        bytes = (await rootBundle.load('assets/images/logo.png')).buffer.asUint8List();
      }
    } else {
      bytes = (await rootBundle.load('assets/images/logo.png')).buffer.asUint8List();
    }
    return pw.MemoryImage(bytes);
  }

  Future<void> generateStudentDataPdfReport(
    String typeOfReport,
    List<DataStudentModel> students,
  ) async {
    try {
      // 1) التحقق من وجود بيانات
      if (students.isEmpty) {
        Get.snackbar('تنبيه', 'لا توجد بيانات طلاب لعرضها');
        return;
      }

      // 2) تحميل الخط العربي
      final arabicFont = await _loadArabicFont();
      if (arabicFont == null) {
        Get.snackbar('خطأ', 'تعذر تحميل الخط العربي');
        return;
      }

      // 3) تحميل شعار المدرسة
      final logo = await _loadSchoolLogo();

      // 4) إنشاء ملف PDF
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          maxPages: 100,
          build: (context) => [
            _buildStudentReportCoverPage(
              font: arabicFont,
              logo: logo,
              sessionName: students[0].sessionName,
              typeOfReport: typeOfReport ?? 'all',
            ),
            pw.SizedBox(height: 24),
            _buildStudentsTable(students, arabicFont),
            if (typeOfReport != 'all') _buildParentsInfoSection(students, arabicFont),
          ],
        ),
      );

      // 5) حفظ وفتح الملف
      final directory = await getExternalStorageDirectory();
      if (directory == null) {
        Get.snackbar('خطأ', 'تعذر الوصول إلى التخزين');
        return;
      }

      final file = File('${directory.path}/تقرير_الطلاب.pdf');
      await file.writeAsBytes(await pdf.save());

      await OpenFile.open(file.path);
      Get.back();
      Get.snackbar('نجاح', 'تم إنشاء تقرير الطلاب بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل إنشاء التقرير: $e');
      print('Error generating PDF report: $e');
      return;
    }
  }

  pw.Widget _buildStudentReportCoverPage({
    required pw.Font font,
    required pw.MemoryImage logo,
    required String sessionName,
    required String typeOfReport,
  }) {
    final schoolName =
        HomepageController().myServices.sharedPreferences.getString('schoolNameAr') ?? 'اسم المدرسة غير محدد';

    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.blue800, width: 2.5),
        borderRadius: pw.BorderRadius.circular(14),
      ),
      child: pw.Column(
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    typeOfReport == 'all'
                        ? pw.Text('تقرير شامل لبيانات الطلاب',
                            style: pw.TextStyle(
                                font: font, fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800))
                        : typeOfReport == "by_class"
                            ? pw.SizedBox.shrink()
                            : pw.Text('الحلقة: $sessionName', style: pw.TextStyle(font: font)),
                    pw.Text('المدرسة: $schoolName', style: pw.TextStyle(font: font)),
                  ],
                ),
              ),
              pw.Expanded(
                flex: 2,
                child: pw.Center(
                  child: pw.ClipOval(
                    child: pw.Image(logo, width: 80, height: 80, fit: pw.BoxFit.cover),
                  ),
                ),
              ),
              pw.Expanded(
                flex: 3,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('التاريخ: ${DateTime.now().toLocal().toIso8601String().split('T')[0]}',
                        style: pw.TextStyle(font: font)),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'تقرير بيانات طلاب الحلقة',
            style: pw.TextStyle(
              font: font,
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.green800,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildStudentsTable(List<DataStudentModel> students, pw.Font font) {
    return pw.TableHelper.fromTextArray(
      context: null,
      cellAlignment: pw.Alignment.centerRight,
      headerStyle: pw.TextStyle(
        font: font,
        fontWeight: pw.FontWeight.bold,
        fontSize: 12,
        color: PdfColors.white,
      ),
      headerDecoration: pw.BoxDecoration(
        color: PdfColors.blue800,
        borderRadius: const pw.BorderRadius.vertical(top: pw.Radius.circular(5)),
      ),
      rowDecoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
      cellStyle: pw.TextStyle(font: font, fontSize: 10),
      cellPadding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 8),
      columnWidths: {
        6: const pw.FlexColumnWidth(1),
        5: const pw.FlexColumnWidth(3.5),
        4: const pw.FlexColumnWidth(2),
        3: const pw.FlexColumnWidth(2.3),
        2: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(1.5),
        0: const pw.FlexColumnWidth(1.5),
      },
      headers: [
        'الجنس',
        'الحالة',
        'الصف',
        'العمر',
        'تاريخ الميلاد',
        'اسم الطالب',
        '#',
      ],
      data: students
          .map((student) => [
                student.isGenitive ? 'ذكر' : 'أنثى',
                student.isActive ? 'نشط' : 'غير نشط',
                getClassName(student.classId),
                getAge(student.dateOfBirth.toString()),
                student.dateOfBirth,
                student.studentName,
                '${students.indexOf(student) + 1}',
              ])
          .toList(),
    );
  }

  String getClassName(String classId) {
    final classItem = classes.firstWhere((c) => c.id == classId, orElse: () => ClassModel(id: '', name: 'غير معروف'));
    return classItem.name;
  }

  pw.Widget _buildParentsInfoSection(List<DataStudentModel> students, pw.Font font) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 20),
        pw.Text('معلومات أولياء الأمور',
            style: pw.TextStyle(
              font: font,
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue800,
            )),
        pw.SizedBox(height: 10),
        pw.TableHelper.fromTextArray(
          context: null,
          cellAlignment: pw.Alignment.centerRight,
          headerStyle: pw.TextStyle(
            font: font,
            fontWeight: pw.FontWeight.bold,
            fontSize: 10,
            color: PdfColors.white,
          ),
          headerDecoration: pw.BoxDecoration(color: PdfColors.blue700),
          cellStyle: pw.TextStyle(font: font, fontSize: 9),
          columnWidths: {
            4: const pw.FlexColumnWidth(2),
            3: const pw.FlexColumnWidth(3),
            2: const pw.FlexColumnWidth(2),
            1: const pw.FlexColumnWidth(2),
            0: const pw.FlexColumnWidth(2),
          },
          headers: [
            'العنوان',
            'عمل ولي الأمر',
            'هاتف',
            'ولي الأمر',
            'اسم الطالب',
          ],
          data: students
              .map((student) => [
                    student.addressHome,
                    student.work,
                    student.tel,
                    student.parentName,
                    student.studentName,
                  ])
              .toList(),
        ),
      ],
    );
  }
}
