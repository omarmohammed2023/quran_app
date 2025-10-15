import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constant/color.dart';
import '../core/constant/routes.dart';
import 'package:system_quran/change_color/change_con.dart';

class ColorPickerScreen extends StatelessWidget {
  final ColorController colorController = Get.find();

  final List<Color> colorOptions = [
    Colors.orange,
    Colors.blueAccent,
    Colors.green,
    Colors.purple,
    Colors.redAccent,
    Colors.teal,
    Colors.indigo,
    Colors.amber,
    Colors.deepOrange,
    Colors.lightBlue,
    Colors.lightGreen,
    Colors.deepPurple,
    Colors.pink,
    Colors.cyan,
    Colors.brown,
    Colors.lime,
  ];

  ColorPickerScreen({super.key}) {
    _loadSavedColor();
  }

  Future<void> _loadSavedColor() async {
    final prefs = await SharedPreferences.getInstance();
    final savedColorValue = prefs.getInt('primaryColor');
    if (savedColorValue != null) {
      colorController.updatePrimaryColor(Color(savedColorValue));
    }
  }

  Future<void> _saveColor(Color color) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('primaryColor', color.value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تخصيص الألوان'),
        centerTitle: true,
        backgroundColor: AppColor.primaryColor,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Obx(() => _buildColorSection(
                  title: "اختر اللون الرئيسي",
                  currentColor: colorController.primaryColor.value,
                  onColorSelected: (color) async {
                    colorController.updatePrimaryColor(color);
                    await _saveColor(color);
                  },
                  icon: Icons.palette,
                )),
            const SizedBox(height: 30),
            Obx(() => _buildPreviewBox()),
            const SizedBox(height: 30),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildColorSection({
    required String title,
    required Color currentColor,
    required Function(Color) onColorSelected,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: currentColor),
            const SizedBox(width: 8),
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 12),

        // 🟢 الشبكة الجديدة لاختيار الألوان الجاهزة
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: colorOptions.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemBuilder: (ctx, index) {
            final color = colorOptions[index];
            final isSelected = currentColor == color;
            return GestureDetector(
              onTap: () => onColorSelected(color),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(color: Colors.white, width: 3)
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white)
                    : null,
              ),
            );
          },
        ),

        const SizedBox(height: 20),

        // 🟣 زر اختيار لون مخصص
        Center(
          child: ElevatedButton.icon(
            onPressed: () =>
                _showCustomColorPicker(onColorSelected, currentColor),
            icon: const Icon(Icons.colorize),
            label: const Text("اختيار لون مخصص"),
            style: ElevatedButton.styleFrom(
              backgroundColor: currentColor,
              foregroundColor: _getContrastTextColor(currentColor),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),

        const SizedBox(height: 10),
      ],
    );
  }

  void _showCustomColorPicker(
      Function(Color) onColorSelected, Color currentColor) {
    Color tempColor = currentColor;

    Get.defaultDialog(
      title: "اختر اللون ودرجته",
      content: SingleChildScrollView(
        child: Column(
          children: [
            ColorPicker(
              pickerColor: currentColor,
              onColorChanged: (color) {
                tempColor = color;
              },
              colorPickerWidth: 300,
              pickerAreaHeightPercent: 0.8,
              enableAlpha: false, // لإخفاء التحكم بالشفافية
              displayThumbColor: true,
              showLabel: true,
              paletteType:
                  PaletteType.hsv, // يمكنك تغييره لـ rgb أو hsl أو others
              labelTypes: const [ColorLabelType.rgb, ColorLabelType.hsv],
            ),
          ],
        ),
      ),
      textConfirm: "تم",
      textCancel: "إلغاء",
      onConfirm: () {
        onColorSelected(tempColor);
        _saveColor(tempColor); // تحفظ اللون
        Get.back();
      },
      confirmTextColor: Colors.white,
      buttonColor: currentColor,
    );
  }

  Widget _buildPreviewBox() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorController.useGradient.value
            ? null
            : colorController.primaryColor.value,
        gradient: colorController.useGradient.value
            ? colorController.primaryGradient.value
            : null,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Text(
          "معاينة التصميم",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _getContrastTextColor(
              colorController.primaryColor.value,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[300],
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () {
            colorController.resetToDefault();
            Get.snackbar(
              'تمت الإعادة',
              'تمت استعادة الألوان الافتراضية',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
          },
          child: const Text("إعادة تعيين",
              style: TextStyle(fontSize: 16, color: Colors.black87)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColor.primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () {
            Get.offNamed(AppRoutes.home);
            Future.delayed(const Duration(milliseconds: 300), () {
              Get.snackbar(
                'تم الحفظ',
                'تم حفظ التغييرات بنجاح',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            });
          },
          child:
              const Text("اختيار جديد", style: TextStyle(color: Colors.white)),
        )
      ],
    );
  }

  Color _getContrastTextColor(Color backgroundColor) {
    return backgroundColor.computeLuminance() > 0.5
        ? Colors.black
        : Colors.white;
  }
}

extension ColorExtension on Color {
  Color withLightness(double lightness) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness(lightness.clamp(0.0, 1.0)).toColor();
  }
}
