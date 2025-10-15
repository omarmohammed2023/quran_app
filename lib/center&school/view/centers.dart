import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/class/statusrequest.dart';
import '../../core/constant/color.dart';
import '../../techer/view/widget/customtextformAuth.dart';
import '../controller/center_controller.dart';

class CenterScreen extends StatelessWidget {
  CenterScreen({super.key});
  final CenterController controller = Get.put(CenterController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('75'.tr),
        centerTitle: true,
        backgroundColor: AppColor.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
            Form(
              key: controller.formState,
              child: Column(
                children: [
                  Text(
                    '76'.tr, // قم بتعبئة بيانات المركز
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  CustomTextFormAuth(
                    hintText: "77".tr, // ادخل اسم المركز
                    labelText: "78".tr, // اسم المركز
                    icondata: Icons.business,
                    myController: controller.centerNameController,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return '79'.tr; // يرجى إدخال اسم المركز
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  CustomTextFormAuth(
                    hintText: "80".tr, // ادخل رقم الهاتف
                    labelText: "81".tr, // رقم الهاتف
                    icondata: Icons.phone,
                    myController: controller.centerPhoneController,
                    keyboardType: TextInputType.phone,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return '82'.tr; // يرجى إدخال رقم الهاتف
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  CustomTextFormAuth(
                    hintText: "83".tr, // ادخل عنوان المركز
                    labelText: "84".tr, // عنوان المركز
                    icondata: Icons.location_on,
                    myController: controller.centerAddressController,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return '85'.tr; // يرجى إدخال عنوان المركز
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  CustomTextFormAuth(
                    hintText: "86".tr, // ادخل البريد الإلكتروني
                    labelText: "87".tr, // البريد الإلكتروني
                    icondata: Icons.email,
                    myController: controller.centerEmailController,
                    keyboardType: TextInputType.emailAddress,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return '88'.tr; // يرجى إدخال البريد الإلكتروني
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => controller.selectDate(
                        context, controller.centerDateController),
                    child: AbsorbPointer(
                      child: CustomTextFormAuth(
                        hintText: "89".tr, // ادخل تاريخ الاضافة
                        labelText: "90".tr, // تاريخ الاضافة
                        icondata: Icons.calendar_today,
                        myController: controller.centerDateController,
                        valid: (value) {
                          if (value!.isEmpty) {
                            return '91'.tr; // يرجى إدخال تاريخ الاضافة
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
                            controller.newAdding();
                          },
                          child: Text(
                            "92".tr, // جديد
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 20.w,
                      ),
                      GetBuilder<CenterController>(builder: (context) {
                        return controller.statusRequest == StatusRequest.loading
                            ? Center(
                                child: CircularProgressIndicator(),
                              )
                            : Container(
                                margin:
                                    const EdgeInsets.symmetric(vertical: 10),
                                height: 40,
                                child: MaterialButton(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 80, vertical: 0),
                                  textColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  color: AppColor.primaryColor2,
                                  onPressed: () {
                                    controller.addOrEdit();
                                  },
                                  child: Text(
                                    "93".tr, // إضافة
                                    style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w900),
                                  ),
                                ),
                              );
                      }),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '94'.tr, // المراكز الموجودة
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Obx(() {
                if (controller.centers.isEmpty) {
                  return Center(
                    child: Text(
                      "لا توجد مراكز.",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                } else {
                  return DataTable(
                    columnSpacing: 20,
                    horizontalMargin: 20,
                    headingRowHeight: 50,
                    border: TableBorder(
                      horizontalInside:
                          BorderSide(color: Colors.grey[400]!, width: 1.5),
                      verticalInside:
                          BorderSide(color: Colors.grey[400]!, width: 1.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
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
                          'اسم المركز',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'عنوان المركز',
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
                    rows: controller.centers.asMap().entries.map((entry) {
                      int index = entry.key;
                      var center = entry.value;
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
                          DataCell(Text(center.name, style: style)),
                          DataCell(Text(center.address, style: style)),
                          DataCell(Text(center.phone, style: style)),
                          DataCell(Text(center.email, style: style)),
                          DataCell(
                            IconButton(
                              icon: Icon(
                                Icons.edit,
                                color: AppColor.primaryColor2,
                                size: 24,
                              ),
                              onPressed: () {
                                controller.editDataCenter(center);
                              },
                            ),
                          ),
                          DataCell(
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                                size: 24,
                              ),
                              onPressed: () {
                                controller.deleteCenter(center.id);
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
