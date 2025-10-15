class AppLink {
  // static const String server = "http://192.168.1.5/quran_system";
  static const String server = "https://appquran.fun/quran_system";
  // https://api.al-mudhaffarpress.com
  // http://192.168.1.4/quran_system
  //"https://appquran.fun/quran_system"
  static const String test = "$server/test.php";
  static const String apiImageRoute = "$server/upload/school_";
  static const String apiImage = "$server/upload/school_sliders_images";
// =================== الاشعارات ==========================
  static const String sendNotification = "$server/fcm/send.php";
  static const String getParentsWithTokens = "$server/fcm/get_parents_with_tokens.php";
  static const String getTeachersWithTokens = "$server/fcm/get_teachers_with_tokens.php";
// =================== center ==========================
  static const String addCenter = "$server/center/add.php";
  static const String getCenter = "$server/center/read.php";
  static const String deleteCenter = "$server/center/delete.php";
  static const String editCenter = "$server/center/edit.php";
// =================== exams ==========================
  static const String addExams = "$server/exams/exams/save_exam.php";
  static const String deleteExams = "$server/exams/exams/delete.php";
  static const String editExams = "$server/exams/exams/edit.php";
  static const String getExams = "$server/exams/exams/read.php";
// =================== plans ==========================
  static const String addPlan = "$server/plans/add.php";
  static const String getPlan = "$server/plans/read.php";
  static const String getPlansByData = "$server/plans/get_plans_by_data.php";
  static const String deletePlan = "$server/plans/delete.php";
  static const String editPlan = "$server/plans/edit.php";
  static const String uploadPlans = "$server/plans/upload_plans.php";
  static const String downloadPlans = "$server/plans/download_plans.php";
// =================== session_lessons ==========================
  static const String addLesson = "$server/session_lessons/add.php";
  static const String getLesson = "$server/session_lessons/read.php";
  static const String deleteLesson = "$server/session_lessons/delete.php";
  static const String editLesson = "$server/session_lessons/edit.php";
  ///////////////////school//////////////////////////////////
  static const String addSchool = "$server/school/add.php";
  static const String deleteSchool = "$server/school/delete.php";
  static const String editSchool = "$server/school/edit.php";
  static const String getSchool = "$server/school/read.php";
  ///////////////////slider_images//////////////////////////////////
  static const String addSlider = "$server/slider_image/add.php";
  static const String deleteSlider = "$server/slider_image/delete.php";
  static const String editSlider = "$server/slider_image/edit.php";
  static const String getSliders = "$server/slider_image/read.php";
  static const String getInHome = "$server/slider_image/read_in_home.php";
  ///////////////////Techer/////////////////////////////////
  static const String addTecher = "$server/techer/add.php";
  static const String deleteTecher = "$server/techer/delete.php";
  static const String editTecher = "$server/techer/edit.php";
  static const String getTecher = "$server/techer/read.php";
  ///////////////////Student/////////////////////////////////
  static const String addStudent = "$server/student/add.php";
  static const String deleteStudent = "$server/student/delete.php";
  static const String editStudent = "$server/student/edit.php";
  static const String getStudent = "$server/student/read.php";
  static const String getDataStudent = "$server/student/view_data_student.php";
  ///////////////////parent////////////////////////////////////
  static const String addParent = "$server/parent/add.php";
  static const String deleteParent = "$server/parent/delete.php";
  static const String editParent = "$server/parent/edit.php";
  static const String getParent = "$server/parent/read.php";
  ///////////////////session////////////////////////////////////
  static const String addSession = "$server/session/add.php";
  static const String deleteSession = "$server/session/delete.php";
  static const String editSession = "$server/session/edit.php";
  static const String getSession = "$server/session/read.php";
  ///////////////////session&teacher////////////////////////////////////
  static const String addSessionTeacher = "$server/session/session_teacher/add.php";
  static const String deleteSessionTeacher = "$server/session/session_teacher/delete.php";
  static const String editSessionTeacher = "$server/session/session_teacher/edit.php";
  static const String getSessionTeacher = "$server/session/session_teacher/read.php";
  ///////////////////Student&Sessions////////////////////////////////////
  static const String addStudentSessions = "$server/session/session_student/add.php";
  static const String deleteStudentSessions = "$server/session/session_student/delete.php";
  static const String editStudentSessions = "$server/session/session_student/edit.php";
  static const String getStudentSessions = "$server/session/session_student/read.php";
  static const String getStudentBySessions = "$server/session/session_student/get_student_by_session.php";
// ================================= التحضير ========================== //
  static const String addAttendance = "$server/attendance/add.php";
  static const String deleteAttendance = "$server/attendance/delete.php";
  static const String deleteAllAttendance = "$server/attendance/delete_by_session.php";
  static const String editAttendance = "$server/attendance/edit.php";
  static const String getAttendance = "$server/attendance/read.php";
// =================================  التحضير  المدرسين========================== //
  static const String addTeacherAttendance = "$server/attendance_teachers/add.php";
  static const String deleteTeacherAttendance = "$server/attendance_teachers/delete.php";
  static const String editTeacherAttendance = "$server/attendance_teachers/edit.php";
  static const String getTeacherAttendance = "$server/attendance_teachers/read.php";
// =================================  تقرير  الطلاب ========================== //
  static const String addReport = "$server/daily_report/add.php";
  static const String deleteReport = "$server/daily_report/delete.php";
  static const String deleteAllReport = "$server/daily_report/delete_all_rep.php";
  static const String editReport = "$server/daily_report/edit.php";
  static const String getReports = "$server/daily_report/read.php";
// =================================  تقرير  الشهريه للحلقات ========================== //
  // static const String addReport = "$server/daily_report/add.php";
  // static const String deleteReport = "$server/daily_report/delete.php";
  // static const String editReport = "$server/daily_report/edit.php";
  static const String getReportsMonth = "$server/report_month/read_report.php";
  static const String getReport = "$server/report_month/read.php";
// =================================  المستخدمين   ========================== //
  static const String addUser = "$server/user/add.php";
  static const String deleteUser = "$server/user/delete.php";
  static const String editUser = "$server/user/edit.php";
  static const String getUsers = "$server/user/read.php";
  static const String changePassword = "$server/user/change_password.php";
// =================================  الاشتراكات   ========================== //
  static const String addSubscription = "$server/subscriptions/add.php";
  static const String deleteSubscription = "$server/subscriptions/delete.php";
  static const String editSubscription = "$server/subscriptions/edit.php";
  static const String getSubscriptions = "$server/subscriptions/read.php";
// =================================  المدراء   ========================== //
  static const String addManager = "$server/managers/add.php";
  static const String deleteManager = "$server/managers/delete.php";
  static const String editManager = "$server/managers/edit.php";
  static const String getManagers = "$server/managers/read.php";
// =================================  admin   ========================== //
  static const String addAdmin = "$server/Admin/add.php";
  static const String deleteAdmin = "$server/Admin/delete.php";
  static const String editAdmin = "$server/Admin/edit.php";
  static const String getAdmins = "$server/admin/read.php";
// =================================  TOKEN   ========================== //
  static const String addToken = "$server/fcm/add_token.php";
  static const String deleteToken = "$server/fcm/delete.php";
  static const String editToken = "$server/fcm/edit.php";
  static const String getTokens = "$server/fcm/read.php";
// =================================  واجهات اولياء الامور   ========================== //
  static const String getParentStudents = "$server/parent_session/read.php";
  static const String getStudentReports = "$server/parent_session/read_rep.php";
  static const String getParentAttendance = "$server/parent_session/get_attendance_student.php";
  // static const String deleteAdmin = "$server/Admin/delete.php";
  // static const String editAdmin = "$server/Admin/edit.php";
  // static const String getAdmins = "$server/admin/read.php";
// ================================= Auth ========================== //
  static const String getDataSub = "$server/auth/get_data_sub.php";

  static const String login = "$server/auth/login.php";
  static const String loginParent = "$server/auth/login_parent.php";
  // static const String signUp = "$server/auth/singup.php";

  // static const String verifycodessignup = "$server/auth/verfiycode.php";
  // static const String resend = "$server/auth/resend.php";
  // static const String resendcodeverfiy = "$server/auth/resendcodeverfiy.php";
//================================= ForgetPassword ========================== //

  static const String checkEmail = "$server/forgetpassword/checkemail.php";
  static const String resetPassword = "$server/forgetpassword/resetpassword.php";
  static const String verifycodeforgetpassword = "$server/forgetpassword/verifycode.php";

// // Home

  static const String homepage = "$server/home.php";
// //========================== Image ============================
  static const String imagestCategories = "$server/upload/categories";
  static const String imagestItems = "$server/upload/items";
  // // items
  static const String items = "$server/items/items.php";
  static const String searchitems = "$server/items/search.php";
// // =============================================================
// // Favorite

  // static const String favoriteAdd = "$server/favorite/add.php";
  // static const String favoriteRemove = "$server/favorite/remove.php";
  // static const String favoriteView = "$server/favorite/view.php";
  // static const String deleteFormFavorite =
  //     "$server/favorite/deleteformfavorite.php";
// //
  // Cart
  // static const String cartview = "$server/cart/view.php";
  // static const String cartadd = "$server/cart/add.php";
  // static const String cartdelete = "$server/cart/delete.php";
  // static const String cartgetcountitems = "$server/cart/getcountitem.php";

  //coupon
  static const String checkcoupon = "$server/coupon/checkcoupons.php";
/////////////////////////subject/////////////////////
  static const String addSubject = "$server/subjects/add.php";
  static const String getSubjects = "$server/subjects/read.php";
  static const String editSubject = "$server/subjects/edit.php";
  static const String deleteSubject = "$server/subjects/delete.php";
///////////////////////////book/////////////////////
  static const String addBook = "$server/subject_book/add.php";
  static const String getBook = "$server/subject_book/read.php";
  static const String editBook = "$server/subject_book/edit.php";
  static const String deleteBook = "$server/subject_book/delete.php";
///////////////////////////book/////////////////////
  static const String addTypeExam = "$server/exams/exam_types/add.php";
  static const String getTypeExam = "$server/exams/exam_types/read.php";
  static const String editTypeExam = "$server/exams/exam_types/edit.php";
  static const String deleteTypeExam = "$server/exams/exam_types/delete.php";
///////////////////////////book/////////////////////
  static const String addCriterion = "$server/exams/evaluation_criteria/add.php";
  static const String getCriterion = "$server/exams/evaluation_criteria/read.php";
  static const String editCriterion = "$server/exams/evaluation_criteria/edit.php";
  static const String deleteCriterion = "$server/exams/evaluation_criteria/delete.php";

  // static const String test = "$server/test.php";

//   static const String notification = "$server/notification.php";

// // Home

//   static const String homepage = "$server/home.php";

//   static const String searchitems = "$server/items/search.php";

// // Favorite

//   static const String favoriteAdd = "$server/favorite/add.php";
//   static const String favoriteRemove = "$server/favorite/remove.php";
//   static const String favoriteView = "$server/favorite/view.php";
//   static const String deletefromfavroite =
//       "$server/favorite/deletefromfavroite.php";

//   // Cart
//   static const String cartview = "$server/cart/view.php";
//   static const String cartadd = "$server/cart/add.php";
//   static const String cartdelete = "$server/cart/delete.php";
//   static const String cartgetcountitems = "$server/cart/getcountitems.php";

//   // Address

//   static const String addressView = "$server/address/view.php";
//   static const String addressAdd = "$server/address/add.php";
//   static const String addressEdit = "$server/address/edit.php";
//   static const String addressDelete = "$server/address/delete.php";

//   // Coupon

//   static const String checkcoupon  = "$server/coupon/checkcoupon.php";

//   // Checkout

//   static const String checkout  = "$server/orders/checkout.php";

//   static const String pendingorders  = "$server/orders/pending.php";
//   static const String ordersarchive  = "$server/orders/archive.php";
//   static const String ordersdetails  = "$server/orders/details.php";
//   static const String ordersdelete  = "$server/orders/delete.php";
}
