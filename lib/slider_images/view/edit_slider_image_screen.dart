import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import '../../core/constant/color.dart';
import '../../linkapi.dart';
import '../controller/slider_image_controller.dart';
import '../data/model/slider_image.dart';

class EditSliderImageScreen extends StatefulWidget {
  final SliderImageModel image;

  const EditSliderImageScreen({super.key, required this.image});

  @override
  _EditSliderImageScreenState createState() => _EditSliderImageScreenState();
}

class _EditSliderImageScreenState extends State<EditSliderImageScreen> {
  final SliderController _controller = Get.find();
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _orderController;

  File? _newImage;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.image.title);
    _descriptionController =
        TextEditingController(text: widget.image.description);
    _orderController =
        TextEditingController(text: widget.image.displayOrder.toString());
  }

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

    // ضغط إضافي إذا لزم
    if (compressedFile.lengthSync() > 3 * 1024 * 1024) {
      quality = 70;
      compressedBytes =
          Uint8List.fromList(img.encodeJpg(image, quality: quality));
      await compressedFile.writeAsBytes(compressedBytes);
    }

    return compressedFile;
  }

  // ✅ اختيار الصورة مع الضغط والتحقق من الحجم
  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      File originalFile = File(pickedFile.path);

      try {
        File compressed = await compressImage(originalFile);

        if (compressed.lengthSync() > 3 * 1024 * 1024) {
          Get.snackbar(
            "خطأ",
            "حجم الصورة بعد الضغط ما زال أكبر من 3 ميجا. الرجاء اختيار صورة أصغر.",
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return;
        }

        setState(() {
          _newImage = compressed;
        });
      } catch (e) {
        Get.snackbar(
          "خطأ",
          "فشل ضغط الصورة: ${e.toString()}",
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
          backgroundColor: AppColor.primaryColor,
          title: const Text('تعديل الصورة')),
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
                  child: _newImage != null
                      ? Image.file(_newImage!, fit: BoxFit.cover)
                      : Image.network(
                          "${AppLink.apiImage}/${widget.image.imageUrl}",
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.error),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'عنوان الصورة',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'وصف الصورة',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _orderController,
                decoration: const InputDecoration(
                  labelText: 'ترتيب العرض',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يجب إدخال ترتيب العرض';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Obx(() => _controller.isLoading.value
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          _controller.updateSliderImage(
                            id: widget.image.id,
                            newImage: _newImage,
                            title: _titleController.text,
                            description: _descriptionController.text,
                            displayOrder: int.tryParse(_orderController.text),
                            currentImageName: widget.image.imageUrl,
                          );
                        }
                      },
                      child: const Text('حفظ التعديلات'),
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
    _orderController.dispose();
    super.dispose();
  }
}
