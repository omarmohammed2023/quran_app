import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constant/color.dart'; // تأكد من استيراد AppColor

class CustomDropdown extends StatelessWidget {
  final String label;
  final String? selectedItem;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;

  const CustomDropdown({
    super.key,
    required this.label,
    required this.selectedItem,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      child: DropdownButtonFormField<String>(
        isExpanded: true,

        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: -20.h),
          labelText: label,
          labelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: "Schyler",
            color: AppColor.primaryColor,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: AppColor.grey, width: 1),
          ),
        ),

        // dropdownColor: const Color.fromARGB(255, 82, 80, 78).withOpacity(0.4),
        value: selectedItem,
        items: items,
        onChanged: onChanged,
        validator: (value) => value == null ? 'يرجى اختيار $label' : null,
      ),
    );
  }
}
