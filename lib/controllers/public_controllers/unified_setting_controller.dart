import 'dart:io';

import 'package:get/get.dart';

import '../../server_config.dart';
import '../../services/local_storge/local_user_storage.dart';
import '../../services/remote/public_remotes/unified_profile_remote.dart';
import '../../services/remote/crud.dart';
import '../../utils/app_constants/status_request.dart';
import '../../views/widgets/dialog/submit_dialog.dart';
import '../../app_route.dart';
import '../../services/functions/upload_picture.dart';
import '../../services/session_service.dart';
import '../../services/notification/websocket_service.dart';
import '../student_controllers/verification_gate_controller.dart';

class UnifiedSettingController extends GetxController {
  final localStorage = Get.find<LocalUserStorage>();
  WebSocketService webSocketService = Get.find<WebSocketService>();

  final UnifiedProfileRemote remote = UnifiedProfileRemote(Get.find());
  File? document;
  Rx<StatusRequest> statusRequest = StatusRequest.none.obs;
  RxString profilePicture = "".obs;
  RxString fullName = "".obs;
  RxString role = "".obs;
  RxBool isLoading = false.obs;
  RxBool isVerified = false.obs;

  RxString universityNumber = "".obs;
  RxString category = "".obs;
  RxInt completedCases = 0.obs;
  RxInt inProgressCases = 0.obs;
  RxString age = "".obs;
  RxString gender = "".obs;
  RxString phoneNumber = "".obs;
  RxString bio = "".obs;

  @override
  void onInit() {
    super.onInit();
    loadLocalData();
    fetchProfileData();
  }

  void loadLocalData() async {
    fullName.value = localStorage.getFullName();
    role.value = await localStorage.getRole() ?? "";
    profilePicture.value = localStorage.getProfilePicture() ?? "";
    phoneNumber.value = localStorage.getPhoneNumber() ?? "";
    bio.value = localStorage.getBio() ?? "";
    isVerified.value = localStorage.isVerified();

    if (role.value == 'student') {
      universityNumber.value = localStorage.getUniversityNumber() ?? "";
      category.value = localStorage.getCategory() ?? "";
    }
    if (role.value == 'patient') {
      age.value = localStorage.getAge() ?? "";
      gender.value = localStorage.getGender() ?? "";
    }
  }

  Future<void> fetchProfileData() async {
    isLoading.value = true;
    statusRequest.value = StatusRequest.loading;
    try {
      final result = await remote.getMyProfile();
      switch (result) {
        case ApiSuccess(data: final body) when body['data'] != null:
          statusRequest.value = StatusRequest.success;
          await _applyProfileData(body['data']);
        case ApiSuccess():
          statusRequest.value = StatusRequest.failure;
          Get.snackbar('خطأ', 'فشل تحميل البيانات');
        case ApiFailure(:final status, :final message):
          statusRequest.value = status;
          Get.snackbar('خطأ', message ?? 'فشل تحميل البيانات');
      }
    } catch (_) {
      statusRequest.value = StatusRequest.serverFailure;
      Get.snackbar('خطأ', 'فشل تحميل البيانات');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _applyProfileData(Map data) async {
    fullName.value =
        "${data['first_name'] ?? ''} ${data['father_name'] ?? ''} ${data['last_name'] ?? ''}";
    profilePicture.value =
        ServerConfig.fixUrl(data['profile_photo']?['url']) ?? "";
    phoneNumber.value = data['phone_number'] ?? "";
    bio.value = data['bio'] ?? "";

    if (role.value == 'student') {
      universityNumber.value = data['university_number'] ?? "";
      category.value = data['category']?['category'] ?? "";
      completedCases.value = data['count_cases_finished'] ?? 0;
      inProgressCases.value = data['count_cases_in_process'] ?? 0;
      isVerified.value = data['is_verified'] ?? false;
      await localStorage.saveIsVerified(isVerified.value);
    }
    if (role.value == 'patient') {
      age.value = data['age']?.toString() ?? "";
      gender.value = data['gender'] ?? "";
    }

    await localStorage.saveAllFromJson(Map<String, dynamic>.from(data));
  }

  Future<void> refreshProfileData() async {
    await fetchProfileData();
  }

  // رفع صورة البروفايل
  Future<void> uploadProfilePicture(File image) async {
    statusRequest.value = StatusRequest.loading;
    update();
    try {
      final result = await remote.uploadProfilePicture(image);
      switch (result) {
        case ApiSuccess(data: final body):
          statusRequest.value = StatusRequest.success;
          profilePicture.value =
              ServerConfig.fixUrl(body['data']?['profile_photo']?['url']) ?? "";
          await localStorage.saveProfilePicture(profilePicture.value);
          Get.snackbar('نجاح', 'تم تحديث الصورة');
        case ApiFailure(:final status, :final message):
          statusRequest.value = status;
          Get.snackbar('خطأ', message ?? 'فشل تحميل الصورة');
      }
    } catch (_) {
      statusRequest.value = StatusRequest.serverFailure;
      Get.snackbar('خطأ', 'فشل تحميل الصورة');
    }
    update();
  }

  void toEditProfile() {
    Get.toNamed(AppRoute.unifiedEditProfile);
  }

  void toShowProfile() {
    Get.toNamed(AppRoute.unifiedProfileScreen);
  }

  void toChangePassword() {
    Get.toNamed(AppRoute.changePassword);
  }

  void toPrivacyPolicy() {
    Get.toNamed(AppRoute.privacyPolicy);
  }

  void toContactSupport() {
    Get.toNamed(AppRoute.contactSupport);
  }

  void toVerifypage() {
    VerificationGate.instance.openVerifyFlow();
  }

  Future<void> uploadVerifyDocument() async {
    File? pickedImage = await uploadPicture();
    if (document != pickedImage) update();
    if (pickedImage != null) {
      document = pickedImage;
      update();
    }
    update();
  }

  Future<void> verifyDocument() async {
    if (document == null) {
      Get.snackbar("خطأ", "الرجاء تحميل صورة البطاقة الجامعية");
      return;
    }
    Get.dialog(
      SubmitDialog(
        title: "تأكيد",
        question: "هل أنت متأكد من رغبتك في تقديم طلب التوثيق؟ ",
        onTapSubmit: () async {
           final result = await remote.sendVerifyDocument(document!);
          switch (result) {
            case ApiSuccess():
              document = null;
              VerificationGate.instance.markPending();
              Get.snackbar("تم", "تم إرسال الطلب، بانتظار موافقة الأدمن");
            case ApiFailure(:final message):
              Get.snackbar("خطأ", message ?? "تعذر تقديم طلب التوثيق");
              VerificationGate.instance.refreshStatus();
          }
          await Future.delayed(const Duration(seconds: 1));
          Get.close(1);
        },
      ),
    );
  }

  void confirmLogOut() {
    Get.dialog(
      SubmitDialog(
        title: "تسجيل الخروج",
        question: "هل أنت متأكد من رغبتك بتسجيل الخروج؟",

        onTapSubmit: () async {
          await SessionService.logout();
        },
      ),
    );
  }

  String getRoleTitle() {
    switch (role.value) {
      case 'student':
        return 'طالب';
      case 'patient':
        return 'مريض';
      default:
        return role.value;
    }
  }

  Future<void> updateProfileData(Map<String, dynamic> updatedData) async {
    statusRequest.value = StatusRequest.loading;
    update();
    try {
      final result = await remote.updateProfile(updatedData);
      switch (result) {
        case ApiSuccess(data: final body) when body['data'] != null:
          statusRequest.value = StatusRequest.success;
          final data = body['data'];
          fullName.value =
              "${data['first_name'] ?? ''} ${data['father_name'] ?? ''} ${data['last_name'] ?? ''}";
          phoneNumber.value = data['phone_number'] ?? '';
          bio.value = data['bio'] ?? '';
          if (role.value == 'student') {
            universityNumber.value = data['university_number'] ?? '';
            category.value = data['category']?['category'] ?? '';
          }
          if (role.value == 'patient') {
            age.value = data['age']?.toString() ?? '';
            gender.value = data['gender'] ?? '';
          }
          await localStorage.saveFirstName(data['first_name']);
          await localStorage.saveFatherName(data['father_name']);
          await localStorage.saveLastName(data['last_name']);
          await localStorage.savePhoneNumber(phoneNumber.value);
          await localStorage.saveBio(bio.value);
          if (role.value == 'student') {
            await localStorage.saveUniversityNumber(universityNumber.value);
          }
          if (role.value == 'patient') {
            await localStorage.saveAge(age.value);
            await localStorage.saveGender(gender.value);
          }
          await localStorage.saveProfilePicture(profilePicture.value);
          Get.back();
          Get.snackbar('نجاح', 'تم تحديث الملف الشخصي بنجاح');
        case ApiSuccess():
          statusRequest.value = StatusRequest.failure;
          Get.snackbar('خطأ', 'فشل التحديث');
        case ApiFailure(:final status, :final message):
          statusRequest.value = status;
          Get.snackbar('خطأ', message ?? 'فشل التحديث');
      }
    } catch (_) {
      statusRequest.value = StatusRequest.serverFailure;
      Get.snackbar('خطأ', 'فشل التحديث');
    }
    update();
  }
}
