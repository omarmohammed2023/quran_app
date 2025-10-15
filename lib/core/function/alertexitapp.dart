import 'dart:io';
import 'package:flutter/material.dart';

import 'package:flutter_animate/flutter_animate.dart'; // إضافة حزمة الأنيميشن
import '../../core/constant/color.dart';

Future<bool> alertExitApp(BuildContext context) async {
  bool exitApp = false; // متغير لتحديد ما إذا كان المستخدم يريد الخروج أم لا

  await showDialog(
    context: context,
    barrierDismissible: false, // منع إغلاق التنبيه بالنقر خارج الصندوق
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent, // خلفية شفافة للصندوق
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.grey.shade100],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: 5,
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // العنوان مع الأيقونة
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.warning_rounded,
                  color: AppColor.primaryColor,
                  size: 40,
                ),
                SizedBox(width: 10),
                Text(
                  "تنبيه",
                  style: TextStyle(
                    color: AppColor.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
              ],
            )
                .animate() // بدء الأنيميشن
                .fadeIn(duration: 500.ms) // ظهور تدريجي
                .slideY(begin: -0.5, end: 0), // انزلاق من الأعلى

            const SizedBox(height: 20),

            // نص التنبيه
            Text(
              "هل تريد الخروج من التطبيق؟",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade800,
              ),
              textAlign: TextAlign.center,
            )
                .animate() // بدء الأنيميشن
                .fadeIn(delay: 300.ms, duration: 500.ms) // ظهور تدريجي مع تأخير
            , // اهتزاز بسيط

            const SizedBox(height: 30),

            // أزرار التأكيد والإلغاء
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // زر التأكيد
                ElevatedButton.icon(
                  onPressed: () {
                    exitApp = true; // المستخدم يريد الخروج
                    Navigator.of(context).pop(); // إغلاق التنبيه
                  },
                  icon: const Icon(Icons.check_circle, size: 20),
                  label: const Text(
                    "تأكيد",
                    style: TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                )
                    .animate() // بدء الأنيميشن
                    .fadeIn(
                        delay: 600.ms, duration: 500.ms) // ظهور تدريجي مع تأخير
                    .scale(), // تكبير الزر

                // زر الإلغاء
                ElevatedButton.icon(
                  onPressed: () {
                    exitApp = false; // المستخدم لا يريد الخروج
                    Navigator.of(context).pop(); // إغلاق التنبيه
                  },
                  icon: const Icon(Icons.cancel, size: 20),
                  label: const Text(
                    "إلغاء",
                    style: TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade400,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                )
                    .animate() // بدء الأنيميشن
                    .fadeIn(
                        delay: 900.ms, duration: 500.ms) // ظهور تدريجي مع تأخير
                    .scale(), // تكبير الزر
              ],
            ),
          ],
        ),
      ),
    ),
  );

  if (exitApp) {
    exit(0); // إغلاق التطبيق إذا اختار المستخدم التأكيد
  }

  return exitApp;
}
