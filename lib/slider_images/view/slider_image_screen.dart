import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';

import '../../linkapi.dart';
import '../controller/slider_image_controller.dart';
import '../data/model/slider_image.dart';
import 'add_slider_image_screen.dart';
import 'edit_slider_image_screen.dart';

class SliderManagementScreen extends StatefulWidget {
  const SliderManagementScreen({super.key});
  @override
  State<SliderManagementScreen> createState() => _SliderManagementScreenState();
}

class _SliderManagementScreenState extends State<SliderManagementScreen> {
  final SliderController _controller = Get.put(SliderController());
  @override
  void initState() {
    super.initState();

    // ✅ تأجيل التنفيذ لما بعد أول build
    Future.microtask(() {
      _controller.fetchSliderImages();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        title: const Text('إدارة صور السلايدر'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Get.to(() => AddSliderImageScreen()),
          ),
        ],
      ),
      body: Obx(() {
        if (_controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_controller.sliderImages.isEmpty) {
          return const Center(child: Text('لا توجد صور متاحة'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8.0),
          itemCount: _controller.sliderImages.length,
          itemBuilder: (context, index) {
            final image = _controller.sliderImages[index];
            return Card(
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              elevation: 4,
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.network(
                    "${AppLink.apiImage}/${image.imageUrl}",
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return SizedBox(
                        height: 180,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) => const SizedBox(
                      height: 180,
                      child: Icon(Icons.broken_image_outlined,
                          size: 50, color: Colors.grey),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(image.title ?? 'بدون عنوان',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('الترتيب: ${image.displayOrder}',
                                  style: TextStyle(color: Colors.grey[700])),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => Get.to(
                                  () => EditSliderImageScreen(image: image)),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () => _confirmDelete(image),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }

  void _confirmDelete(SliderImageModel image) {
    Get.dialog(
      AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذه الصورة؟'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              _controller.deleteSliderImage(image.id, image.imageUrl);
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
