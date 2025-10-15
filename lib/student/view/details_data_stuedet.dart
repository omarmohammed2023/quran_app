import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/function/get_age.dart';
import 'package:system_quran/student/controller/student_controller.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constant/color.dart';
import '../../core/service/services.dart';
import '../../linkapi.dart';
import '../data/model/type_relation_model.dart';

class StudentDetailDataScreen extends StatelessWidget {
  // ignore: prefer_typing_uninitialized_variables
  final student;

  const StudentDetailDataScreen({super.key, required this.student});

  void _launchCaller(String phoneNumber) async {
    final Uri url = Uri(scheme: 'tel', path: phoneNumber);

    await launchUrl(url);
  }

  void _launchSMS(String phoneNumber) async {
    final Uri url = Uri(scheme: 'sms', path: phoneNumber);

    await launchUrl(url);
  }

  void _launchWhatsApp(String phoneNumber) async {
    final Uri url = Uri.parse("https://wa.me/$phoneNumber");

    await launchUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("بيانات الطالب: ${student.studentName}"),
        backgroundColor: AppColor.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // صورة الطالب
            Center(
              child: CircleAvatar(
                radius: 70,
                backgroundImage: student.studentImage != null &&
                        student.studentImage.isNotEmpty
                    ? CachedNetworkImageProvider(
                        "${AppLink.apiImageRoute}${Get.find<MyServices>().sharedPreferences.getString("schoolName")}/${student.studentImage}")
                    : const AssetImage("assets/images/logo.png")
                        as ImageProvider,
              ),
            ),
            const SizedBox(height: 20),

            // بطاقة بيانات الطالب
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person, color: Colors.blueAccent),
                    title: const Text("اسم الطالب"),
                    subtitle: Text(student.studentName ?? 'غير معروف'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.calendar_today,
                        color: Colors.blueAccent),
                    title: const Text("العمر"),
                    subtitle: Text(getAge(student.dateOfBirth)),
                  ),
                  const Divider(),
                  ListTile(
                    leading:
                        const Icon(Icons.date_range, color: Colors.blueAccent),
                    title: const Text("تاريخ الميلاد"),
                    subtitle: Text(student.dateOfBirth ?? 'غير متوفر'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.school, color: Colors.blueAccent),
                    title: const Text("الحلقة"),
                    subtitle: Text(student.sessionName ?? 'غير محددة'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.home, color: Colors.blueAccent),
                    title: const Text("المدرسة"),
                    subtitle: Text(student.schoolName ?? 'غير متوفرة'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.check_circle,
                        color: Colors.blueAccent),
                    title: const Text("الحالة"),
                    subtitle:
                        Text(student.isActive == true ? 'نشط' : 'غير نشط'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // بطاقة بيانات ولي الأمر مع الأيقونات
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person, color: Colors.green),
                    title: const Text("اسم ولي الأمر"),
                    subtitle: Text(student.parentName ?? 'غير معروف'),
                  ),
                  const Divider(),
                  ListTile(
                      leading: const Icon(Icons.family_restroom,
                          color: Colors.green),
                      title: const Text("صلة القرابة"),
                      subtitle: Text(
                        StudentController()
                            .relationType
                            .firstWhere(
                              (type) =>
                                  type.id == student.typeOfRelation.toString(),
                              orElse: () =>
                                  RelationTypeModel(id: "id", name: "status"),
                            )
                            .name,
                      )),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.phone, color: Colors.green),
                    title: const Text("رقم الهاتف"),
                    subtitle: Row(
                      children: [
                        Text(student.tel ?? 'غير متوفر'),
                        const Spacer(),
                        if (student.tel != null)
                          IconButton(
                            icon: const Icon(Icons.call, color: Colors.blue),
                            onPressed: () => _launchCaller(student.tel),
                          ),
                        if (student.tel != null)
                          IconButton(
                            icon: const Icon(Icons.sms, color: Colors.orange),
                            onPressed: () => _launchSMS(student.tel),
                          ),
                        if (student.tel != null)
                          IconButton(
                            icon: const Icon(FontAwesomeIcons.whatsapp,
                                color: Colors.green),
                            onPressed: () => _launchWhatsApp(student.tel),
                          ),
                      ],
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading:
                        const Icon(Icons.phone_android, color: Colors.green),
                    title: const Text("رقم الهاتف 2"),
                    subtitle: Row(
                      children: [
                        Text(student.tel2 ?? 'غير متوفر'),
                        const Spacer(),
                        if (student.tel2 != null && student.tel2.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.call, color: Colors.blue),
                            onPressed: () => _launchCaller(student.tel2),
                          ),
                        if (student.tel2 != null && student.tel2.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.sms, color: Colors.orange),
                            onPressed: () => _launchSMS(student.tel2),
                          ),
                        if (student.tel2 != null && student.tel2.isNotEmpty)
                          IconButton(
                            icon: const Icon(FontAwesomeIcons.whatsapp,
                                color: Colors.green),
                            onPressed: () => _launchWhatsApp(student.tel2),
                          ),
                      ],
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.work, color: Colors.green),
                    title: const Text("عنوان العمل"),
                    subtitle: Text(student.addressWork ?? 'غير متوفر'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.home, color: Colors.green),
                    title: const Text("عنوان السكن"),
                    subtitle: Text(student.addressHome ?? 'غير متوفر'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // بطاقة تفاصيل إضافية
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.vpn_key, color: Colors.purple),
                    title: const Text("الرقم التعريفي"),
                    subtitle: Text(student.studentId ?? 'غير متوفر'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.date_range, color: Colors.purple),
                    title: const Text("تاريخ الإضافة"),
                    subtitle: Text(student.dateAdded ?? 'غير متوفر'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
