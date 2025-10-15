import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:system_quran/session/data/model/type_cat_student.dart';
import 'package:system_quran/techer/view/widget/custom_dropdown.dart';
import '../../core/class/crud.dart';
import '../../core/class/statusrequest.dart';
import '../../core/constant/color.dart';
import '../../techer/view/widget/customtextformAuth.dart';
import '../controller/session_controller.dart';
import '../data/model/session_time.dart';
import '../data/model/type_session.dart';
import '../data/session_data.dart';

class SessionScreen extends StatelessWidget {
  SessionScreen({super.key});
  final SessionController controller =
      Get.put(SessionController(SessionData(Crud())));
  final GlobalKey _formKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الحلقات'),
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
                key: _formKey,
                children: [
                  const Text(
                    'نموذج أضافة حلقة جديدة',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  CustomTextFormAuth(
                    hintText: "اسم الحلقة",
                    labelText: "اسم الحلقة",
                    icondata: Icons.event,
                    myController: controller.sessionNameController,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return 'يرجى إدخال اسم الحلقة';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                      onTap: () => controller.selectDate(
                          context, controller.sessionDataCreateController),
                      child: AbsorbPointer(
                        child: CustomTextFormAuth(
                          hintText: "تاريخ الإضافة",
                          labelText: "تاريخ الإضافة",
                          icondata: Icons.calendar_today,
                          myController: controller.sessionDataCreateController,
                          valid: (value) {
                            if (value!.isEmpty) {
                              return 'يرجى إدخال تاريخ الإضافة';
                            }
                            return null;
                          },
                        ),
                      )),
                  const SizedBox(height: 10),
                  CustomTextFormAuth(
                    hintText: "موقع الحلقة",
                    labelText: "موقع الحلقة",
                    icondata: Icons.location_on,
                    myController: controller.sessionLocationController,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return 'يرجى إدخال موقع الحلقة';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  GetBuilder<SessionController>(builder: (controller) {
                    return CustomDropdown(
                        label: "فترة الحلقة",
                        selectedItem:
                            controller.selectedSessionTime.value.isEmpty
                                ? null
                                : controller.selectedSessionTime.value,
                        items: controller.sessionTime
                            .map((type) => DropdownMenuItem<String>(
                                  value: type.id,
                                  child: Text(type.name),
                                ))
                            .toList(),
                        onChanged: (newValue) {
                          controller.selectedSessionTime.value = newValue!;
                        });
                  }),
                  const SizedBox(height: 10),
                  GetBuilder<SessionController>(builder: (controller) {
                    return CustomDropdown(
                        label: "نوع الحلقة",
                        selectedItem:
                            controller.selectedTypeSession.value.isEmpty
                                ? null
                                : controller.selectedTypeSession.value,
                        items: controller.typeSession
                            .map((type) => DropdownMenuItem<String>(
                                  value: type.id,
                                  child: Text(type.name),
                                ))
                            .toList(),
                        onChanged: (newValue) {
                          controller.selectedTypeSession.value = newValue!;
                        });
                  }),
                  const SizedBox(height: 10),
                  GetBuilder<SessionController>(builder: (controller) {
                    return CustomDropdown(
                        label: "نوع فئة طلاب الحلقة",
                        selectedItem:
                            controller.selectedTypeCatStudent.value.isEmpty
                                ? null
                                : controller.selectedTypeCatStudent.value,
                        items: controller.typeCatStudent
                            .map((type) => DropdownMenuItem<String>(
                                  value: type.id,
                                  child: Text(type.name),
                                ))
                            .toList(),
                        onChanged: (newValue) {
                          controller.selectedTypeCatStudent.value = newValue!;
                        });
                  }),
                  const SizedBox(height: 10),
                  CustomTextFormAuth(
                    hintText: "ملاحظات",
                    labelText: "ملاحظات",
                    icondata: Icons.note,
                    myController: controller.sessionNoteController,
                    valid: (value) {
                      return null;
                    },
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
                          color: const Color.fromARGB(255, 53, 226, 30),
                          onPressed: () {
                            controller.clearControllers();
                          },
                          child: const Text(
                            "جديد",
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                      SizedBox(width: 20.w),
                      GetBuilder<SessionController>(
                        builder: (context) => controller.statusRequest ==
                                StatusRequest.loading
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
                                    controller.btnName.value,
                                    style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w900),
                                  ),
                                ),
                              ),
                      )
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'الحلقات الموجودة',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Obx(() {
                if (controller.sessions.isEmpty) {
                  return const Text("لا توجد حلقات.");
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
                        label: SizedBox(
                          width: 20,
                          child: Text(
                            'رقم',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text('اسم الحلقة',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor)),
                      ),
                      DataColumn(
                        label: Text('تاريخ الإضافة',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor)),
                      ),
                      DataColumn(
                        label: Text('موقع الحلقة',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor)),
                      ),
                      DataColumn(
                        label: Text('الفترة',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor)),
                      ),
                      DataColumn(
                        label: Text('فئة الطلاب',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor)),
                      ),
                      DataColumn(
                        label: Text('نوع الحلقة',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor)),
                      ),
                      DataColumn(
                        label: Text('تعديل',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor)),
                      ),
                      DataColumn(
                        label: Text('حذف',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor)),
                      ),
                    ],
                    rows: controller.sessions.asMap().entries.map((entry) {
                      int index = entry.key;
                      var session = entry.value;
                      var style = TextStyle(
                          color: AppColor.black, fontWeight: FontWeight.w500);

                      return DataRow(
                        color: WidgetStateProperty.resolveWith<Color?>(
                            (Set<WidgetState> states) {
                          if (index % 2 == 0) {
                            return AppColor.primaryColor.withOpacity(0.1);
                          }
                          return null;
                        }),
                        cells: [
                          DataCell(
                            Text((index + 1).toString(), style: style),
                          ),
                          DataCell(
                            Text(session.sessionName, style: style),
                          ),
                          DataCell(
                            Text(session.sessionDataCreate, style: style),
                          ),
                          DataCell(
                            Text(session.sessionLocation, style: style),
                          ),
                          DataCell(
                            Text(
                                controller.sessionTime
                                    .firstWhere(
                                      (test) =>
                                          test.id == session.sessionDataStudy,
                                      orElse: () =>
                                          SessionTimeModel(id: '', name: ''),
                                    )
                                    .name,
                                style: style),
                          ),
                          DataCell(
                            Text(
                                controller.typeCatStudent
                                    .firstWhere(
                                      (test) =>
                                          test.id == session.sessionTypeCat,
                                      orElse: () =>
                                          TypeCatStudentModel(id: '', name: ''),
                                    )
                                    .name,
                                style: style),
                          ),
                          DataCell(
                            Text(
                                controller.typeSession
                                    .firstWhere(
                                      (test) => test.id == session.sessionType,
                                      orElse: () =>
                                          TypeSessionModel(id: '', name: ''),
                                    )
                                    .name,
                                style: style),
                          ),
                          DataCell(
                            IconButton(
                              icon: Icon(Icons.edit,
                                  color: AppColor.primaryColor2, size: 24),
                              onPressed: () {
                                controller.editDataSession(session);
                                WidgetsBinding.instance
                                    .addPostFrameCallback((_) {
                                  Scrollable.ensureVisible(
                                    _formKey.currentContext!,
                                    duration: Duration(milliseconds: 500),
                                    curve: Curves.easeInOut,
                                  );
                                });
                              },
                            ),
                          ),
                          DataCell(
                            IconButton(
                              icon: Icon(Icons.delete,
                                  color: Colors.red, size: 24),
                              onPressed: () {
                                controller.deleteSession(session.sessionId);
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
