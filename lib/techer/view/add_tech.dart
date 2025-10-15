import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:system_quran/center&school/data/model/identity_model.dart';
import 'package:system_quran/center&school/data/model/sociol_model.dart';
import 'package:system_quran/core/class/statusrequest.dart';
import 'package:system_quran/core/function/get_age.dart';
import '../../core/constant/color.dart';
import '../../core/function/get_number_phne_from_drive.dart';
import '../../linkapi.dart';
import '../controller/techer_controller.dart';
import 'widget/custom_dropdown.dart';

import 'widget/customtextformAuth.dart';

class AddTeacherPage extends StatelessWidget {
  final TeacherController controller = Get.put(TeacherController());
  AddTeacherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة مدرس'),
        centerTitle: true,
        backgroundColor: AppColor.primaryColor,
      ),
      body: Form(
        key: controller.formState,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            children: [
              const Text(
                'قم بتعبئة بيانات المدرس',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              CustomTextFormAuth(
                hintText: "ادخل اسم المدرس",
                labelText: "اسم المدرس",
                icondata: Icons.person,
                myController: controller.teacherNameController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'يرجى إدخال اسم المدرس';
                  }
                  return null;
                },
              ),
              GetBuilder<TeacherController>(builder: (context) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Obx(() => Row(
                          children: [
                            Radio(
                              value: true,
                              groupValue: controller.gender.value,
                              onChanged: (value) {
                                controller.gender.value = true;
                              },
                            ),
                            const Text('ذكر', style: TextStyle(fontSize: 16)),
                            Radio(
                              value: false,
                              groupValue: controller.gender.value,
                              onChanged: (value) {
                                controller.gender.value = false;
                              },
                            ),
                            const Text('أنثى', style: TextStyle(fontSize: 16)),
                          ],
                        )),
                  ],
                );
              }),
              GestureDetector(
                onTap: () => controller.selectDate(
                    context, controller.dateOfBirthController),
                child: AbsorbPointer(
                  child: CustomTextFormAuth(
                    hintText: "ادخل تاريخ الميلاد",
                    labelText: "تاريخ الميلاد",
                    icondata: Icons.calendar_today,
                    myController: controller.dateOfBirthController,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return 'يرجى إدخال تاريخ الميلاد';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 15),
              GetBuilder<TeacherController>(builder: (context) {
                return CustomDropdown(
                  label: 'نوع الهوية',
                  selectedItem: controller.selectedIdentityId!.value.isEmpty
                      ? null
                      : controller.selectedIdentityId!.value,
                  items: controller.ident.map((item) {
                    return DropdownMenuItem<String>(
                      value: item.id,
                      child: Text(item.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    controller.selectedIdentityId!.value = value!;
                  },
                );
              }),
              const SizedBox(height: 5),
              CustomTextFormAuth(
                hintText: "ادخل رقم الهوية",
                labelText: "رقم الهوية",
                icondata: Icons.perm_identity_outlined,
                myController: controller.identityNumController,
                keyboardType: TextInputType.number,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'يرجى إدخال المؤهل';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: "ادخل المؤهل",
                labelText: "المؤهل",
                icondata: Icons.school,
                myController: controller.qualificationController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'يرجى إدخال المؤهل';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              GestureDetector(
                onTap: () => controller.selectDate(
                    context, controller.qualificationDateController),
                child: AbsorbPointer(
                  child: CustomTextFormAuth(
                    hintText: "ادخل تاريخ المؤهل",
                    labelText: "تاريخ المؤهل",
                    icondata: Icons.calendar_today,
                    myController: controller.qualificationDateController,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return 'يرجى إدخال تاريخ المؤهل';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 15),
              GetBuilder<TeacherController>(builder: (controller) {
                return CustomDropdown(
                  label: 'الحالة الاجتماعية',
                  selectedItem: controller.selectedSocialId!.value.isEmpty
                      ? null
                      : controller.selectedSocialId!.value,
                  items: controller.social
                      .map((item) => DropdownMenuItem<String>(
                          value: item.id, child: Text(item.status)))
                      .toList(),
                  onChanged: (value) {
                    controller.selectedSocialId!.value = value!;
                    value == "2" || value == "3"
                        ? controller.childrenCountController.text = "0"
                        : null;
                    controller.update();
                  },
                );
              }),
              const SizedBox(height: 10),
              GetBuilder<TeacherController>(builder: (controller) {
                return CustomTextFormAuth(
                  hintText: "ادخل عدد الأولاد",
                  labelText: "عدد الأولاد",
                  icondata: Icons.child_care,
                  myController: controller.childrenCountController,
                  keyboardType: TextInputType.number,
                  enabled: controller.selectedSocialId!.value != '2' &&
                      controller.selectedSocialId!.value != '3',
                  valid: (value) {
                    if (value!.isEmpty) {
                      return null;
                    }
                    return null;
                  },
                );
              }),
              const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: "ادخل عمل آخر",
                labelText: "عمل آخر",
                icondata: Icons.work,
                myController: controller.lastJobController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'يرجى إدخال آخر عمل';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              CustomTextFormAuth(
                hintText: "ادخل عنوان العمل",
                labelText: "عنوان العمل",
                icondata: Icons.business,
                myController: controller.workAddressController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'يرجى إدخال عنوان العمل';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              CustomTextFormAuth(
                hintText: "ادخل عنوان السكن",
                labelText: "عنوان السكن",
                icondata: Icons.home,
                myController: controller.homeAddressController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'يرجى إدخال عنوان السكن';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              CustomTextFormAuth(
                hintText: "انقر على الايقونه للانتقال الى الهاتف",
                labelText: "رقم الهاتف",
                icondata: Icons.contact_phone,
                iconColor: Colors.blue,
                myController: controller.phoneController,
                keyboardType: TextInputType.phone,
                onTapIcon: () async {
                  try {
                    String? num = await getNumberPhone(context);
                    if (num != null) {
                      controller.phoneController.text = num;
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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Obx(() => Checkbox(
                        value: controller.canAddStudents.value,
                        onChanged: (val) {
                          controller.canAddStudents.value = val ?? false;
                        },
                      )),
                  const Text(
                    "يُسمح له بإضافة الطلاب",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 15),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Obx(() {
                  // print(
                  // "${AppLink.apiImageRoute}${controller.myServices.sharedPreferences.getString("schoolName")}/${controller.dataEditTeacher!.teacherImage}");
                  if (controller.dataEditTeacher != null) {
                    if (controller.myFile != null) {
                      return Image.file(
                        File(controller.selectedImage.value),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      );
                    } else if (controller
                        .dataEditTeacher!.teacherImage.isNotEmpty) {
                      print(
                          "${AppLink.apiImageRoute}${controller.myServices.sharedPreferences.getString("schoolName")}/${controller.dataEditTeacher!.teacherImage}");
                      return Image.network(
                        "${AppLink.apiImageRoute}${controller.myServices.sharedPreferences.getString("schoolName")}/${controller.dataEditTeacher!.teacherImage}",
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      );
                    } else {
                      return const Text('لا توجد صورة مختارة');
                    }
                  } else {
                    if (controller.selectedImage.isNotEmpty) {
                      if (controller.statusRequest == StatusRequest.loading) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      return Image.file(
                        File(controller.selectedImage.value),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      );
                    } else {
                      return const Text('لا توجد صورة مختارة');
                    }
                  }
                }),
              ),
              MaterialButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (BuildContext context) {
                      return Container(
                        padding: const EdgeInsets.all(20),
                        height: 250,
                        width: double.infinity,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            const Text(
                              'اختر صورة',
                              style: TextStyle(fontSize: 20),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: () async {
                                XFile? xFile = await ImagePicker()
                                    .pickImage(source: ImageSource.gallery);
                                if (xFile?.path != null) {
                                  File compressedFile = await controller
                                      .compressImage(File(xFile!.path));
                                  controller.myFile = compressedFile;
                                  controller.selectedImage.value =
                                      compressedFile.path;
                                }
                                Navigator.of(context).pop();
                              },
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.browse_gallery_outlined),
                                  SizedBox(width: 20),
                                  Text('من المعرض'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: () async {
                                XFile? xFile = await ImagePicker()
                                    .pickImage(source: ImageSource.camera);
                                if (xFile?.path != null) {
                                  File compressedFile = await controller
                                      .compressImage(File(xFile!.path));
                                  controller.myFile = compressedFile;
                                  controller.selectedImage.value =
                                      compressedFile.path;
                                  controller.update();
                                }
                                Navigator.of(context).pop();
                              },
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.camera),
                                  SizedBox(width: 20),
                                  Text('من الكاميرا'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
                color: controller.myFile == null ? Colors.blue : Colors.green,
                child: const Text("اختيار صورة"),
              ),
              const SizedBox(height: 20),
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
                      color: const Color.fromARGB(255, 53, 226, 30),
                      onPressed: () {
                        controller.clearForm();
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
                  GetBuilder<TeacherController>(builder: (controller) {
                    return controller.statusRequest == StatusRequest.loading
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : Container(
                            margin: const EdgeInsets.symmetric(vertical: 10),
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
                                controller.btnAddText.value, // إضافة
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w900),
                              ),
                            ),
                          );
                  }),
                ],
              ),
              const SizedBox(height: 20),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Obx(() {
                  if (controller.teachers.isEmpty) {
                    if (controller.statusRequest == StatusRequest.loading) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }
                    return Center(
                      child: Text(
                        "لا توجد بيانات للمدرسين.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  } else {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columnSpacing: 20,
                        horizontalMargin: 20,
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
                              'اسم المدرس',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'الجنس',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'تاريخ الميلاد',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'العمر',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'نوع الهوية',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'رقم الهوية',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'المؤهل',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'الحالة الاجتماعية',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'عدد الأولاد',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'آخر عمل',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'عنوان العمل',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'عنوان السكن',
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
                        rows: controller.teachers.map((teacher) {
                          var style = TextStyle(
                            color: AppColor.black,
                            fontWeight: FontWeight.w500,
                          );

                          return DataRow(
                            color: WidgetStateProperty.resolveWith<Color?>(
                              (Set<WidgetState> states) {
                                if (controller.teachers.indexOf(teacher) % 2 ==
                                    0) {
                                  return AppColor.primaryColor.withOpacity(0.1);
                                }
                                return null;
                              },
                            ),
                            cells: [
                              DataCell(Text(teacher.name, style: style)),
                              DataCell(Text(
                                  teacher.gender == "1" ? 'ذكر' : 'أنثى',
                                  style: style)),
                              DataCell(Text(teacher.dateOfBirth, style: style)),
                              DataCell(Text(getAge(teacher.dateOfBirth),
                                  style: style)),
                              DataCell(
                                Text(
                                  controller.ident
                                      .firstWhere(
                                        (iden) => iden.id == teacher.scoilState,
                                        orElse: () => IdentityTypeModel(
                                            id: "id", name: "status"),
                                      )
                                      .name,
                                  style: style,
                                ),
                              ),
                              DataCell(Text(teacher.identityNum, style: style)),
                              DataCell(
                                  Text(teacher.qualification, style: style)),
                              DataCell(
                                Text(
                                  controller.social
                                      .firstWhere(
                                        (soci) => soci.id == teacher.scoilState,
                                        orElse: () => SocialStatusModel(
                                            id: "id", status: "status"),
                                      )
                                      .status,
                                  style: style,
                                ),
                              ),
                              DataCell(Text(teacher.childrenCount.toString(),
                                  style: style)),
                              DataCell(Text(teacher.lastJob, style: style)),
                              DataCell(Text(teacher.workAddress, style: style)),
                              DataCell(Text(teacher.homeAddress, style: style)),
                              DataCell(Text(teacher.phone, style: style)),
                              DataCell(
                                IconButton(
                                  icon: Icon(
                                    Icons.edit,
                                    color: AppColor.primaryColor2,
                                    size: 24,
                                  ),
                                  onPressed: () {
                                    controller.editDataTeacher(teacher);
                                  },
                                ),
                              ),
                              DataCell(
                                IconButton(
                                  icon: Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                    size: 24,
                                  ),
                                  onPressed: () {
                                    controller.deleteTeacher(
                                        teacher.id, teacher.teacherImage);
                                  },
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    );
                  }
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
