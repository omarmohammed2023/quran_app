import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../core/class/statusrequest.dart';
import '../../core/constant/color.dart';
import '../../techer/view/widget/custom_dropdown.dart';
import '../../techer/view/widget/customtextformAuth.dart';
import '../controller/users_controller.dart';

class UserScreen extends StatelessWidget {
  final UserController userController = Get.put(UserController());

  UserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: userController.formState,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            children: [
              const Text(
                'إضافة مستخدم جديد',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomTextFormAuth(
                      hintText: 'أدخل الاسم الرباعي',
                      labelText: 'اسم الاسم',
                      icondata: Icons.person,
                      myController: userController.nameController,
                      valid: (value) {
                        if (value!.isEmpty) {
                          return 'الرجاء إدخال الاسم الرباعي';
                        }
                        return null;
                      },
                    ),
                  ),
                  Row(
                    children: [
                      Obx(() => Checkbox(
                            activeColor: AppColor.primaryColor2,
                            value: userController.isUserActive.value,
                            onChanged: (value) {
                              userController.isUserActive.value = value!;
                            },
                          )),
                      Text(
                        'نشط',
                        style: TextStyle(fontSize: 16.sp),
                      ),
                    ],
                  ),
                ],
              ),
              CustomTextFormAuth(
                hintText: 'أدخل اسم المستخدم',
                labelText: 'اسم المستخدم',
                icondata: Icons.person,
                keyboardType: TextInputType.name,
                myController: userController.userNameController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'الرجاء إدخال اسم المستخدم';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: 'أدخل كلمة المرور',
                labelText: 'كلمة المرور',
                icondata: Icons.key_outlined,
                myController: userController.passwordController,
                keyboardType: TextInputType.emailAddress,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'الرجاء إدخال كلمة المرور';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () {
                  userController.selectDate(
                      context, userController.userDateController);
                },
                child: AbsorbPointer(
                  child: CustomTextFormAuth(
                    hintText: "التاريخ الإضافة",
                    labelText: "التاريخ ",
                    icondata: Icons.calendar_today,
                    myController: userController.userDateController,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return 'يرجى تحديد تاريخ ';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Obx(() => CustomDropdown(
                    label: 'الصلاحيات',
                    selectedItem: userController.selectedRole.value.isEmpty
                        ? null
                        : userController.selectedRole.value,
                    items: userController.isAdmin
                        ? userController.roles.map((item) {
                            return DropdownMenuItem<String>(
                              value: item.id,
                              child: Text(item.name),
                            );
                          }).toList()
                        : userController.rolesManager.map((item) {
                            return DropdownMenuItem<String>(
                              value: item.id,
                              child: Text(item.name),
                            );
                          }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        userController.selectedRole.value = value;
                        userController.selectedPerson.value = "";
                        userController.fetchUsersByRole(value);
                      }
                    },
                  )),
              const SizedBox(height: 15),
              Obx(() => CustomDropdown(
                    label: 'اختيار المستخدم',
                    selectedItem: userController.selectedPerson.value.isEmpty
                        ? null
                        : userController.selectedPerson.value,
                    items: userController.selectedUsers.isNotEmpty
                        ? userController.selectedUsers.map((user) {
                            return DropdownMenuItem<String>(
                              value: user['id'],
                              child: Text(user['name'] ?? ''),
                            );
                          }).toList()
                        : [],
                    onChanged: (value) {
                      if (value != null) {
                        userController.selectedPerson.value = value;
                      }
                    },
                  )),
              const SizedBox(height: 15),
              Obx(() {
                return Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryColor2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () {
                          userController.addOrEditUser();
                        },
                        child: Text(
                          userController.btnText.value,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () {
                          userController.newAdding();
                        },
                        child: const Text(
                          "إعادة تعيين",
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 20),
              const Text(
                'قائمة المستخدمين',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 15),
              Obx(
                () {
                  if (userController.users.isEmpty) {
                    if (userController.statusRequest == StatusRequest.loading) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }
                    return const Center(child: Text('لا يوجد مستخدمون'));
                  }
                  var textstyle1 = TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColor.primaryColor,
                  );
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      border: TableBorder(
                        horizontalInside:
                            BorderSide(color: AppColor.grey, width: 1.5),
                        verticalInside:
                            BorderSide(color: AppColor.grey, width: 1.5),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.background,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey,
                            spreadRadius: 5,
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      columns: [
                        DataColumn(
                          label: Text('رقم', style: textstyle1),
                        ),
                        DataColumn(label: Text('الاسم', style: textstyle1)),
                        DataColumn(
                          label: Text(' الصلاحيات', style: textstyle1),
                        ),
                        DataColumn(
                          label: Text('الحساب المرتبط به', style: textstyle1),
                        ),
                        DataColumn(
                          label: Text('نشط', style: textstyle1),
                        ),
                        DataColumn(
                          label: Text('تعديل', style: textstyle1),
                        ),
                        DataColumn(
                          label: Text('حذف', style: textstyle1),
                        ),
                      ],
                      rows: userController.users.asMap().entries.map((entry) {
                        int index = entry.key;
                        var user = entry.value;
                        var style = TextStyle(
                          color: AppColor.black,
                          fontWeight: FontWeight.w500,
                        );

                        return DataRow(
                          color: WidgetStateProperty.resolveWith<Color?>(
                            (Set<WidgetState> states) {
                              if (index % 2 == 0) {
                                return AppColor.primaryColor.withOpacity(0.1);
                              }
                              return null;
                            },
                          ),
                          cells: [
                            DataCell(Text('${index + 1}', style: style)),
                            DataCell(Text(user.name, style: style)),
                            DataCell(Text(user.role, style: style)),
                            DataCell(Text(
                                userController.getAccountName(
                                    user.role, user.linkId),
                                style: style)),
                            DataCell(Text(user.status == '1' ? 'نعم' : 'لا',
                                style: style)),
                            DataCell(
                              IconButton(
                                icon: Icon(
                                  Icons.edit,
                                  color: AppColor.primaryColor2,
                                  size: 24,
                                ),
                                onPressed: () {
                                  userController.selectedRole.value = "";
                                  userController.selectedPerson.value = "";
                                  userController.editDataUser(user);
                                },
                              ),
                            ),
                            DataCell(
                              IconButton(
                                icon: Icon(
                                  Icons.delete,
                                  color: AppColor.primaryColor,
                                  size: 24,
                                ),
                                onPressed: () {
                                  userController.deleteUser(user.userId);
                                },
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
