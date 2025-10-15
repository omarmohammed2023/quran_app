import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/class/statusrequest.dart';

import '../../core/constant/color.dart';
import '../../techer/view/widget/custom_dropdown.dart';
import '../../techer/view/widget/customtextformAuth.dart';
import '../controller/sub_controller.dart';

class SubscriptionScreen extends StatelessWidget {
  final SubscriptionController subscriptionController =
      Get.put(SubscriptionController());

  SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الاشتراكات', style: TextStyle(color: AppColor.black)),
        centerTitle: true,
        backgroundColor: AppColor.primaryColor,
      ),
      body: Form(
        key: subscriptionController.formState,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(15.0),
          child: Column(
            children: [
              Text(
                'إدارة الاشتراكات',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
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
              GestureDetector(
                onTap: () {
                  subscriptionController.selectDate(
                      context, subscriptionController.startDateController);
                },
                child: AbsorbPointer(
                  child: CustomTextFormAuth(
                    hintText: "التاريخ من",
                    labelText: "التاريخ من",
                    icondata: Icons.calendar_today,
                    myController: subscriptionController.startDateController,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return 'الرجاء إدخال التاريخ';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              SizedBox(width: 10),
              GestureDetector(
                onTap: () {
                  subscriptionController.selectDate(
                      context, subscriptionController.endDateController);
                },
                child: AbsorbPointer(
                  child: CustomTextFormAuth(
                    hintText: "التاريخ إلى",
                    labelText: "التاريخ إلى",
                    icondata: Icons.calendar_today,
                    myController: subscriptionController.endDateController,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return 'الرجاء إدخال التاريخ';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              SizedBox(height: 10),
              GestureDetector(
                onTap: () {
                  subscriptionController.selectDate(
                      context, subscriptionController.paymentDateController);
                },
                child: AbsorbPointer(
                  child: CustomTextFormAuth(
                    hintText: "التاريخ الدفع",
                    labelText: "التاريخ الدفع",
                    icondata: Icons.payments_sharp,
                    myController: subscriptionController.paymentDateController,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return 'الرجاء إدخال التاريخ';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              CustomTextFormAuth(
                hintText: 'أدخل المبلغ',
                labelText: 'المبلغ',
                icondata: Icons.money,
                myController: subscriptionController.amountController,
                keyboardType: TextInputType.number,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'الرجاء إدخال المبلغ';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('حالة الدفع:', style: TextStyle(fontSize: 16)),
                  Obx(() {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Radio(
                          value: true,
                          groupValue: subscriptionController.isPaid.value,
                          onChanged: (value) {
                            subscriptionController.isPaid.value = true;
                          },
                        ),
                        const Text('مدفوع'),
                        Radio(
                          value: false,
                          groupValue: subscriptionController.isPaid.value,
                          onChanged: (value) {
                            subscriptionController.isPaid.value = false;
                          },
                        ),
                        const Text('غير مدفوع'),
                      ],
                    );
                  }),
                ],
              ),
              const SizedBox(height: 10),
              Obx(() => subscriptionController.stateSup.value.isNotEmpty
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const Text(' حالة الاشتراكات: ',
                                style: TextStyle(fontSize: 16)),
                            Text(subscriptionController.stateSup.value == "1"
                                ? "مستمر"
                                : "منتهي")
                          ],
                        ),
                      ],
                    )
                  : const SizedBox.shrink()),
              CustomTextFormAuth(
                hintText: 'ملاحظات الاشتراك',
                labelText: 'الملاحظات',
                icondata: Icons.note,
                myController: subscriptionController.notesController,
                valid: (value) {
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Obx(() {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    MaterialButton(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      textColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      color: Colors.green,
                      onPressed: () {
                        subscriptionController.addOrEdit();
                      },
                      child: Text(
                        subscriptionController.btnAddText.value,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(width: 10),
                    MaterialButton(
                      textColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      color: Colors.blue,
                      onPressed: () {
                        subscriptionController.newAdding();
                      },
                      child: const Text(
                        'جديد',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 20),
              const Text(
                'قائمة الاشتراكات',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 15),
              GetBuilder<SubscriptionController>(builder: (controller) {
                if (controller.subscriptions.isEmpty) {
                  if (controller.statusRequest == StatusRequest.loading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                  return const Center(child: Text('لا توجد بيانات'));
                }
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    border: TableBorder(
                      horizontalInside:
                          BorderSide(color: AppColor.grey, width: 1.5),
                      verticalInside:
                          BorderSide(color: AppColor.grey, width: 1.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.background,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey,
                          spreadRadius: 5,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    columns: [
                      DataColumn(
                        label: Text(
                          'م',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'اسم المشترك',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'اول الاشتراكات',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'تاريخ الانتهاء',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'المبلغ',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'تاريخ الدفع',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'حالة الدفع',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'حالة الاشتراك',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'تعديل',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'حذف',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ),
                    ],
                    rows: controller.subscriptions.asMap().entries.map((entry) {
                      int index = entry.key;
                      var subscription = entry.value;
                      var style = TextStyle(
                        color: AppColor.black,
                        fontWeight: FontWeight.w500,
                      );

                      return DataRow(
                        color: WidgetStateProperty.resolveWith<Color?>(
                          (Set<WidgetState> states) {
                            if (index % 2 == 0) {
                              return AppColor.primaryColor.withOpacity(0.1);
                            }
                            return null;
                          },
                        ),
                        cells: [
                          DataCell(Text('${index + 1}', style: style)),
                          DataCell(Text(
                            subscriptionController.schools
                                .firstWhere(
                                    (test) => test.id == subscription.schoolId)
                                .name,
                            style: style,
                          )),
                          DataCell(Text(subscription.startDate, style: style)),
                          DataCell(
                            Text(
                              subscription.endDate,
                              style: TextStyle(
                                  color: DateTime.parse(subscription.endDate)
                                          .isBefore(DateTime.now())
                                      ? Colors.red
                                      : Colors.black,
                                  fontWeight: FontWeight.bold
                                  // اللون الافتراضي
                                  ),
                            ),
                          ),
                          DataCell(Text(subscription.amount.toString(),
                              style: style)),
                          DataCell(
                              Text(subscription.paymentDate, style: style)),
                          DataCell(Text(
                            subscription.statusPayment == "paid"
                                ? "مدفوع"
                                : "غير مدفوع",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: subscription.statusPayment == "paid"
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          )),
                          DataCell(Text(
                            subscription.status == "1" ? "ساري " : "منتهي",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: subscription.status == "1"
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          )),
                          DataCell(
                            IconButton(
                              icon: Icon(Icons.edit,
                                  color: AppColor.primaryColor2, size: 24),
                              onPressed: () {
                                subscriptionController
                                    .editDataSubscription(subscription);
                              },
                            ),
                          ),
                          DataCell(
                            IconButton(
                              icon: Icon(Icons.delete,
                                  color: AppColor.primaryColor, size: 24),
                              onPressed: () {
                                subscriptionController
                                    .deleteSubscription(subscription.id);
                              },
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                );
              })
            ],
          ),
        ),
      ),
    );
  }
}
