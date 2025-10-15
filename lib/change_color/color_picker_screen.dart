import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:get/get.dart';
import 'change_con.dart';

class ColorPickerScreen extends StatelessWidget {
  final ColorController colorController = Get.find<ColorController>();

  ColorPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تغيير الألوان'),
        backgroundColor: colorController.primaryColor.value,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildColorPicker(
              title: "اللون الأساسي",
              currentColor: colorController.primaryColor.value,
              onColorChanged: (color) {
                colorController.updatePrimaryColor(color);
              },
            ),
            const SizedBox(height: 20),
            _buildColorPicker(
              title: "اللون الثانوي",
              currentColor: colorController.secondaryColor.value,
              onColorChanged: (color) {
                colorController.updateSecondaryColor(color);
              },
            ),
            const SizedBox(height: 20),
            _buildColorPicker(
              title: "لون الخلفية",
              currentColor: colorController.backgroundColor.value,
              onColorChanged: (color) {
                colorController.updateBackgroundColor(color);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorPicker({
    required String title,
    required Color currentColor,
    required ValueChanged<Color> onColorChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () {
            Get.dialog(
              AlertDialog(
                title: Text("اختر $title"),
                content: SingleChildScrollView(
                  child: BlockPicker(
                    pickerColor: currentColor,
                    onColorChanged: onColorChanged,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text("إغلاق"),
                  ),
                ],
              ),
            );
          },
          child: Container(
            height: 50,
            width: double.infinity,
            decoration: BoxDecoration(
              color: currentColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }
}
