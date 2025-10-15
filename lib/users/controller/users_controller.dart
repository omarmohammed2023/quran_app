import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/service/services.dart';
import 'package:system_quran/parent/data/model/parent_model.dart';
import 'package:system_quran/techer/data/model/teacher_model.dart';
import 'package:system_quran/users/admin/data/model/admin_model.dart';
import 'package:system_quran/users/manager/data/model/manager_model.dart';
import '../../../../../core/class/crud.dart';
import '../../../../../core/class/statusrequest.dart';
import '../../../../../core/function/handingdatacontroller.dart';
import '../data/model/role_model.dart';
import '../data/model/user_model.dart';
import '../data/users_data.dart';

class UserController extends GetxController {
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController userEmailController = TextEditingController();
  final TextEditingController userPhoneController = TextEditingController();
  final TextEditingController userDateController = TextEditingController();
  RxString selectedRole = ''.obs;
  RxString selectedPerson = ''.obs;
  RxBool isUserActive = true.obs;
  bool isLoading = false;
  bool isAdmin = true;
  RxList<UserModel> users = <UserModel>[].obs;
  RxList<TeacherModel> teacher = <TeacherModel>[].obs;
  RxList<ParentModel> parent = <ParentModel>[].obs;
  RxList<ManagerModel> manager = <ManagerModel>[].obs;
  RxList<AdminModel> admins = <AdminModel>[].obs;
  UserData userData;
  UserModel? dataEditUser;

  GlobalKey<FormState> formState = GlobalKey<FormState>();
  StatusRequest statusRequest = StatusRequest.none;
  RxList<Map<String, String>> selectedUsers = <Map<String, String>>[].obs;
  UserController() : userData = UserData(Get.put(Crud()));
  bool isAdding = false;
  RxString btnText = "أضافة".obs;
  @override
  void onInit() {
    isAdmin =
        Get.find<MyServices>().sharedPreferences.getString("role") == "Admin"
            ? true
            : false;
    update();
    isLoading = true;
    update();
    Future.delayed(const Duration(seconds: 2), () {
      isLoading = false;
      update();
    });
    fetchUsers();
    fetchTeachers();
    if (isAdmin) {
      fetchAdmins();
      fetchManager();
    }

    super.onInit();
  }

  String getAccountName(String role, String linkId) {
    if (role == 'teacher') {
      var selectedTeacher = teacher.where((t) => t.id == linkId).toList();
      return selectedTeacher.isNotEmpty
          ? selectedTeacher.first.name
          : 'اسم غير متاح';
    } else if (role == 'parent') {
      var selectedParent = parent.where((p) => p.parentId == linkId).toList();
      return selectedParent.isNotEmpty
          ? selectedParent.first.parentName
          : 'اسم غير متاح';
    } else if (role == 'manager') {
      var selectedManager = manager.where((m) => m.id == linkId).toList();
      return selectedManager.isNotEmpty
          ? selectedManager.first.name
          : 'اسم غير متاح';
    } else if (role == 'admin') {
      var selectedAdmin = admins.where((a) => a.id == linkId).toList();
      return selectedAdmin.isNotEmpty
          ? selectedAdmin.first.name
          : 'اسم غير متاح';
    } else {
      return 'دور غير معروف';
    }
  }

  void newAdding() {
    dataEditUser = null;
    btnText.value = "أضافة";
    userNameController.clear();
    nameController.clear();
    passwordController.clear();
    userEmailController.clear();
    userPhoneController.clear();
    selectedRole.value = '';
    selectedPerson.value = "";
    isUserActive.value = true;
  }

  Future<void> fetchTeachers() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await userData.getTeachers();
    if (response is Map && response['status'] == 'success') {
      teacher.assignAll(
        (response['data'] as List)
            .map((data) => TeacherModel.fromJson(data))
            .toList(),
      );
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل قائمة المدرسين.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    statusRequest = StatusRequest.success;
    update();
  }

  Future<void> fetchAdmins() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await userData.getAdmin();
    if (response['status'] == 'success') {
      admins.assignAll(
        (response['data'] as List)
            .map((data) => AdminModel.fromJson(data))
            .toList(),
      );
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل قائمة أولياء الأمور.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    statusRequest = StatusRequest.success;
    update();
  }

  Future<void> fetchManager() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await userData.getManagers();
    if (response['status'] == 'success') {
      manager.assignAll(
        (response['data'] as List)
            .map((data) => ManagerModel.fromJson(data))
            .toList(),
      );
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل قائمة أولياء الأمور.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    statusRequest = StatusRequest.success;
    update();
  }

  Future<void> fetchUsersByRole(String role) async {
    selectedUsers.clear();

    if (role == 'teacher') {
      await fetchTeachers();
      selectedUsers.value =
          teacher.map((t) => {'id': t.id, 'name': t.name}).toList();
    } else if (role == 'manager') {
      await fetchManager();
      selectedUsers.value =
          manager.map((m) => {'id': m.id, 'name': m.name}).toList();
    } else if (role == 'admin') {
      selectedUsers.value =
          admins.map((m) => {'id': m.id, 'name': m.name}).toList();
    } else {
      selectedUsers.clear();
    }
    update();
  }

  Future<void> fetchUsers() async {
    var response = await userData.getUsers();

    if (response is Map && response['status'] == 'success') {
      users.assignAll(
        (response['data'] as List)
            .map((data) => UserModel.fromJson(data))
            .toList(),
      );
    } else {
      Get.snackbar(
        "خطأ",
        "لم يتم تحميل قائمة المستخدمين.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    update();
  }

  final List<RoleModel> roles = [
    RoleModel(id: 'teacher', name: 'مدرس'),
    RoleModel(id: 'manager', name: 'مدير'),
    RoleModel(id: 'admin', name: 'مدير النظام'),
  ];
  final List<RoleModel> rolesManager = [
    RoleModel(id: 'teacher', name: 'مدرس'),
  ];

  Future<void> addUser() async {
    if (formState.currentState!.validate()) {
      if (isAdding) {
        return;
      }
      isAdding = true;
      statusRequest = StatusRequest.loading;
      update();

      var response = await userData.addUser(
        username: userNameController.text,
        name: nameController.text,
        password: passwordController.text,
        role: selectedRole.value,
        dateAdding: userDateController.text,
        linkId: selectedPerson.value,
        status: isUserActive.value ? "1" : "0",
      );

      statusRequest = handlingData(response);
      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          Get.snackbar(
            "نجاح",
            "تم إضافة المستخدم بنجاح!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          newAdding();
          await fetchUsers();
        } else if (response['status'] == "no_sessions") {
          Get.defaultDialog(
            title: "⚠️ خطأ",
            titleStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
            backgroundColor: Colors.white,
            radius: 10,
            content: Column(
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 50,
                ),
                const SizedBox(height: 10),
                Text(
                  "${response['message']} قم بالتواصل مع مدير المدرسة او مدير النظام  لإعطائك صلاحيات حلقة معينة.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.black54),
                ),
              ],
            ),
            confirm: ElevatedButton.icon(
              onPressed: () {
                Get.back(); // إغلاق الإشعار
              },
              icon: const Icon(Icons.check),
              label: const Text("حسناً"),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          );
          isAdding = false;
          return;
        } else {
          Get.defaultDialog(
            title: "تحذير",
            middleText: "حدث خطأ أثناء إضافة المستخدم.",
            textConfirm: "موافق",
            onConfirm: () {
              Get.back();
            },
          );
          isAdding = false;
          statusRequest = StatusRequest.failure;
        }
      } else {
        Get.snackbar(
          "$statusRequest",
          "حدث خطأ أثناء إضافة المستخدم. حاول مرة أخرى.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }

      isAdding = false;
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

  Future<void> addOrEditUser() async {
    if (dataEditUser == null) {
      await addUser();
    } else {
      await editUser(dataEditUser!);
      dataEditUser = null;
      btnText.value = "أضافة";
    }
  }

  Future<void> editUser(UserModel user) async {
    if (formState.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();

      var response = await userData.editUser(
        userId: user.userId,
        username: userNameController.text,
        name: nameController.text,
        password: passwordController.text,
        role: selectedRole.value,
        dateAdding: userDateController.text,
        linkId: selectedPerson.value,
        status: isUserActive.value ? "1" : "0",
      );

      statusRequest = handlingData(response);
      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          Get.snackbar(
            "نجاح",
            "تم تعديل المستخدم بنجاح!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          newAdding();
          await fetchUsers();
        } else {
          Get.defaultDialog(
            title: "تحذير",
            middleText: "حدث خطأ أثناء تعديل المستخدم.",
            textConfirm: "موافق",
            onConfirm: () {
              Get.back();
            },
          );
          statusRequest = StatusRequest.failure;
        }
      } else {
        Get.snackbar(
          "$statusRequest",
          "حدث خطأ أثناء تعديل المستخدم. حاول مرة أخرى.",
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

  void editDataUser(UserModel user) {
    dataEditUser = user;
    btnText.value = "تعديل";
    userNameController.text = user.username;
    nameController.text = user.name;
    selectedRole.value = user.role;
    passwordController.text = user.password;
    selectedPerson.value = user.linkId;
    userDateController.text = user.createdAt.toString();
    isUserActive.value = user.status == "1" ? true : false;

    fetchUsersByRole(user.role).then((_) {
      if (selectedUsers.any((u) => u['id'] == user.linkId)) {
        selectedPerson.value = user.linkId;
      } else {
        selectedPerson.value = '';
      }
      update();
    });
  }

  Future<void> deleteUser(String userId) async {
    Get.defaultDialog(
      title: "تحذير",
      middleText: "هل تريد الاستمرار في حذف المستخدم؟",
      textConfirm: "موافق",
      textCancel: "إلغاء",
      onConfirm: () async {
        var response = await userData.deleteUser(userId);
        if (response['status'] == 'success') {
          Get.back();
          Get.snackbar(
            "نجاح",
            "تم حذف المستخدم بنجاح.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          await fetchUsers();
        }
      },
    );
  }

  Future<void> selectDate(
      BuildContext context, TextEditingController dateController) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      dateController.text = "${pickedDate.toLocal()}".split(' ')[0];
    }
  }
}
