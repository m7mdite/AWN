import 'server_config.dart';

class ApiLink {
  // ===== العنوان الأساسي (يتغير وقت التشغيل من شاشة الإعداد) =====
  static String get baseApi => '${ServerConfig.baseUrl}/api';
  static String get kSocketBaseUrl => ServerConfig.baseUrl;

  // static const String apiAi = "http://localhost:11434";
  static String get aiChat => '$baseApi/ai/chat';
  static String get aiHistory => '$baseApi/ai/history';

  // ========================auth
  static String get login => '$baseApi/auth/login';
  static String get register => '$baseApi/auth/register';
  static String get logout => '$baseApi/auth/logout';

  // ===========================all user
  static String get profile => '$baseApi/profile';
  static String get photo => '$baseApi/users/photo';
  static String get conversations => '$baseApi/conversations';
  static String get getOtherProfile => '$baseApi/users';
  static String get report => '$baseApi/reports';
  static String get supportMessage => '$baseApi/support';
  static String get requests => '$baseApi/request';
  static String get posts => '$baseApi/posts';
  static String get getPendingPosts => '$baseApi/posts/pending';
  static String get comments => '$baseApi/posts/comments';
  static String get changePassword => '$baseApi/auth/change-password';
  static String get home => '$baseApi/dashboard';

  // =========================== student
  static String get acceptRequest => '$baseApi/request/accept';
  static String get dunningOverseer => '$baseApi/request/reassign-overseer';
  static String get verify => '$baseApi/auth/verify';
  static String get getOverSeerForCourse => '$baseApi/request/course-overseers';

  // =========================== requests
  static String get getPendingRequest => '$baseApi/request/pending';
  static String get getCompletedRequests => '$baseApi/request/finished';
  static String get getRejectedRequests => '$baseApi/request/rejected';
    static String get studentLookup => '$baseApi/request/student-lookup';
  static String get getProcessingRequests => '$baseApi/request/processing';

  // ========================= treatment
  static String get getTreatments => '$baseApi/admin/treatment';

  // =========================== ml (التنبؤ بإمكانية العلاج)
  static String get predictTreatment => '$baseApi/ml/predict';

  // =========================== treatment-ml (التنبؤ بنوع المعالجة)
  static String get predictCaseType =>
      '$baseApi/treatment-ml/predict-with-image';
}