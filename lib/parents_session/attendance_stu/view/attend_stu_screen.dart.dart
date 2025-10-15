import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/service/services.dart';
import '../../../linkapi.dart';
import 'package:intl/intl.dart';

class ParentHomeScreen extends StatelessWidget {
  final MyServices myServices = Get.find<MyServices>();

  ParentHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    String parentName =
        myServices.sharedPreferences.getString('parentName') ?? 'غير معروف';
    String studentsJson =
        myServices.sharedPreferences.getString('students') ?? "[]";

    List<dynamic> students = jsonDecode(studentsJson);

    return Scaffold(
      appBar: AppBar(
        title: Text('مرحبًا، $parentName'),
        centerTitle: true,
        backgroundColor: AppColor.primaryColor,
      ),
      body: students.isNotEmpty
          ? ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: students.length,
              itemBuilder: (context, index) {
                var student = students[index];
                return GestureDetector(
                  onTap: () {
                    Get.to(() => StudentDetailScreen(student: student));
                  },
                  child: Card(
                    elevation: 5,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(15),
                      leading: CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white,
                        backgroundImage:
                            student['student_image'].toString().isNotEmpty
                                ? CachedNetworkImageProvider(
                                    "${AppLink.apiImageRoute}${myServices.sharedPreferences.getString("schoolName")}/${student['student_image']}",
                                  )
                                : const AssetImage("assets/images/logo.png")
                                    as ImageProvider,
                      ),
                      title: Text(
                        student['student_name'] ?? 'اسم الطالب غير معروف',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              "الحلقة: ${student['session_name'] ?? 'غير محددة'}"),
                          Text(
                              "المعلم: ${student['teacher_name'] ?? 'غير محدد'}"),
                          Text(
                              "العمر: ${calculateAge(student['Date_Of_Birth'])} سنة"),
                        ],
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                );
              },
            )
          : const Center(
              child: Text(
                'لا توجد بيانات طلاب مرتبطة.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ),
    );
  }

  String calculateAge(String birthDateString) {
    try {
      DateTime birthDate = DateFormat("yyyy-MM-dd").parse(birthDateString);
      DateTime currentDate = DateTime.now();
      int age = currentDate.year - birthDate.year;
      if (currentDate.month < birthDate.month ||
          (currentDate.month == birthDate.month &&
              currentDate.day < birthDate.day)) {
        age--;
      }
      return age.toString();
    } catch (e) {
      return 'غير متوفر';
    }
  }
}

class StudentDetailScreen extends StatelessWidget {
  final Map<String, dynamic> student;

  const StudentDetailScreen({super.key, required this.student});

  String calculateAge(String birthDateString) {
    try {
      DateTime birthDate = DateFormat("yyyy-MM-dd").parse(birthDateString);
      DateTime currentDate = DateTime.now();
      int years = currentDate.year - birthDate.year;
      int months = currentDate.month - birthDate.month;

      if (currentDate.day < birthDate.day) {
        months -= 1;
      }

      if (months < 0) {
        years -= 1;
        months += 12;
      }

      return "$years سنة و $months شهر";
    } catch (e) {
      return 'غير متوفر';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(student['student_name'] ?? 'تفاصيل الطالب'),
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
                backgroundImage: student['student_image'].toString().isNotEmpty
                    ? CachedNetworkImageProvider(
                        "${AppLink.apiImageRoute}${Get.find<MyServices>().sharedPreferences.getString("schoolName")}/${student['student_image']}",
                      )
                    : const AssetImage("assets/images/logo.png")
                        as ImageProvider,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.person, color: AppColor.primaryColor),
                    title: Text("الاسم"),
                    subtitle: Text(student['student_name'] ?? 'غير معروف'),
                  ),
                  Divider(),
                  ListTile(
                    leading: Icon(Icons.calendar_today,
                        color: AppColor.primaryColor),
                    title: Text("العمر"),
                    subtitle: Text(calculateAge(student['Date_Of_Birth'])),
                  ),
                  Divider(),
                  ListTile(
                    leading:
                        Icon(Icons.date_range, color: AppColor.primaryColor),
                    title: Text("تاريخ الميلاد"),
                    subtitle: Text(student['Date_Of_Birth'] ?? 'غير محدد'),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // معلومات الحلقة
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.group, color: AppColor.primaryColor),
                    title: const Text("الحلقة"),
                    subtitle: Text(student['session_name'] ?? 'غير محددة'),
                  ),
                  const Divider(),
                  ListTile(
                    leading:
                        Icon(Icons.person_pin, color: AppColor.primaryColor),
                    title: Text("المعلم"),
                    subtitle: Text(student['teacher_name'] ?? 'غير محدد'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: Icon(Icons.phone, color: AppColor.primaryColor),
                    title: const Text(" رقم المعلم"),
                    subtitle: Row(
                      children: [
                        Text(student['tel'] ?? 'غير محدد'),
                        const SizedBox(width: 10),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.call, color: Colors.green),
                          onPressed: () {
                            String phone = student['tel'];
                            launchUrl(Uri.parse('tel:$phone'));
                          },
                        ),
                        IconButton(
                          icon: const Icon(FontAwesomeIcons.whatsapp,
                              color: Colors.green),
                          onPressed: () {
                            String phone = student['tel'];
                            launchUrl(Uri.parse('https://wa.me/$phone'));
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.sms, color: Colors.blue),
                          onPressed: () {
                            String phone = student['tel'];
                            launchUrl(Uri.parse(
                                'sms:$phone?body=الاستاذ:${student['teacher_name']}'));
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // تفاصيل إضافية
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.vpn_key, color: AppColor.primaryColor),
                    title: const Text("الرقم التعريفي"),
                    subtitle: Text(student['student_id'].toString()),
                  ),
                  const Divider(),
                  ListTile(
                    leading:
                        Icon(Icons.access_time, color: AppColor.primaryColor),
                    title: const Text("تاريخ الإضافة"),
                    subtitle: Text(student['date_added'] ?? 'غير متوفر'),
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

String calculateAge(String birthDateString) {
  try {
    DateTime birthDate = DateFormat("yyyy-MM-dd").parse(birthDateString);
    DateTime currentDate = DateTime.now();

    int years = currentDate.year - birthDate.year;
    int months = currentDate.month - birthDate.month;

    if (currentDate.day < birthDate.day) {
      months -= 1;
    }

    if (months < 0) {
      years -= 1;
      months += 12;
    }

    return "$years سنة و $months شهر";
  } catch (e) {
    return 'غير متوفر';
  }
}
