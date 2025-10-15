import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/class/statusrequest.dart';
import '../../core/constant/color.dart';
import '../../core/function/get_number_phne_from_drive.dart';
import '../../linkapi.dart';
import '../../student/controller/student_controller.dart';
import '../../techer/view/widget/custom_dropdown.dart';
import '../../techer/view/widget/customtextformAuth.dart';
import '../controller/school_controller.dart';
import '../data/model/centers_model.dart';

class SchoolScreen extends StatelessWidget {
  final SchoolController schoolController = Get.put(SchoolController());

  SchoolScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('46'.tr, style: TextStyle(color: AppColor.black)),
        centerTitle: true,
        backgroundColor: AppColor.primaryColor,
      ),
      body: Form(
        key: schoolController.formState,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            children: [
              Text(
                '47'.tr,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomTextFormAuth(
                      hintText: '48'.tr,
                      labelText: '49'.tr,
                      icondata: Icons.school,
                      myController: schoolController.schoolNameController,
                      valid: (value) {
                        if (value!.isEmpty) {
                          return '50'.tr;
                        }
                        return null;
                      },
                    ),
                  ),
                  Row(
                    children: [
                      Obx(() => Checkbox(
                            activeColor: AppColor.primaryColor2,
                            value: schoolController.isSchoolActive.value,
                            onChanged: (value) {
                              schoolController.isSchoolActive.value = value!;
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
              // const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: 'ادخل اسم المدرسة بالانجليزية'.tr,
                labelText: 'الاسم بالانجليزية'.tr,
                icondata: Icons.school,
                myController: schoolController.schoolNameEnController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return '50'.tr;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Obx(() => Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'نوع المدرسه :'.tr,
                        style: TextStyle(
                            fontSize: 18.sp, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(width: 13.w),
                      Radio(
                        value: true,
                        groupValue: schoolController.isBoy.value,
                        onChanged: (value) {
                          schoolController.isBoy.value = true;
                        },
                      ),
                      const Text('بنين', style: TextStyle(fontSize: 16)),
                      Radio(
                        value: false,
                        groupValue: schoolController.isBoy.value,
                        onChanged: (value) {
                          schoolController.isBoy.value = false;
                        },
                      ),
                      const Text('بنات', style: TextStyle(fontSize: 16)),
                    ],
                  )),

              CustomTextFormAuth(
                hintText: "انقر على الايقونه للانتقال الى الهاتف",
                labelText: " رقم الهاتف المدرسه",
                icondata: Icons.contact_phone,
                iconColor: Colors.blue,
                myController: schoolController.schoolPhoneController,
                keyboardType: TextInputType.phone,
                onTapIcon: () async {
                  try {
                    String? num = await getNumberPhone(context);
                    if (num != null) {
                      schoolController.schoolPhoneController.text = num;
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
                  if (value.length >= 20) {
                    return "الرقم غير صحيح يجب ان يكون اقل من 10";
                  } else if (value.length <= 5) {
                    return "الرقم غير صحيح يجب ان يكون اكبر من 5";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: '54'.tr,
                labelText: '55'.tr,
                icondata: Icons.location_on,
                myController: schoolController.schoolAddressController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return '56'.tr;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: '57'.tr,
                labelText: '58'.tr,
                icondata: Icons.email,
                myController: schoolController.schoolEmailController,
                keyboardType: TextInputType.emailAddress,
                valid: (value) {
                  if (value!.isEmpty) {
                    return '59'.tr;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: 'أدخل عدد المدرسين',
                labelText: 'عدد المدرسين',
                icondata: Icons.person,
                myController: schoolController.teacherCountController,
                keyboardType: TextInputType.number,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'الرجاء إدخال عدد المدرسين';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: CustomTextFormAuth(
                      hintText: ' عدد الحلقات',
                      labelText: 'عدد الحلقات',
                      icondata: Icons.class_,
                      myController: schoolController.classroomCountController,
                      keyboardType: TextInputType.number,
                      valid: (value) {
                        if (value!.isEmpty) {
                          return 'الرجاء إدخال عدد الحلقات';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    child: CustomTextFormAuth(
                      hintText: ' عدد الطلاب',
                      labelText: 'عدد الطلاب',
                      icondata: Icons.people,
                      myController: schoolController.studentCountController,
                      keyboardType: TextInputType.number,
                      valid: (value) {
                        if (value!.isEmpty) {
                          return 'الرجاء إدخال عدد الطلاب';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: 'ملاحظات المدرسة',
                labelText: 'الملاحظات',
                icondata: Icons.note,
                myController: schoolController.schoolNotesController,
                valid: (value) {
                  return null;
                },
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => schoolController.selectDate(
                    context, schoolController.centerDateController),
                child: AbsorbPointer(
                  child: CustomTextFormAuth(
                    hintText: '60'.tr,
                    labelText: '61'.tr,
                    icondata: Icons.calendar_today,
                    myController: schoolController.centerDateController,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return '62'.tr;
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 10),
              GetBuilder<SchoolController>(builder: (controller) {
                return CustomDropdown(
                  label: '63'.tr,
                  selectedItem: schoolController.selectedCenterId!.value,
                  items: schoolController.centers.map((center) {
                    return DropdownMenuItem<String>(
                      value: center.id,
                      child: Text(center.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      var selectedCenter = schoolController.centers.firstWhere(
                        (center) => center.id == value,
                      );
                      schoolController.selectedCenterId!.value =
                          selectedCenter.id;
                      schoolController.update();
                    }
                  },
                );
              }),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 15),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Obx(() {
                  if (schoolController.dataEditSchool != null) {
                    if (schoolController.myFile != null) {
                      return Image.file(
                        File(schoolController.selectedImage.value),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      );
                    } else if (schoolController
                        .dataEditSchool!.images.isNotEmpty) {
                      print(
                          "${AppLink.apiImageRoute}images_school/${schoolController.dataEditSchool!.images}");
                      return Image.network(
                        "${AppLink.apiImageRoute}images_school/${schoolController.dataEditSchool!.images}",
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      );
                    } else {
                      return const Text('لا توجد صورة مختارة');
                    }
                  } else {
                    if (schoolController.selectedImage.isNotEmpty) {
                      return Image.file(
                        File(schoolController.selectedImage.value),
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
                                  // ضغط الصورة
                                  File compressedFile =
                                      await StudentController()
                                          .compressImage(File(xFile!.path));
                                  schoolController.myFile = compressedFile;
                                  schoolController.selectedImage.value =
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
                                  // ضغط الصورة
                                  File compressedFile =
                                      await StudentController()
                                          .compressImage(File(xFile!.path));
                                  schoolController.myFile = compressedFile;
                                  schoolController.selectedImage.value =
                                      compressedFile.path;
                                  schoolController.update();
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
                color: schoolController.myFile == null
                    ? Colors.blue
                    : Colors.green,
                child: const Text("اختيار صورة"),
              ),
              const SizedBox(height: 20),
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
                        schoolController.newAdding();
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
                  GetBuilder<SchoolController>(builder: (context2) {
                    return schoolController.statusRequest ==
                            StatusRequest.loading
                        ? Center(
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
                                schoolController.addOrEdit(context);
                              },
                              child: Text(
                                "93".tr, // إضافة
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w900),
                              ),
                            ),
                          );
                  }),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                '65'.tr,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 15),
              GetBuilder<SchoolController>(
                builder: (controller) {
                  if (controller.centers.isEmpty) {
                    return Center(child: Text('65'.tr));
                  }

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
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
                            '67'.tr,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            '68'.tr,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            '69'.tr,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            'نوع المدرسة',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            '70'.tr,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            '71'.tr,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            '72'.tr,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            '73'.tr,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            '74'.tr,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                      ],
                      rows: controller.schools.asMap().entries.map((entry) {
                        int index = entry.key;
                        var school = entry.value;
                        var center = controller.centers.firstWhere(
                          (center) => center.id == school.centerId,
                          orElse: () => CenterModel(
                            id: '',
                            name: 'غير محدد',
                            phone: '',
                            address: '',
                            email: '',
                            dateAdding: '',
                          ),
                        );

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
                            DataCell(Text(school.name, style: style)),
                            DataCell(Text(school.phone, style: style)),
                            DataCell(Text(school.isBoy == "1" ? "بنين" : "بنات",
                                style: style)),
                            DataCell(Text(school.address, style: style)),
                            DataCell(Text(school.email, style: style)),
                            DataCell(Text(center.name, style: style)),
                            DataCell(
                              IconButton(
                                icon: Icon(
                                  Icons.edit,
                                  color: AppColor.primaryColor2,
                                  size: 24,
                                ),
                                onPressed: () {
                                  schoolController.editDataSchool(school);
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
                                  schoolController.deleteSchool(
                                      school.id, school.images);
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



//  Expanded(
//                     child: CustomTextFormAuth(
//                       hintText: '48'.tr,
//                       labelText: '49'.tr,
//                       icondata: Icons.school,
//                       myController: schoolController.schoolNameController,
//                       valid: (value) {
//                         if (value!.isEmpty) {
//                           return '50'.tr;
//                         }
//                         return null;
//                       },
//                       onChange: (value) async {
//                         if (value.isNotEmpty) {
//                           var translation = await translator.translate(value,
//                               from: 'ar', to: 'en');
//                           schoolController.schoolNameEnController.text =
//                               translation.text;
//                         }
//                       },
//                     ),
//                   ),
//                   Row(
//                     children: [
//                       Obx(() => Checkbox(
//                             activeColor: Colors.blueAccent,
//                             value: schoolController.isSchoolActive.value,
//                             onChanged: (value) {
//                               schoolController.isSchoolActive.value = value!;
//                             },
//                           )),
//                        Text('نشط', style: TextStyle(fontSize: 16)),
//                     ],
//                   ),
//                 ],
//               ),
//               CustomTextFormAuth(
//                 hintText: 'ادخل اسم المدرسة بالإنجليزية'.tr,
//                 labelText: 'الاسم بالإنجليزية'.tr,
//                 icondata: Icons.school,
//                 myController: schoolController.schoolNameEnController,
//                 valid: (value) {
//                   if (value!.isEmpty) {
//                     return '50'.tr;
//                   }
//                   return null;
//                 },
//               ),