import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/center&school/view/centers.dart';
import 'package:system_quran/center&school/view/schools.dart';
import 'package:system_quran/exam/evaluation/criteria/view/evaluation_criteria_screen.dart';
import 'package:system_quran/exam/types/view/exam_type_screen.dart';
import 'package:system_quran/exam/exams/view/exam_screen.dart';
import 'package:system_quran/onboarding/view/onboarding.dart';
import 'package:system_quran/parent/view/parent.dart';
import 'package:system_quran/parents_session/daily/view/parent_dashboard_screen.dart';
import 'package:system_quran/session/add_teacher/view/add_teacher_screen.dart';
import 'package:system_quran/session/view/session_cerate.dart';
import 'package:system_quran/setting/view/setting.dart';
import 'package:system_quran/student/view/student.dart';
import 'package:system_quran/techer/view/add_tech.dart';
import 'package:system_quran/test_quran/view/type_test_quran.dart';
import 'package:system_quran/users/admin/view/admin_dashboard_screen.dart';
import 'package:system_quran/users/admin/view/admin_screen.dart';
import 'about/about.dart';
import 'add_stu_to_session/view/add_student_master.dart';
import 'attendance/view/attendance.dart';
import 'attendance_teacher/view/attendance_teacher.dart';
import 'attendance_teacher/view/taps/teacher_details_screen.dart';
import 'core/Middleware/mymiddleware.dart';
import 'core/constant/routes.dart';
import 'daily_report/view/daily_report_screen.dart';
import 'exam/exams/view/exam_viewer_screen.dart';
import 'fcm/view/notifications_view.dart';
import 'fcm/view/send_notification_view.dart';
import 'homePage/view/home_page.dart';
import 'login/view/login.dart';
import 'month_report/view/month_report.dart';

import 'month_report/view/tabs/daily_attendence_screen.dart';
import 'parents_session/attendance_stu/view/attend_stu_screen.dart.dart';
import 'parents_session/attendance_stu/view/attendance_report_parent_screen.dart';
import 'parents_session/daily/controller/parent_dashboard_controller.dart';
import 'parents_session/report/view/report_student_to_parent.dart';
import 'plans/view/plans.dart';
import 'plans/view/view_plans.dart';
import 'send_report/view/send_report_screen.dart';
import 'session/view/view_session_screen.dart';
import 'slider_images/view/slider_image_screen.dart';
import 'sqldata/view/view.dart';
import 'student/view/view_student.dart';
import 'subscriptions/view/renewSubscription_screen.dart';
import 'subscriptions/view/sub_screen.dart';
import 'test_quran/view/test_quran.dart';
import 'updates/updates_screen.dart';
import 'users/view/user_tab.dart';
import 'package:system_quran/lessons/subjects/view/subject_screen.dart';
import 'package:system_quran/lessons/subject_books/view/subject_book_screen.dart';
import 'package:system_quran/lessons/session_lessons/view/session_lesson_screen.dart';

List<GetPage<dynamic>>? routes = [
  // الصفحة الرئيسية مع middleware
  routeCus("/", () => const OnBoarding(), middlewares: [MyMiddleware()]),

  // بقية الصفحات باستخدام نفس النمط
  routeCus(AppRoutes.login, () => Login()),
  routeCus(AppRoutes.home, () => HomePage()),
  routeCus(AppRoutes.centerScreen, () => CenterScreen()),
  routeCus(AppRoutes.schoolScreen, () => SchoolScreen()),
  routeCus(AppRoutes.teacherDetailsScreen, () => TeacherDetailsScreen()),
  routeCus(AppRoutes.settingScreen, () => SettingsScreen()),
  routeCus(AppRoutes.techerScreen, () => AddTeacherPage()),
  routeCus(AppRoutes.studentScreen, () => AddStudentPage()),
  routeCus(AppRoutes.parentScreen, () => AddParentPage()),
  routeCus(AppRoutes.updateScreen, () => UpdateScreen()),
  routeCus(AppRoutes.session, () => SessionScreen()),
  routeCus(AppRoutes.users, () => UserTabsScreen()),
  routeCus(AppRoutes.sQLiteAdminScreen, () => SQLiteAdminScreen()),
  routeCus(AppRoutes.notifications, () => NotificationsView()),
  routeCus(AppRoutes.admins, () => AddAdminScreen()),
  routeCus(AppRoutes.viewPlansScreen, () => ViewPlansScreen()),
  routeCus(AppRoutes.adminDashboard, () => AdminDashboardScreen()),
  routeCus(AppRoutes.exams, () => ExamScreen()),
  routeCus(AppRoutes.examViewerScreen, () => ExamViewerScreen()),
  routeCus(AppRoutes.planStudentScreen, () => PlanStudentScreen()),
  routeCus(AppRoutes.evaluationCriteriaScreen, () => EvaluationCriteriaScreen()),
  routeCus(AppRoutes.examTypesScreen, () => ExamTypeScreen()),
  routeCus(AppRoutes.parentHomeScreen, () => ParentHomeScreen()),
  routeCus(AppRoutes.parentDashboardScreen, () => ParentDashboardScreen()),
  routeCus(AppRoutes.viewStudents, () => ViewStudents()),
  routeCus(AppRoutes.typeQuranTestScreen, () => TestTypeSelectionScreen()),
  routeCus(AppRoutes.quranTestScreen, () => QuranTestScreen()),
  routeCus(AppRoutes.sliderManagementScreen, () => SliderManagementScreen()),
  routeCus(AppRoutes.sendNotificationView, () => SendNotificationView()),
  routeCus(AppRoutes.aboutApp, () => const AboutAppScreen()),
  routeCus(AppRoutes.sendReportScreen, () => SendReportScreen()),
  routeCus(AppRoutes.renewSubscriptionScreen, () => const RenewSubscriptionScreen()),
  routeCus(AppRoutes.studentDetailsScreen, () => StudentDetailsScreen()),
  routeCus(AppRoutes.subscriptionScreen, () => SubscriptionScreen()),
  routeCus(AppRoutes.reportStudentToParent, () => ReportStudentToParent()),
  routeCus(AppRoutes.attendanceReportParentScreen, () => ParentAttendanceReport()),
  routeCus(AppRoutes.attendanceScreen, () => StudentAttendanceScreen()),
  routeCus(AppRoutes.sessionTeacherScreen, () => SessionTeacherScreen()),
  routeCus(AppRoutes.attendanceTeacherScreen, () => TeacherAttendanceScreen()),
  routeCus(AppRoutes.studentSessionScreen, () => StudentSessionScreen()),
  routeCus(AppRoutes.viewStudentSessionScreen, () => ViewStudentSessionScreen()),
  routeCus(AppRoutes.dailyReportScreen, () => StudentDailyReportScreen()),
  routeCus(AppRoutes.mothReportScreen, () => MothReportScreen()),
  routeCus(AppRoutes.subjects, () => SubjectScreen()),
  routeCus(AppRoutes.subjectBooks, () => SubjectBookScreen()),
  routeCus(AppRoutes.sessionLessons, () => SessionLessonScreen()),
];

// دالة مساعدة لإنشاء صفحات بنمط موحد
GetPage routeCus(String name, Widget Function() page, {List<GetMiddleware>? middlewares}) {
  return GetPage(
    name: name,
    page: page,
    middlewares: middlewares,
    transition: Transition.fadeIn,
    transitionDuration: const Duration(milliseconds: 600),
    curve: Curves.easeInOut,
  );
}
