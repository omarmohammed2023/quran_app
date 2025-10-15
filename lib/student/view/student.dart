import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:system_quran/core/function/get_age.dart';
import 'package:system_quran/student/data/model/class_model.dart';
import '../../core/class/statusrequest.dart';
import '../../core/constant/color.dart';
import '../../linkapi.dart';
import '../../techer/view/widget/custom_dropdown.dart';
import '../../techer/view/widget/customtextformAuth.dart';
import '../controller/student_controller.dart';

class AddStudentPage extends StatelessWidget {
  final StudentController controller = Get.put(StudentController());
  AddStudentPage({super.key});
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة طالب'),
        centerTitle: true,
        backgroundColor: AppColor.primaryColor,
      ),
      body: Form(
        key: controller.formState,
        child: SingleChildScrollView(
          controller: controller.scrollController,
          padding: const EdgeInsets.all(15.0),
          child: Column(
            children: [
              const Text(
                'قم بتعبئة بيانات الطالب',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              CustomTextFormAuth(
                hintText: "ادخل اسم الطالب",
                labelText: "اسم الطالب",
                icondata: Icons.person,
                myController: controller.studentNameController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'يرجى إدخال اسم الطالب';
                  }
                  return null;
                },
              ),
              GetBuilder<StudentController>(builder: (context) {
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
                onTap: () => controller.selectDate(context, controller.dateOfBirthController),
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
              GetBuilder<StudentController>(builder: (context) {
                return CustomDropdown(
                  label: 'الصف',
                  selectedItem:
                      controller.selectedIdentityId!.value.isEmpty ? null : controller.selectedIdentityId!.value,
                  items: controller.classes.map((item) {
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
              const SizedBox(height: 15),
              CustomTextFormAuth(
                hintText: "يدرس بمدرسة",
                labelText: "اسم المدرسة",
                icondata: Icons.school_outlined,
                myController: controller.schoolNameController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'يرجى إدخال اسم المدرسة';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              SizedBox(
                height: 60,
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    SizedBox(
                      width: 280.w,
                      child: GetBuilder<StudentController>(builder: (controller) {
                        return CustomDropdown(
                          label: 'ولي الأمر',
                          selectedItem:
                              controller.selectedParentId!.value.isEmpty ? null : controller.selectedParentId!.value,
                          items: controller.parent.map((item) {
                            return DropdownMenuItem<String>(
                              value: item.parentId,
                              child: Text(item.parentName),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              controller.selectedParentId!.value = value;
                            }
                          },
                        );
                      }),
                    ),
                    // الفصل بين الأجزاء التي تتطلب تحديثًا
                    GetBuilder<StudentController>(builder: (controller) {
                      return IconButton(
                        onPressed: () async {
                          if (controller.parent.isNotEmpty) {
                            controller.goToParent();
                          } else {
                            controller.fetchStudents();
                          }
                        },
                        icon: Icon(
                          controller.parent.isNotEmpty ? Icons.person_add_alt : Icons.refresh,
                          size: 30,
                          color: AppColor.primaryColor2,
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const Text('حالة الطالب:', style: TextStyle(fontSize: 16)),
                  Obx(() {
                    return Row(
                      children: [
                        Radio(
                          value: true,
                          groupValue: controller.isActive.value,
                          onChanged: (value) {
                            controller.isActive.value = true;
                          },
                        ),
                        const Text('نشط'),
                        Radio(
                          value: false,
                          groupValue: controller.isActive.value,
                          onChanged: (value) {
                            controller.isActive.value = false;
                          },
                        ),
                        const Text('غير نشط'),
                      ],
                    );
                  }),
                ],
              ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 15),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Obx(() {
                  if (controller.dataEditStudent != null) {
                    if (controller.myFile != null) {
                      return Image.file(
                        File(controller.selectedImage.value),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.broken_image, size: 60, color: Colors.grey);
                        },
                      );
                    } else if (controller.dataEditStudent!.studentImage!.isNotEmpty) {
                      return Image.network(
                        "${AppLink.apiImageRoute}${controller.myServices.sharedPreferences.getString("schoolName")}/${controller.dataEditStudent!.studentImage}?v=${DateTime.now().millisecondsSinceEpoch}", // 👈 إضافة كاش-بستر
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.broken_image, size: 60, color: Colors.grey);
                        },
                      );
                    } else {
                      return const Text('لا توجد صورة مختارة');
                    }
                  } else {
                    if (controller.selectedImage.isNotEmpty) {
                      return Image.file(
                        File(controller.selectedImage.value),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.broken_image, size: 60, color: Colors.grey);
                        },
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
                                XFile? xFile = await ImagePicker().pickImage(source: ImageSource.gallery);
                                if (xFile?.path != null) {
                                  // ضغط الصورة

                                  await Future.delayed(const Duration(seconds: 2), () async {
                                    File compressedFile = await controller.compressImage(File(xFile!.path));
                                    controller.myFile = compressedFile;
                                    controller.selectedImage.value = compressedFile.path;
                                  });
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
                                XFile? xFile = await ImagePicker().pickImage(source: ImageSource.camera);

                                if (xFile?.path != null) {
                                  // ضغط الصورة
                                  await Future.delayed(const Duration(seconds: 2), () async {
                                    File compressedFile = await controller.compressImage(File(xFile!.path));
                                    controller.myFile = compressedFile;
                                    controller.selectedImage.value = compressedFile.path;
                                  });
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
                      child: const Text(
                        "جديد",
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                  SizedBox(width: 20.w),
                  GetBuilder<StudentController>(builder: (controller) {
                    return controller.statusRequest != StatusRequest.loading
                        ? Container(
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            height: 40,
                            child: MaterialButton(
                              padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 0),
                              textColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              color: AppColor.primaryColor2,
                              onPressed: () {
                                controller.addOrEdit(context);
                              },
                              child: Text(
                                controller.btnAddText.value,
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                              ),
                            ),
                          )
                        : Center(
                            child: Column(
                              children: [
                                CircularProgressIndicator(
                                  strokeWidth: 5,
                                  backgroundColor: Colors.grey[300],
                                  valueColor: AlwaysStoppedAnimation<Color>(AppColor.primaryColor),
                                ),
                                SizedBox(height: 10.w),
                                const Text(
                                  "قد يستغرق بعض ثوانٍ ...",
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          );
                  }),
                ],
              ),
              const SizedBox(height: 20),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Obx(() {
                  TextStyle style1 = TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColor.primaryColor,
                  );
                  if (controller.searchStudents.isEmpty && controller.students.isEmpty) {
                    return const Text("لا توجد بيانات للطلاب.");
                  } else {
                    return DataTable(
                      border: TableBorder(
                        horizontalInside: BorderSide(color: AppColor.grey, width: 1.5),
                        verticalInside: BorderSide(color: AppColor.grey, width: 1.5),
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
                        // عمود رقم التسلسل
                        DataColumn(
                          label: Text(
                            '#',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: SizedBox(
                            width: 160, // عرض الحقل
                            child: TextField(
                              controller: searchController,
                              focusNode: searchFocusNode,
                              decoration: InputDecoration(
                                hintStyle: TextStyle(color: AppColor.primaryColor),
                                hintText: 'ابحث باسم الطالب .....',
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onChanged: (value) {
                                // قم بتنفيذ البحث هنا
                                controller.filterStudents(value);
                              },
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text('الجنس', style: style1),
                        ),
                        DataColumn(
                          label: Text('تاريخ الميلاد', style: style1),
                        ),
                        DataColumn(
                          label: Text('العمر', style: style1),
                        ),
                        DataColumn(
                          label: Text('الصف', style: style1),
                        ),
                        DataColumn(
                          label: Text('حالة الطالب', style: style1),
                        ),
                        DataColumn(
                          label: Text(' اسم المدرسة', style: style1),
                        ),
                        DataColumn(
                          label: Text('مرتبط بحلقة', style: style1),
                        ),
                        DataColumn(label: Text('تعديل', style: style1)),
                        DataColumn(
                          label: Text('حذف', style: style1),
                        ),
                      ],
                      rows: (controller.searchStudents.isEmpty && searchController.text.isEmpty)
                          ? controller.students
                              .take(controller.visibleCount.value)
                              .toList()
                              .asMap()
                              .entries
                              .map((entry) {
                              int index = entry.key;
                              var student = entry.value;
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
                                  // رقم التسلسل
                                  DataCell(Text((index + 1).toString(), style: style)),
                                  DataCell(Text(student.studentName, style: style)),
                                  DataCell(Text(
                                    student.gender == "1" ? 'ذكر' : 'أنثى',
                                    style: style,
                                  )),
                                  DataCell(Text(
                                    student.dateOfBirth.toString(),
                                    style: style,
                                  )),
                                  DataCell(Text(
                                    getAge(student.dateOfBirth.toString()),
                                    style: style,
                                  )),
                                  DataCell(Text(
                                    controller.classes
                                        .firstWhere(
                                          (classes) => classes.id == student.classId.toString(),
                                          orElse: () => ClassModel(id: "id", name: "status"),
                                        )
                                        .name,
                                    style: style,
                                  )),
                                  DataCell(Text(
                                    student.isActive == "1" ? 'نشط' : 'غير نشط',
                                    style: style,
                                  )),
                                  DataCell(Text(student.schoolName, style: style)),
                                  DataCell(Text(
                                    student.isGenitive == "1" ? "نعم" : "لا",
                                    style: style,
                                  )),
                                  DataCell(
                                    IconButton(
                                      icon: Icon(
                                        Icons.edit,
                                        color: AppColor.primaryColor2,
                                        size: 24,
                                      ),
                                      onPressed: () {
                                        controller.scrollToTop();
                                        controller.editDataStudent(student);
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
                                        controller.deleteStudent(
                                          student.studentId.toString(),
                                          student.studentImage!,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              );
                            }).toList()
                          : controller.searchStudents
                              .take(controller.visibleCount.value)
                              .toList()
                              .asMap()
                              .entries
                              .map((entry) {
                              int index = entry.key;
                              var student = entry.value;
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
                                  // رقم التسلسل
                                  DataCell(Text((index + 1).toString(), style: style)),
                                  DataCell(Text(student.studentName, style: style)),
                                  DataCell(Text(
                                    student.gender == "1" ? 'ذكر' : 'أنثى',
                                    style: style,
                                  )),
                                  DataCell(Text(
                                    student.dateOfBirth.toString(),
                                    style: style,
                                  )),
                                  DataCell(Text(
                                    getAge(student.dateOfBirth.toString()),
                                    style: style,
                                  )),
                                  DataCell(Text(
                                    controller.classes
                                        .firstWhere(
                                          (classes) => classes.id == student.classId.toString(),
                                          orElse: () => ClassModel(id: "id", name: "status"),
                                        )
                                        .name,
                                    style: style,
                                  )),
                                  DataCell(Text(
                                    student.isActive == "1" ? 'نشط' : 'غير نشط',
                                    style: style,
                                  )),
                                  DataCell(Text(student.schoolName, style: style)),
                                  DataCell(Text(
                                    student.isGenitive == "1" ? "نعم" : "لا",
                                    style: style,
                                  )),
                                  DataCell(
                                    IconButton(
                                      icon: Icon(
                                        Icons.edit,
                                        color: AppColor.primaryColor2,
                                        size: 24,
                                      ),
                                      onPressed: () {
                                        controller.scrollToTop();
                                        controller.editDataStudent(student);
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
                                        controller.deleteStudent(
                                          student.studentId.toString(),
                                          student.studentImage!,
                                        );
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
              const SizedBox(height: 20),
              Obx(() {
                final bool notAllShown = (controller.searchStudents.isEmpty
                        ? controller.students.length
                        : controller.searchStudents.length) >
                    controller.visibleCount.value;

                if (!notAllShown) return SizedBox();

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: ElevatedButton.icon(
                    onPressed: controller.isLoadingMore.value
                        ? null
                        : () {
                            controller.showAll();
                          },
                    icon: controller.isLoadingMore.value
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Icon(Icons.list_alt),
                    label: Text(
                      controller.isLoadingMore.value ? 'جاري التحميل...' : 'عرض الكل',
                      style: TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
