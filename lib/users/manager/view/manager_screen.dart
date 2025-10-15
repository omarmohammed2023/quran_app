import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:system_quran/users/manager/controller/manager_controller.dart';
import '../../../core/class/statusrequest.dart';
import '../../../core/constant/color.dart';
import '../../../core/function/get_number_phne_from_drive.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';

class AddManagerScreen extends StatelessWidget {
  AddManagerScreen({super.key});
  final ManagerController controller = Get.put(ManagerController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
            Form(
              key: controller.formState,
              child: Column(
                children: [
                  const Text(
                    'قم بتعبئة بيانات المدير',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextFormAuth(
                          hintText: "ادخل اسم المدير",
                          labelText: "اسم المدير",
                          icondata: Icons.person,
                          myController: controller.managerNameController,
                          valid: (value) {
                            if (value!.isEmpty) {
                              return 'يرجى إدخال اسم المدير';
                            }
                            return null;
                          },
                        ),
                      ),
                      Row(
                        children: [
                          Obx(() => Checkbox(
                                activeColor: AppColor.primaryColor2,
                                value: controller.isManagerActive.value,
                                onChanged: (value) {
                                  controller.isManagerActive.value = value!;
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
                    hintText: "انقر على الايقونه للانتقال الى الهاتف",
                    labelText: "رقم الهاتف",
                    icondata: Icons.contact_phone,
                    iconColor: Colors.blue,
                    myController: controller.managerPhoneController,
                    keyboardType: TextInputType.phone,
                    onTapIcon: () async {
                      try {
                        String? num = await getNumberPhone(context);
                        if (num != null) {
                          controller.managerPhoneController.text = num;
                        }
                      } catch (e) {
                        Get.snackbar(
                            'خطأ', 'حدث خطأ أثناء الحقول على رقم الهاتف: $e');
                      }
                    },
                    valid: (value) {
                      if (value!.isEmpty) {
                        return 'يرجى إدخال رقم الهاتف';
                      }
                      if (value.length >= 10) {
                        return "الرقم غير صحيح يجب ان يكون اقل من 10";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  CustomTextFormAuth(
                    hintText: "ادخل البريد الإلكتروني",
                    labelText: "البريد الإلكتروني",
                    icondata: Icons.email,
                    myController: controller.managerEmailController,
                    keyboardType: TextInputType.emailAddress,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return 'يرجى إدخال البريد الإلكتروني';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  GestureDetector(
                    onTap: () {
                      controller.selectDate(context, controller.dateController);
                    },
                    child: AbsorbPointer(
                      child: CustomTextFormAuth(
                        hintText: "التاريخ الإضافة",
                        labelText: "التاريخ ",
                        icondata: Icons.calendar_today,
                        myController: controller.dateController,
                        valid: (value) {
                          if (value!.isEmpty) {
                            return 'يرجى تحديد تاريخ ';
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Obx(() {
                    return CustomDropdown(
                      label: "المدارس",
                      selectedItem: controller.selectedSchoolId.value.isEmpty
                          ? null
                          : controller.selectedSchoolId.value,
                      items: controller.school.map((stu) {
                        return DropdownMenuItem<String>(
                          value: stu.id,
                          child: Text(stu.name),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        controller.selectedSchoolId.value = newValue!;
                      },
                    );
                  }),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'لديه صلاحية مدير المركز',
                        style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.red),
                      ),
                      Obx(() => Checkbox(
                            activeColor: AppColor.primaryColor2,
                            value: controller.isManagerCenter.value,
                            onChanged: (value) {
                              controller.isManagerCenter.value = value!;
                            },
                          )),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    height: 40,
                    child: MaterialButton(
                      textColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      color: const Color.fromARGB(255, 125, 252, 109),
                      onPressed: () {
                        controller.addOrEdit();
                      },
                      child: const Text(
                        "إضافة مدير",
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'المدراء الموجودون',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Obx(() {
                if (controller.managers.isEmpty) {
                  if (controller.statusRequest == StatusRequest.loading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  return const Text("لا توجد مدراء.");
                } else {
                  return DataTable(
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
                        label: Text(
                          'اسم المدير',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'رقم الهاتف',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'البريد الإلكتروني',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'المدرسة',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'نشط',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'مدير مركز',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'تعديل',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'حذف',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                    ],
                    rows: controller.managers.asMap().entries.map((entry) {
                      int index = entry.key;
                      var manager = entry.value;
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
                          DataCell(
                            Text(manager.name, style: style),
                          ),
                          DataCell(
                            Text(manager.phone ?? 'غير متوفر', style: style),
                          ),
                          DataCell(
                            Text(manager.email, style: style),
                          ),
                          DataCell(
                            Text(manager.schoolId, style: style),
                          ),
                          DataCell(
                            Text(manager.isActive == '1' ? 'نعم' : 'لا',
                                style: style),
                          ),
                          DataCell(
                            Text(manager.isCenterManager == '1' ? 'نعم' : 'لا',
                                style: style),
                          ),
                          DataCell(
                            IconButton(
                              icon: Icon(
                                Icons.edit,
                                color: AppColor.primaryColor2,
                                size: 24,
                              ),
                              onPressed: () {
                                controller.editDataManager(manager);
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
                                controller.deleteManager(manager.id);
                              },
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  );
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}
