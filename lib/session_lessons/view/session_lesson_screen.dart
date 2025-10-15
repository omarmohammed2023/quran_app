import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../core/constant/color.dart';
import '../../../core/class/crud.dart';
import '../../../techer/view/widget/custom_dropdown.dart';
import '../../../techer/view/widget/customtextformAuth.dart';
import '../../lessons/session_lessons/controller/session_lesson_controller.dart';
import '../../lessons/session_lessons/data/session_lesson_data.dart';

class SessionLessonScreen extends StatelessWidget {
  final SessionLessonController lessonController =
      Get.put(SessionLessonController(SessionLessonData(Crud())));

  SessionLessonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primaryColor,
          title: const Text('إدارة الدروس'),
          centerTitle: true,
          elevation: 5,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(
                child: Text(
                  "إضافة درس",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Tab(
                child: Text(
                  "عرض الدروس",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        body: Form(
          key: lessonController.formState,
          child: TabBarView(
            children: [
              _buildAddLessonTab(),
              _buildViewLessonsTab(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddLessonTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => lessonController.selectDate(
                  Get.context!, lessonController.dataController),
              child: AbsorbPointer(
                child: CustomTextFormAuth(
                  hintText: "تاريخ التقرير",
                  labelText: "تاريخ التقرير",
                  icondata: Icons.calendar_today,
                  myController: lessonController.dataController,
                  valid: (value) {
                    if (value!.isEmpty) {
                      return 'يرجى تحديد تاريخ التقرير';
                    }
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Obx(() {
              return CustomDropdown(
                label: "اختر الحلقة",
                selectedItem: lessonController.selectedSessionId.value.isEmpty
                    ? null
                    : lessonController.selectedSessionId.value,
                items: lessonController.sessions.map((session) {
                  return DropdownMenuItem<String>(
                    value: session.sessionId,
                    child: Text(session.sessionName ?? 'اسم غير متوفر'),
                  );
                }).toList(),
                onChanged: (newValue) {
                  lessonController.selectedSessionId.value = newValue!;
                },
              ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0);
            }),
            const SizedBox(height: 10),
            Obx(() {
              if (lessonController.isBooksLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              return CustomDropdown(
                label: "اختر الكتاب",
                selectedItem: lessonController.selectedBookId.value.isEmpty
                    ? null
                    : lessonController
                        .selectedBookId.value, // تعديل استخدام selectedBookId.
                items: lessonController.books.map((book) {
                  return DropdownMenuItem<String>(
                    value: book["id"].toString(),
                    child: Text(book['title']),
                  );
                }).toList(),
                onChanged: (value) {
                  lessonController.selectedBookId.value = value!;
                },
              ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0);
            }),
            const SizedBox(height: 10),
            CustomTextFormAuth(
              hintText: 'أدخل عنوان الدرس',
              labelText: 'عنوان الدرس',
              icondata: Icons.title,
              myController: lessonController.titleController,
              keyboardType: TextInputType.text,
              valid: (value) {
                if (value!.isEmpty) {
                  return 'يرجى إدخال عنوان الدرس';
                }
                return null;
              },
            ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0),
            const SizedBox(height: 10),
            CustomTextFormAuth(
              maxLine: 4,
              hintText: 'أدخل تفاصيل الدرس',
              labelText: 'تفاصيل الدرس',
              icondata: Icons.description,
              myController: lessonController.contentController,
              keyboardType: TextInputType.text,
              valid: (value) {
                if (value!.isEmpty) {
                  return 'يرجى إدخال تفاصيل الدرس';
                }
                return null;
              },
            ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0),
            const SizedBox(height: 10),
            CustomTextFormAuth(
              hintText: 'أدخل ملاحظات',
              labelText: 'الملاحظات',
              icondata: Icons.note_alt,
              myController: lessonController.notesController,
              keyboardType: TextInputType.text,
              valid: (value) {
                return null;
              },
            ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.5, end: 0),
            const SizedBox(height: 10),
            Center(
              child: Obx(() {
                if (lessonController.isAddingLesson.value) {
                  return const CircularProgressIndicator();
                }
                return ElevatedButton.icon(
                  onPressed: () {
                    lessonController.addLesson(
                        // lessonController.selectedSessionId.value,
                        // lessonController.selectedBookId.value,
                        // lessonController.titleController.text,
                        // lessonController.contentController.text,
                        // lessonController.notesController.text,
                        // lessonController.dataController.text
                        );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة الدرس'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryColor,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewLessonsTab() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          SizedBox(height: 20),
          Obx(() {
            return CustomDropdown(
              label: "اختر الحلقة",
              selectedItem: lessonController.selectedSessionId.value.isEmpty
                  ? null
                  : lessonController.selectedSessionId.value,
              items: lessonController.sessions.map((session) {
                return DropdownMenuItem<String>(
                  value: session.sessionId,
                  child: Text(session.sessionName ?? 'اسم غير متوفر'),
                );
              }).toList(),
              onChanged: (newValue) {
                lessonController.selectedSessionId.value = newValue!;
                lessonController.fetchLessons();
              },
            );
          }),
          const SizedBox(height: 20),
          Expanded(child: Obx(() {
            if (lessonController.isLoadingLessons.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (lessonController.lessons.isEmpty) {
              return const Center(
                child: Text(
                  'لا توجد دروس لهذه الحلقة.',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              );
            }
            return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  border: TableBorder(
                      verticalInside: BorderSide(
                        color: AppColor.primaryColor.withOpacity(0.5),
                        width: 1,
                      ),
                      horizontalInside: BorderSide(
                        color: AppColor.primaryColor.withOpacity(0.5),
                        width: 1,
                      ),
                      bottom: BorderSide(
                        color: AppColor.primaryColor.withOpacity(0.5),
                        width: 1,
                      )),
                  headingRowColor: WidgetStateProperty.all(
                      AppColor.primaryColor.withOpacity(0.7)),
                  headingTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  dataRowColor: WidgetStateProperty.resolveWith<Color?>(
                    (Set<WidgetState> states) {
                      if (states.contains(WidgetState.selected)) {
                        return AppColor.primaryColor.withOpacity(0.2);
                      }
                      return Colors.white;
                    },
                  ),
                  dataTextStyle: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                  columns: const [
                    DataColumn(label: Text('رقم')),
                    DataColumn(label: Text('اسم الكتاب')),
                    DataColumn(label: Text('عنوان الدرس')),
                    DataColumn(label: Text('التاريخ')),
                    DataColumn(label: Text('تعديل')),
                    DataColumn(label: Text('حذف')),
                  ],
                  rows: lessonController.lessons.asMap().entries.map((entry) {
                    final index = entry.key + 1; // Adding 1 to make it 1-based
                    final lesson = entry.value;

                    // البحث عن اسم الكتاب باستخدام bookId
                    final book = lessonController.books.firstWhere(
                      (book) => book['id'].toString() == lesson.bookId,
                      orElse: () => {'title': 'غير متوفر'},
                    );

                    return DataRow(
                      cells: [
                        DataCell(Text(index.toString())), // Serial number
                        DataCell(
                          Text(
                            book['title'] ?? 'غير متوفر',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataCell(Text(lesson.lessonTitle)),
                        DataCell(Text(lesson.lessonDate)),
                        DataCell(
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              _showEditLessonDialog(Get.context!, lesson);
                            },
                          ),
                        ),
                        DataCell(
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              _showDeleteConfirmationDialog(
                                  Get.context!, lesson.id);
                            },
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ));
          }))
        ],
      ),
    );
  }

  void _showLessonDetailsDialog(BuildContext context, lesson) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        title: Text(
          lesson.lessonTitle ?? 'تفاصيل الدرس',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: AppColor.primaryColor,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_today, color: AppColor.primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    'التاريخ: ${lesson.lessonDate ?? 'غير متوفر'}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Icon(Icons.description, color: AppColor.primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'المحتوى: ${lesson.content ?? 'غير متوفر'}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Icon(Icons.note_alt, color: AppColor.primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ملاحظات: ${lesson.notes.isNotEmpty ? lesson.notes : 'لا توجد ملاحظات'}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'إغلاق',
              style: TextStyle(
                color: AppColor.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void dialog(BuildContext context, lesson) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(lesson.lessonTitle ?? 'تفاصيل الدرس'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('التاريخ: ${lesson.lessonDate ?? 'غير متوفر'}'),
                const SizedBox(height: 10),
                Text('المحتوى: ${lesson.content ?? 'غير متوفر'}'),
                const SizedBox(height: 10),
                Text(
                    'ملاحظات: ${lesson.notes.isNotEmpty ? lesson.notes : 'لا توجد ملاحظات'}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }

  void _showEditLessonDialog(BuildContext context, lesson) {
    final titleController = TextEditingController(text: lesson.lessonTitle);
    final contentController = TextEditingController(text: lesson.content);
    final notesController = TextEditingController(text: lesson.notes);
    final dateController = TextEditingController(text: lesson.lessonDate);

    Get.dialog(
      AlertDialog(
        title: const Text('تعديل الدرس'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextFormAuth(
                hintText: 'عنوان الدرس',
                labelText: 'عنوان الدرس',
                icondata: Icons.title,
                myController: titleController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'يرجى إدخال عنوان الدرس';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: 'تفاصيل الدرس',
                labelText: 'تفاصيل الدرس',
                icondata: Icons.description,
                myController: contentController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'يرجى إدخال تفاصيل الدرس';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: 'ملاحظات',
                labelText: 'ملاحظات',
                icondata: Icons.note_alt,
                myController: notesController,
                valid: (value) {
                  return null;
                },
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () =>
                    lessonController.selectDate(context, dateController),
                child: AbsorbPointer(
                  child: CustomTextFormAuth(
                    hintText: "تاريخ التقرير",
                    labelText: "تاريخ التقرير",
                    icondata: Icons.calendar_today,
                    myController: dateController,
                    valid: (value) {
                      if (value!.isEmpty) {
                        return 'يرجى تحديد تاريخ التقرير';
                      }
                      return null;
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              // تنفيذ عملية التعديل
              lessonController.editLesson(
                lesson.id,
                titleController.text,
                contentController.text,
                notesController.text,
                dateController.text,
                lessonController.selectedSessionId.value,
              );
            },
            child: const Text('تعديل'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, String lessonId) {
    Get.dialog(
      AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من أنك تريد حذف هذا الدرس؟'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              // تنفيذ عملية الحذف
              lessonController.deleteLesson(lessonId);
              Get.back();
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}
