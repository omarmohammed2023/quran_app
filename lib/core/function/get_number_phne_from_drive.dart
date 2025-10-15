import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:get/get.dart';

Future<String?> getNumberPhone(BuildContext context) async {
  try {
    bool permissionGranted = await FlutterContacts.requestPermission();
    if (!permissionGranted) {
      Get.snackbar('تنبيه', 'يرجى السماح بالوصول إلى جهات الاتصال');
      return null;
    }

    Contact? contact = await FlutterContacts.openExternalPick();
    if (contact == null || contact.phones.isEmpty) {
      Get.snackbar('تنبيه', 'لا توجد أرقام هواتف لهذا الاتصال');
      return null;
    }

    if (contact.phones.length > 1) {
      String? selectedNumber = await showDialog<String>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('اختر رقم الهاتف'),
            content: SingleChildScrollView(
              child: Column(
                children: contact.phones.map((phone) {
                  return ListTile(
                    title: Text(phone.number),
                    onTap: () {
                      Navigator.pop(context, phone.number);
                    },
                  );
                }).toList(),
              ),
            ),
          );
        },
      );

      if (selectedNumber != null) {
        return cleanPhoneNumber(selectedNumber);
      }
    } else {
      return cleanPhoneNumber(contact.phones.first.number);
    }
  } catch (e) {
    print('حدث خطأ غير متوقع: $e');
    Get.snackbar('خطأ', 'حدث خطأ غير متوقع: $e');
  }
  return null;
}

String? cleanPhoneNumber(String? phoneNumber) {
  if (phoneNumber == null) return null;

  String cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
  return cleanedNumber;
}
