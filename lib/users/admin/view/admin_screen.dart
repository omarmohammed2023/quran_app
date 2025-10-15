import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/constant/color.dart';
import '../../../core/function/get_number_phne_from_drive.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../controller/admin_controller.dart';

class AddAdminScreen extends StatelessWidget {
  AddAdminScreen({super.key});
  final AdminController controller = Get.put(AdminController());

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
                          myController: controller.adminNameController,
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
                                value: controller.isAdminActive.value,
                                onChanged: (value) {
                                  controller.isAdminActive.value = value!;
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
                    myController: controller.adminPhoneController,
                    keyboardType: TextInputType.phone,
                    onTapIcon: () async {
                      try {
                        String? num = await getNumberPhone(context);
                        if (num != null) {
                          controller.adminPhoneController.text = num;
                        }
                      } catch (e) {
                        Get.snackbar(
                            'خطأ', 'حدث خطأ أثناء الحصول على رقم الهاتف: $e');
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
                    myController: controller.adminEmailController,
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
                      controller.selectDate(context);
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
                  Row(
                    children: [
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
                if (controller.admins.isEmpty) {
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
                          'نشط',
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
                    rows: controller.admins.asMap().entries.map((entry) {
                      int index = entry.key;
                      var Admin = entry.value;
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
                            Text(Admin.name, style: style),
                          ),
                          DataCell(
                            Text(Admin.phone ?? 'غير متوفر', style: style),
                          ),
                          DataCell(
                            Text(Admin.email, style: style),
                          ),
                          DataCell(
                            Text(Admin.isActive == '1' ? 'نعم' : 'لا',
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
                                controller.editDataAdmin(Admin);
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
                                controller.deleteAdmin(Admin.id);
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
