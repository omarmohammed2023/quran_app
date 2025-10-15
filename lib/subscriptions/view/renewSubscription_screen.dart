import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constant/color.dart';
import '../../techer/view/widget/custom_dropdown.dart';
import '../controller/sub_controller.dart';

class RenewSubscriptionScreen extends StatefulWidget {
  const RenewSubscriptionScreen({super.key});

  @override
  _RenewSubscriptionScreenState createState() =>
      _RenewSubscriptionScreenState();
}

class _RenewSubscriptionScreenState extends State<RenewSubscriptionScreen> {
  final TextEditingController _amountController = TextEditingController();

  static const String bankName = "الكريمي";
  static const String accountNumber = "3000327149";
  static const String accountHolder = "عمر محمد حمود";

  String _formatAmount(String input) {
    if (input.isEmpty) return "";

    String cleanedText = input.replaceAll(",", "");
    int? number = int.tryParse(cleanedText);
    if (number == null) return "";

    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  void _copyAccountNumber() {
    Clipboard.setData(const ClipboardData(text: accountNumber));
    Get.snackbar("تم النسخ", "تم نسخ رقم الحساب إلى الحافظة",
        snackPosition: SnackPosition.BOTTOM);
  }

  void _submitRequest() {
    if (subscriptionController.selectSchool.isEmpty) {
      Get.snackbar("خطأ", "يرجى اختيار المدرسة");
      return;
    }

    if (_amountController.text.isEmpty) {
      Get.snackbar("خطأ", "يرجى إدخال مبلغ الدفع");
      return;
    }

    Get.snackbar(
        "تم الإرسال", "تم إرسال طلب تجديد الاشتراك بنجاح، سيتم مراجعته قريبًا.",
        snackPosition: SnackPosition.BOTTOM);
  }

  Future<void> _sendViaWhatsApp() async {
    const phoneNumber = "+967775894594";
    final message = "مرحبًا، هذه تفاصيل الدفع لتجديد الاشتراك:\n"
        "المدرسة: ${subscriptionController.selectSchool.value}\n"
        "المبلغ: ${_amountController.text} ريال\n"
        "البنك: $bankName\n"
        "رقم الحساب: $accountNumber\n"
        "اسم صاحب الحساب: $accountHolder";

    final url =
        "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}";

    await launch(url);
  }

  final SubscriptionController subscriptionController =
      Get.put(SubscriptionController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          backgroundColor: AppColor.primaryColor,
          title: const Text("تجديد الاشتراك")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // اختيار المدرسة
              Obx(() {
                return CustomDropdown(
                  label: "اسم المدارس",
                  selectedItem:
                      subscriptionController.selectSchool.value.isEmpty
                          ? null
                          : subscriptionController.selectSchool.value,
                  items: subscriptionController.schools.map((stu) {
                    return DropdownMenuItem<String>(
                      value: stu.id,
                      child: Text(stu.name),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    subscriptionController.selectSchool.value = newValue!;
                  },
                );
              }),
              const SizedBox(height: 20),

              // إدخال مبلغ الدفع
              TextField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelStyle: TextStyle(
                      color: AppColor.primaryColor,
                      fontWeight: FontWeight.bold),
                  border: OutlineInputBorder(),
                  labelText: "مبلغ الدفع",
                  prefixText: "ريال ",
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  String formattedAmount = _formatAmount(value);
                  _amountController.value = TextEditingValue(
                    text: formattedAmount,
                    selection:
                        TextSelection.collapsed(offset: formattedAmount.length),
                  );
                },
              ),
              const SizedBox(height: 20),

              // عرض بيانات البنك الثابتة مع زر نسخ رقم الحساب
              Card(
                color: Colors.grey[200],
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("💳 **تفاصيل الحساب المصرفي**",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      const Text("🏦 البنك: $bankName",
                          style: TextStyle(fontSize: 16)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("🔢 رقم الحساب: $accountNumber",
                              style: TextStyle(fontSize: 16)),
                          IconButton(
                            icon: const Icon(Icons.copy, color: Colors.blue),
                            onPressed: _copyAccountNumber,
                          ),
                        ],
                      ),
                      const Text("👤 صاحب الحساب: $accountHolder",
                          style: TextStyle(fontSize: 16)),
                      const Text("يرجى اسناد صورة السند عند طلب التجديد ",
                          style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // زر إرسال الطلب

              const SizedBox(height: 10),

              // زر إرسال عبر الواتساب
              ElevatedButton(
                onPressed: _sendViaWhatsApp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryColor,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text(
                  "إرسال التفاصيل عبر الواتساب",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
