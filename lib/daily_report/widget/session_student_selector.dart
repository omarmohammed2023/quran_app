import 'package:flutter/material.dart';
import '../../sqldata/data/sqlift.dart';
import '../../techer/view/widget/custom_dropdown.dart';
import 'package:sqflite/sqflite.dart';

final SqlDB sqlDB = SqlDB();

class SessionStudentSelector extends StatefulWidget {
  final void Function(String? sessionId, String? studentId, List? StudentData)? onSelected;

  const SessionStudentSelector({
    super.key,
    this.onSelected,
  });

  // دالة افتراضية لجلب الحلقات من قاعدة البيانات المحلية
  static Future<List<Map<String, String>>> defaultFetchSessions() async {
    Database? mydb = await sqlDB.db;
    if (mydb == null) return [];
    final result = await mydb.query("session_create");
    return result
        .map((row) => {
              'id': row['session_id'].toString(),
              'name': row['session_name'].toString(),
            })
        .toList();
  }

  // دالة افتراضية لجلب الطلاب من قاعدة البيانات المحلية حسب رقم الحلقة
  static Future<List<Map<String, String>>> defaultFetchStudents(String sessionId) async {
    Database? mydb = await sqlDB.db;
    if (mydb == null) return [];
    final result = await mydb.query(
      "view_student_sessions",
      where: 'session_id = ?',
      whereArgs: [sessionId],
    );
    return result
        .map((row) => {
              'id': row['student_id'].toString(),
              'name': row['student_name'].toString(),
            })
        .toList();
  }

  @override
  State<SessionStudentSelector> createState() => _SessionStudentSelectorState();
}

class _SessionStudentSelectorState extends State<SessionStudentSelector> {
  List<Map<String, String>> sessions = [];
  Map<String, List<Map<String, String>>> studentsBySession = {};
  List<Map<String, String>> students = [];

  String? selectedSession = "";
  String? selectedStudent = "";

  bool loadingSessions = false;
  bool loadingStudents = false;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() {
      loadingSessions = true;
      loadingStudents = true;
    });
    // جلب جميع الحلقات
    sessions = await SessionStudentSelector.defaultFetchSessions();
    // جلب جميع الطلاب لكل حلقة
    studentsBySession.clear();
    for (var session in sessions) {
      String sessionId = session['id'] ?? '';
      studentsBySession[sessionId] = await SessionStudentSelector.defaultFetchStudents(sessionId);
    }
    setState(() {
      loadingSessions = false;
      loadingStudents = false;
    });
  }

  void _onSessionChanged(String? value) {
    setState(() {
      selectedSession = value;
      selectedStudent = null;
      students = value != null ? studentsBySession[value] ?? [] : [];
    });
    widget.onSelected?.call(selectedSession, null, students);
  }

  void _onStudentChanged(String? value) {
    setState(() => selectedStudent = value);
    widget.onSelected?.call(selectedSession, selectedStudent, students);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // اختيار الحلقة فقط
        loadingSessions
            ? const CircularProgressIndicator()
            : CustomDropdown(
                label: "اختر الحلقة",
                selectedItem: (selectedSession != null &&
                        selectedSession!.isNotEmpty &&
                        sessions.any((s) => s["id"] == selectedSession))
                    ? selectedSession
                    : null,
                items: sessions
                    .map((s) => DropdownMenuItem<String>(
                          value: s["id"],
                          child: Text(s["name"] ?? ""),
                        ))
                    .toList(),
                onChanged: _onSessionChanged,
              ),

        const SizedBox(height: 10),

        // اختيار الطالب
        loadingStudents
            ? const CircularProgressIndicator()
            : CustomDropdown(
                label: students.isNotEmpty ? "اختر الطالب" : "اختر الحلقة أولا",
                selectedItem: (selectedStudent != null &&
                        selectedStudent!.isNotEmpty &&
                        students.any((s) => s["id"] == selectedStudent))
                    ? selectedStudent
                    : null,
                items: students
                    .map((s) => DropdownMenuItem<String>(
                          value: s["id"],
                          child: Text(s["name"] ?? ""),
                        ))
                    .toList(),
                onChanged: _onStudentChanged,
              ),
      ],
    );
  }

  Future<List<Map<String, dynamic>>> getSessionsFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("session_create") : [];
  }

  Future<List<Map<String, dynamic>>> getAllSessionStudentFromLocal() async {
    Database? mydb = await sqlDB.db;
    return mydb != null ? await mydb.query("view_student_sessions") : [];
  }
}

class SessionSelector extends StatefulWidget {
  final void Function(String? sessionId)? onSelected;
  const SessionSelector({super.key, this.onSelected});

  @override
  State<SessionSelector> createState() => _SessionSelectorState();
}

class _SessionSelectorState extends State<SessionSelector> {
  List<Map<String, String>> sessions = [];
  String? selectedSession = "";
  bool loadingSessions = false;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => loadingSessions = true);
    sessions = await SessionStudentSelector.defaultFetchSessions();
    setState(() => loadingSessions = false);
  }

  void _onSessionChanged(String? value) {
    setState(() => selectedSession = value);
    widget.onSelected?.call(selectedSession);
  }

  @override
  Widget build(BuildContext context) {
    return loadingSessions
        ? const CircularProgressIndicator()
        : CustomDropdown(
            label: "اختر الحلقة",
            selectedItem: (selectedSession != null &&
                    selectedSession!.isNotEmpty &&
                    sessions.any((s) => s["id"] == selectedSession))
                ? selectedSession
                : null,
            items: sessions
                .map((s) => DropdownMenuItem<String>(
                      value: s["id"],
                      child: Text(s["name"] ?? ""),
                    ))
                .toList(),
            onChanged: _onSessionChanged,
          );
  }
}
