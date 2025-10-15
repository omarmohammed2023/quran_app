import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/techer/view/widget/customtextformAuth.dart';
import '../../../core/class/crud.dart';
import '../../subjects/controller/subject_controller.dart';
import '../../subjects/data/subject_data.dart';
import '../controller/subject_book_controller.dart';
import '../data/subject_book_data.dart';

class SubjectBookScreen extends StatelessWidget {
  final SubjectBookController bookController =
      Get.put(SubjectBookController(SubjectBookData(Crud())));
  final SubjectController subjectController =
      Get.put(SubjectController(SubjectData(Crud())));

  SubjectBookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        title: const Text('إدارة الكتب'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddBookDialog(context),
          ),
        ],
      ),
      body: Obx(() {
        if (bookController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (bookController.books.isEmpty) {
          return const Center(
            child: Text(
              'لا توجد كتب مضافة.',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }
        return ListView.builder(
          itemCount: bookController.books.length,
          itemBuilder: (context, index) {
            final book = bookController.books[index];
            return Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  title: Text(
                    book.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 5),
                      Text('المؤلف: ${book.author}'),
                      const SizedBox(height: 5),
                      Text('المستوى: ${book.level}'),
                      if (book.notes.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            'ملاحظات: ${book.notes}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showEditBookDialog(
                          context,
                          book.id,
                          book.subjectId,
                          book.title,
                          book.author,
                          book.level,
                          book.notes,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => bookController.deleteBook(book.id),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  void _showAddBookDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('إضافة كتاب جديد'),
        content: Form(
          key: bookController.formState,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(() {
                  if (subjectController.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'اختر القسم',
                      border: OutlineInputBorder(),
                    ),
                    items: subjectController.subjects.map((subject) {
                      return DropdownMenuItem<String>(
                        value: subject.id,
                        child: Text(subject.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      bookController.selectedSubjectId = value;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى اختيار القسم';
                      }
                      return null;
                    },
                  );
                }),
                const SizedBox(height: 10),
                CustomTextFormAuth(
                  hintText: 'عنوان الكتاب',
                  labelText: 'عنوان الكتاب',
                  icondata: Icons.book,
                  myController: bookController.titleController,
                  valid: (value) {
                    if (value!.isEmpty) {
                      return 'يرجى إدخال عنوان الكتاب';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                CustomTextFormAuth(
                  hintText: 'المؤلف',
                  labelText: 'المؤلف',
                  icondata: Icons.person,
                  myController: bookController.authorController,
                  valid: (value) {
                    if (value!.isEmpty) {
                      return 'يرجى إدخال اسم المؤلف';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                CustomTextFormAuth(
                  hintText: 'المستوى',
                  labelText: 'المستوى',
                  icondata: Icons.school,
                  myController: bookController.levelController,
                  valid: (value) {
                    if (value!.isEmpty) {
                      return 'يرجى إدخال المستوى';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                CustomTextFormAuth(
                  hintText: 'ملاحظات',
                  labelText: 'ملاحظات',
                  icondata: Icons.note,
                  myController: bookController.notesController,
                  valid: (value) {
                    return null; // السماح بأن تكون الملاحظات فارغة
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!bookController.formState.currentState!.validate()) {
                Get.snackbar(
                  "ملاحظة",
                  "يرجى ملء الحقول المطلوبة",
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }
              bookController.addBook();
              Get.back();
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  void _showEditBookDialog(BuildContext context, String id, String subjectId,
      String title, String author, String level, String notes) {
    final titleController = TextEditingController(text: title);
    final authorController = TextEditingController(text: author);
    final levelController = TextEditingController(text: level);
    final notesController = TextEditingController(text: notes);
    String? selectedSubjectId = subjectId;

    Get.dialog(
      AlertDialog(
        title: const Text('تعديل الكتاب'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() {
                if (subjectController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                return DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'اختر القسم',
                    border: OutlineInputBorder(),
                  ),
                  value: selectedSubjectId,
                  items: subjectController.subjects.map((subject) {
                    return DropdownMenuItem<String>(
                      value: subject.id,
                      child: Text(subject.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    selectedSubjectId = value;
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'يرجى اختيار القسم';
                    }
                    return null;
                  },
                );
              }),
              const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: 'عنوان الكتاب',
                labelText: 'عنوان الكتاب',
                icondata: Icons.book,
                myController: titleController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'يرجى إدخال عنوان الكتاب';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: 'المؤلف',
                labelText: 'المؤلف',
                icondata: Icons.person,
                myController: authorController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'يرجى إدخال اسم المؤلف';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: 'المستوى',
                labelText: 'المستوى',
                icondata: Icons.school,
                myController: levelController,
                valid: (value) {
                  if (value!.isEmpty) {
                    return 'يرجى إدخال المستوى';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              CustomTextFormAuth(
                hintText: 'ملاحظات',
                labelText: 'ملاحظات',
                icondata: Icons.note,
                myController: notesController,
                valid: (value) {
                  return null;
                },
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
              if (selectedSubjectId == null) {
                Get.snackbar('خطأ', 'يرجى اختيار القسم',
                    backgroundColor: Colors.red, colorText: Colors.white);
                return;
              }
              bookController.editBook(
                id,
                selectedSubjectId!,
                titleController.text,
                authorController.text,
                levelController.text,
                notesController.text,
              );
              Get.back();
            },
            child: const Text('تعديل'),
          ),
        ],
      ),
    );
  }
}
