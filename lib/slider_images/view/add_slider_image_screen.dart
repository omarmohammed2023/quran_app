import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import '../../core/constant/color.dart';
import '../controller/slider_image_controller.dart';

class AddSliderImageScreen extends StatefulWidget {
  const AddSliderImageScreen({super.key});

  @override
  _AddSliderImageScreenState createState() => _AddSliderImageScreenState();
}

class _AddSliderImageScreenState extends State<AddSliderImageScreen> {
  final SliderController _controller = Get.find();
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  File? _selectedImage;

  // ✅ دالة لضغط الصورة
  Future<File> compressImage(File imageFile) async {
    Uint8List imageBytes = await imageFile.readAsBytes();
    final img.Image? image = img.decodeImage(imageBytes);

    if (image == null) {
      throw Exception("تعذر قراءة الصورة. تحقق من صحة الملف.");
    }

    int quality = 80;
    Uint8List compressedBytes =
        Uint8List.fromList(img.encodeJpg(image, quality: quality));

    File compressedFile = File(imageFile.path);
    await compressedFile.writeAsBytes(compressedBytes);

    // إذا بقيت كبيرة، جرب تقليل الجودة أكثر
    if (compressedFile.lengthSync() > 3 * 1024 * 1024) {
      quality = 70;
      compressedBytes =
          Uint8List.fromList(img.encodeJpg(image, quality: quality));
      await compressedFile.writeAsBytes(compressedBytes);
    }

    return compressedFile;
  }

  // ✅ اختيار وضغط الصورة
  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      File originalFile = File(pickedFile.path);

      try {
        File compressed = await compressImage(originalFile);

        if (compressed.lengthSync() > 3 * 1024 * 1024) {
          // تجاوز الحجم المسموح
          Get.snackbar(
            "خطأ",
            "حجم الصورة بعد الضغط ما زال أكبر من 3 ميجا. اختر صورة أصغر.",
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return;
        }

        setState(() {
          _selectedImage = compressed;
        });
      } catch (e) {
        Get.snackbar(
          "خطأ",
          "حدث خطأ أثناء ضغط الصورة: ${e.toString()}",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة صورة جديدة'),
        backgroundColor: AppColor.primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: _selectedImage == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate, size: 50),
                            Text('اضغط لاختيار صورة'),
                          ],
                        )
                      : Image.file(_selectedImage!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'عنوان الصورة (اختياري)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'وصف الصورة (اختياري)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              Obx(() => _controller.isUploading.value
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _selectedImage == null
                          ? null
                          : () {
                              if (_formKey.currentState!.validate()) {
                                _controller.addSliderImage(
                                  _selectedImage!,
                                  title: _titleController.text,
                                  description: _descriptionController.text,
                                );
                              }
                            },
                      child: const Text('حفظ الصورة'),
                    )),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
