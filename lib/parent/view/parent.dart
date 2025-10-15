import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/function/get_number_phne_from_drive.dart';
import '../../core/class/statusrequest.dart';
import '../../core/constant/color.dart';
import '../../techer/view/widget/customtextformAuth.dart';
import '../controller/parent_controller.dart';

// ignore: must_be_immutable
class AddParentPage extends StatelessWidget {
  final ParentController controller = Get.put(ParentController());
  final searchParentController = TextEditingController();
  bool? goForStudent;
  AddParentPage({super.key})
      : goForStudent = (Get.arguments != null && Get.arguments['goForStudent'] != null)
            ? Get.arguments['goForStudent'] as bool
            : null;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة ولي أمر'),
        centerTitle: true,
        backgroundColor: AppColor.primaryColor,
      ),
      body: Form(
        key: controller.formState,
        child: SingleChildScrollView(
          controller: controller.scrollController,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                const Text(
                  'قم بتعبئة بيانات ولي الأمر',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                CustomTextFormAuth(
                  hintText: "ادخل اسم ولي الأمر",
                  labelText: "اسم ولي الأمر",
                  icondata: Icons.person,
                  myController: controller.parentNameController,
                  valid: (value) {
                    if (value!.isEmpty) {
                      return 'يرجى إدخال اسم ولي الأمر';
                    }
                    return null;
                  },
                ),
                CustomTextFormAuth(
                  hintText: "ادخل العمل",
                  labelText: " العمل",
                  icondata: Icons.work_outline,
                  myController: controller.workController,
                  valid: (value) {
                    if (value!.isEmpty) {
                      return 'يرجى إدخال عنوان العمل';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                CustomTextFormAuth(
                  hintText: "ادخل عنوان العمل",
                  labelText: "عنوان العمل",
                  icondata: Icons.business,
                  myController: controller.addressWorkController,
                  valid: (value) {
                    if (value!.isEmpty) {
                      return 'يرجى إدخال عنوان العمل';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                CustomTextFormAuth(
                  hintText: "ادخل عنوان السكن",
                  labelText: "عنوان السكن",
                  icondata: Icons.home,
                  myController: controller.addressHomeController,
                  valid: (value) {
                    if (value!.isEmpty) {
                      return 'يرجى إدخال عنوان السكن';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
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
                      Get.snackbar('خطأ', 'حدث خطأ أثناء الحصول على رقم الهاتف: $e');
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
                    hintText: "ادخل رقم الهاتف الثاني",
                    labelText: "رقم الهاتف الثاني",
                    icondata: Icons.contact_phone,
                    iconColor: Colors.blue,
                    myController: controller.secondaryPhoneController,
                    keyboardType: TextInputType.phone,
                    onTapIcon: () async {
                      try {
                        String? num = await getNumberPhone(context);
                        if (num != null) {
                          controller.secondaryPhoneController.text = num;
                        }
                      } catch (e) {
                        Get.snackbar('خطأ', 'حدث خطأ أثناء الحصول على رقم الهاتف: $e');
                      }
                    },
                    valid: (value) {
                      if (value!.isEmpty || value.toString() == "0") {
                        return null;
                      } else if (value.length >= 20) {
                        return "الرقم غير صحيح يجب ان يكون اقل من 20";
                      } else if (value.length <= 4) {
                        return "الرقم غير صحيح يجب ان يكون اكبر من 5";
                      }
                      return null;
                    }),
                const SizedBox(height: 20),
                GetBuilder<ParentController>(builder: (controller) {
                  return controller.statusRequest == StatusRequest.loading
                      ? const Center(
                          child: CircularProgressIndicator(),
                        )
                      : Row(children: [
                          Expanded(
                            child: Container(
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
                          ),
                          SizedBox(width: 20.w),
                          Container(
                              margin: const EdgeInsets.symmetric(vertical: 10),
                              height: 40,
                              child: MaterialButton(
                                padding: const EdgeInsets.symmetric(horizontal: 80),
                                textColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                color: AppColor.primaryColor2,
                                onPressed: () {
                                  controller.addOrEdit(goForStudent);
                                },
                                child: Obx(() {
                                  return Text(
                                    controller.btnText.value,
                                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                                  );
                                }),
                              ))
                        ]);
                }),
                const SizedBox(height: 20),
                Obx(() {
                  if (controller.parents.isEmpty) {
                    if (controller.statusRequest == StatusRequest.loading) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }
                    return const Text("لا توجد بيانات لأولياء الأمور.");
                  } else {
                    return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                            headingRowColor: WidgetStateProperty.resolveWith(
                              (states) => AppColor.primaryColor.withOpacity(0.4),
                            ),
                            border: TableBorder.all(
                              color: Colors.grey,
                              width: 1.5, // ضبط عرض الحدود
                            ),
                            columns: [
                              const DataColumn(
                                label: Text(
                                  'رقم',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataColumn(
                                label: SizedBox(
                                  width: 200, // عرض الحقل
                                  child: TextField(
                                    controller: searchParentController,
                                    decoration: const InputDecoration(
                                      hintText: 'ابحث باسم ولي الأمر .....',
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                    onChanged: (value) {
                                      controller.filterParents(value); // تنفيذ البحث عند تغيير النص
                                    },
                                  ),
                                ),
                              ),
                              const DataColumn(
                                label: Text(
                                  'عنوان العمل',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const DataColumn(
                                label: Text(
                                  'عنوان السكن',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const DataColumn(
                                label: Text(
                                  'رقم الهاتف',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const DataColumn(
                                label: Text(
                                  'رقم الهاتف الثاني',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const DataColumn(
                                label: Text(
                                  'تعديل',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const DataColumn(
                                label: Text(
                                  'حذف',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                            rows: List<DataRow>.generate(controller.filteredParents.length, (index) {
                              final parent = controller.filteredParents[index];
                              return DataRow(
                                cells: [
                                  DataCell(
                                    Text(
                                      (index + 1).toString(),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      parent.parentName,
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      parent.addressWork,
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      parent.addressHome,
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      parent.tel,
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      parent.tel2 ?? "لا يوجد رقم آخر",
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                  DataCell(
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.green),
                                      onPressed: () {
                                        controller.scrollToTop();
                                        controller.editDataParent(parent);
                                      },
                                    ),
                                  ),
                                  DataCell(
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () {
                                        controller.deleteParent(parent.parentId);
                                      },
                                    ),
                                  ),
                                ],
                              );
                            })));
                  }
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
