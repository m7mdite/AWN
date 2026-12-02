import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/requests_models/treatment_model.dart';
import '../../models/requests_models/target_student_model.dart';
import '../../services/remote/api_result.dart';
import '../../views/widgets/app_button.dart';
import '../../views/widgets/dialog/case_type_prediction_dialog.dart';
import '../../views/widgets/dialog/prediction_result_dialog.dart';
import '../../views/widgets/dialog/submit_dialog.dart';

import '../../models/requests_models/case_type_prediction_result_model.dart';
import '../../models/requests_models/prediction_result_model.dart';
import '../../models/requests_models/treatment_request_model.dart';
import '../../services/functions/upload_picture.dart';
import '../../services/remote/public_remotes/request_remote.dart';
import '../../utils/app_constants/colors_constant.dart';
import '../../utils/app_constants/status_request.dart';
import '../../views/widgets/requests/request_form_screen.dart';

abstract class FillRequestController extends GetxController {
  void canselSendRequest();
  dynamic sendRequest();
  void updateRequest(String id);
}

class FillRequestControllerImp extends FillRequestController {
  bool chronicDiseases = false;
  bool medicines = false;
  bool? previousTreatment;
  RxInt selectedPainSeverity = 0.obs;
  final ValueNotifier<String?> ageNotifier = ValueNotifier(null);
  File? image;
  TargetStudent? targetStudent;

  Widget? bottomNavigationBar;
  late TreatmentRequestModel treatmentRequestModel;
  final GlobalKey<FormState> formState = GlobalKey<FormState>();
  late StatusRequest statusRequest;
  final RequestRemote requestData = RequestRemote();

  final RxBool isPredicting = false.obs;
  final RxBool isPredictingCaseType = false.obs;

  void showDialog(String status) async {
    status == "send"
        ? bottomNavigationBar = Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              AppButton(
                body: "send",
                paddingHorizontal: 20,
                paddingVertical: 5,
                onTap: () {
                  sendRequest();
                },
              ),
              AppButton(
                body: "cancel",
                paddingHorizontal: 20,
                paddingVertical: 5,
                onTap: () {
                  canselSendRequest();
                },
              ),
            ],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              AppButton(
                body: "update",
                paddingHorizontal: 20,
                paddingVertical: 5,
                onTap: () {
                  // updateRequest();
                },
              ),
              AppButton(
                body: "cancel",
                paddingHorizontal: 20,
                paddingVertical: 5,
                onTap: () {
                  canselSendRequest();
                },
              ),
            ],
          );
    await Get.dialog(RequestFormScreen());
  }

  RxInt currentStep = 0.obs;
  int totalSteps = 12;

  void goToNextStep() {
    if (currentStep.value < totalSteps) {
      currentStep.value++;
    }
  }

  void _showError(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.error,
      colorText: AppColors.white,
      duration: const Duration(seconds: 3),
    );
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'نجاح',
      message,
      backgroundColor: AppColors.success,
      colorText: AppColors.white,
      duration: const Duration(seconds: 3),
    );
  }

  void setTargetStudent(TargetStudent? student) {
    targetStudent = student;
    update();
  }

  Future<TargetStudent?> lookupStudent(String number) async {
    final result = await requestData.lookupStudent(number);
    switch (result) {
      case ApiSuccess(data: final body):
        final data = body['data'];
        if (data is Map) {
          return TargetStudent(
            universityNumber: (data['university_number'] ?? number).toString(),
            name: (data['full_name'] ?? '').toString(),
          );
        }
        return null;
      case ApiFailure(:final message):
        _showError('تعذر البحث', message ?? 'تعذر الوصول إلى الطالب');
        return null;
    }
  }

  Future<bool> _offerPublicRequest(String? reason) async {
    final accepted = Completer<bool>();
    Get.dialog(
      SubmitDialog(
        title: 'تعذر إسناد الحالة للطالب',
        question:
            '${reason ?? 'هذا الطالب غير متاح لاستلام الحالة'}\n\nهل تريد إرسال الحالة كطلب عام ليستلمها أحد الطلاب؟',
        agreeBottontitle: 'إرسال كطلب عام',
        cancelBottonTitle: 'إلغاء',
        onTapSubmit: () => accepted.complete(true),
        onTapCansel: () => accepted.complete(false),
      ),
      barrierDismissible: false,
    );

    if (!await accepted.future) return false;

    targetStudent = null;
    update();
    return sendRequest();
  }

  @override
  Future<bool> sendRequest() async {
    if (!validateForm()) {
      return false;
    }
    final formData = treatmentRequestModel.toJson();
    statusRequest = StatusRequest.loading;

    try {
      formData['allow_portfolio'] =
          treatmentRequestModel.requestion?.allowPortfolio ?? true;
      if (targetStudent != null) {
        formData['target_student_number'] = targetStudent!.universityNumber;
      }
      final result = await requestData.sendRequestData(formData, image);
      switch (result) {
        case ApiSuccess(data: final body):
          statusRequest = StatusRequest.success;
          _showSuccess(body['message']?.toString() ?? 'تم إرسال الطلب بنجاح');
          onClose();
          return true;
        case ApiFailure(:final status, :final message, :final statusCode):
          statusRequest = status;
          if (statusCode == 409 && targetStudent != null) {
            return await _offerPublicRequest(message);
          }
          _showError(
            'خطأ',
            message ?? 'فشل في إرسال الطلب. الرجاء المحاولة مرة أخرى',
          );
          return false;
      }
    } catch (_) {
      statusRequest = StatusRequest.serverFailure;
      _showError('خطأ', 'فشل في إرسال الطلب. الرجاء المحاولة مرة أخرى');
      return false;
    }
  }

  Future<void> predictTreatment() async {
    if (!validateForm()) {
      return;
    }

    isPredicting.value = true;

    try {
      final formData = treatmentRequestModel.toJson();
      final result = await requestData.predictTreatment(formData);
      switch (result) {
        case ApiSuccess(data: final body) when body['data'] != null:
          Get.dialog(
            PredictionResultDialog(
              result: PredictionResult.fromJson(
                Map<String, dynamic>.from(body['data']),
              ),
            ),
          );
        case ApiSuccess():
          _showError(
            'تعذر التنبؤ',
            'حدث خطأ أثناء محاولة التنبؤ بإمكانية العلاج، حاول مرة أخرى',
          );
        case ApiFailure(:final message):
          _showError(
            'تعذر التنبؤ',
            message ??
                'حدث خطأ أثناء محاولة التنبؤ بإمكانية العلاج، حاول مرة أخرى',
          );
      }
    } catch (_) {
      _showError(
        'تعذر التنبؤ',
        'حدث خطأ أثناء محاولة التنبؤ بإمكانية العلاج، حاول مرة أخرى',
      );
    } finally {
      isPredicting.value = false;
    }
  }

  bool _validateForCaseTypePrediction() {
    final r = treatmentRequestModel.requestion;
    if (r == null) {
      Get.snackbar('تنبيه', 'الرجاء تعبئة بيانات الطلب أولاً');
      return false;
    }
    if (r.age == null || r.age!.isEmpty) {
      Get.snackbar('تنبيه', 'الرجاء إدخال العمر أولاً');
      return false;
    }
    if (r.gender != "male" && r.gender != "female" && r.gender != "other") {
      Get.snackbar('تنبيه', 'الرجاء تحديد الجنس أولاً');
      return false;
    }
    if (r.painSeverity == null || r.painSeverity! < 1 || r.painSeverity! > 10) {
      Get.snackbar('تنبيه', 'الرجاء تحديد شدة الألم أولاً');
      return false;
    }
    if (r.painTime == null || r.painTime!.isEmpty) {
      Get.snackbar('تنبيه', 'الرجاء تحديد وقت الألم أولاً');
      return false;
    }
    if (r.toothLocation == null || r.toothLocation!.isEmpty) {
      Get.snackbar('تنبيه', 'الرجاء إدخال موقع/رقم السن أولاً');
      return false;
    }
    return true;
  }

  Future<void> predictCaseType() async {
    if (!_validateForCaseTypePrediction()) {
      return;
    }

    isPredictingCaseType.value = true;

    try {
      final r = treatmentRequestModel.requestion!;
      final data = <String, dynamic>{
        'age': r.age,
        'gender': r.gender,
        'pain_severity': r.painSeverity,
        'pain_time': r.painTime,
        'tooth_location': r.toothLocation,
        'is_pregnant': r.isPregnant ?? false,
        'previous_treatment': r.previousTreatment ?? false,
        'takes_medication': medicines,
        'medication_type': 0,
      };

      final result = await requestData.predictCaseType(data, image);
      switch (result) {
        case ApiSuccess(data: final body) when body['data'] != null:
          Get.dialog(
            CaseTypePredictionDialog(
              result: CaseTypePredictionResult.fromJson(
                Map<String, dynamic>.from(body['data']),
              ),
            ),
          );
        case ApiSuccess():
          _showError(
            'تعذر التنبؤ',
            'حدث خطأ أثناء محاولة التنبؤ بنوع المعالجة، حاول مرة أخرى',
          );
        case ApiFailure(:final message):
          _showError(
            'تعذر التنبؤ',
            message ??
                'حدث خطأ أثناء محاولة التنبؤ بنوع المعالجة، حاول مرة أخرى',
          );
      }
    } catch (_) {
      _showError(
        'تعذر التنبؤ',
        'حدث خطأ أثناء محاولة التنبؤ بنوع المعالجة، حاول مرة أخرى',
      );
    } finally {
      isPredictingCaseType.value = false;
    }
  }

  bool validateForm() {
    final form = formState.currentState;
    if (form == null) {
      Get.snackbar('خطأ', 'نموذج غير صالح');
      return false;
    }

    if (treatmentRequestModel.caseType?.sId == null ||
        treatmentRequestModel.caseType!.sId!.isEmpty) {
      Get.snackbar('تنبيه', 'الرجاء اختيار نوع المعالجة');
      return false;
    }

    if (!form.validate()) {
      Get.snackbar('خطأ', 'الرجاء ملء جميع الحقول المطلوبة بشكل صحيح');
      return false;
    }

    if (treatmentRequestModel.requestion!.painSeverity == null ||
        treatmentRequestModel.requestion!.painSeverity! < 1 ||
        treatmentRequestModel.requestion!.painSeverity! > 10) {
      Get.snackbar('تنبيه', 'الرجاء تحديد شدة الألم');
      return false;
    }

    if (treatmentRequestModel.requestion!.gender != "male" &&
        treatmentRequestModel.requestion!.gender != "female" &&
        treatmentRequestModel.requestion!.gender != "other") {
      Get.snackbar('تحذير', 'الرجاء تحديد الجنس');
      return false;
    }

    if (treatmentRequestModel.requestion!.toothLocation == null ||
        treatmentRequestModel.requestion!.toothLocation!.isEmpty) {
      Get.snackbar('تحذير', 'الرجاء إدخال موقع السن');
      return false;
    }
    if (treatmentRequestModel.requestion!.previousTreatment == null) {
      Get.snackbar('تحذير', "حدد في ما إذا قمت بمعالجة هذا السن من قبل أم لا");
      return false;
    }
    if (treatmentRequestModel.requestion!.painTime == null ||
        treatmentRequestModel.requestion!.painTime!.isEmpty) {
      Get.snackbar('تحذير', 'الرجاء إدخال  وقت الألم');
      return false;
    }
    if (medicines == true &&
        (treatmentRequestModel.requestion!.medicines == null ||
            treatmentRequestModel.requestion!.medicines!.isEmpty)) {
      Get.snackbar(
        'تحذير',
        'الرجاء إدخال الأدوية أو المكملات التي تتناولها أو إختر لا',
      );
      return false;
    }
    if (chronicDiseases == true &&
        (treatmentRequestModel.requestion!.chronicDiseases == null ||
            treatmentRequestModel.requestion!.chronicDiseases!.isEmpty)) {
      Get.snackbar(
        'تحذير',
        'الرجاء إدخال الأمراض المزمنة التي تعاني منها أو إختر لا',
      );
      return false;
    }

    if (treatmentRequestModel.requestion!.age == null ||
        treatmentRequestModel.requestion!.age!.isEmpty) {
      Get.snackbar('تحذير', 'الرجاء إدخال  العمر ');
      return false;
    }

    return true;
  }

  void uploadReguestPicture() async {
    File? pickedImage = await uploadPicture();
    if (image != pickedImage) update();
    if (pickedImage != null) {
      image = pickedImage;
      update();
    }
    update();
  }

  void formatRequest() {
    ageNotifier.value = null;
    selectedPainSeverity.value = 0;
    targetStudent = null;
    treatmentRequestModel = TreatmentRequestModel(
      requestion: Requestion(
        painSeverity: 0,
        painTime: "لا يوجد",
        toothLocation: "",
        chronicDiseases: "",
        medicines: "",
        previousTreatment: false,
      ),
      caseType: CaseType(sId: "", caseType: ""),
    );
    image = null;
    update();
  }

  @override
  void onInit() {
    formatRequest();
    super.onInit();
  }

  @override
  void onClose() {
    formatRequest();
    super.onClose();
  }

  @override
  canselSendRequest() {
    onClose();
    Get.close(1);
  }

  @override
  Future<bool> updateRequest(String id) async {
    if (!validateForm()) {
      return false;
    }
    final formData = treatmentRequestModel.toJson();
    statusRequest = StatusRequest.loading;

    try {
      formData['allow_portfolio'] =
          treatmentRequestModel.requestion?.allowPortfolio ?? true;
      final result = await requestData.updateRequestData(formData, image, id);
      switch (result) {
        case ApiSuccess():
          statusRequest = StatusRequest.success;
          _showSuccess('تم تعديل الطلب بنجاح');
          onClose();
          return true;
        case ApiFailure(:final status, :final message):
          statusRequest = status;
          _showError(
            'خطأ',
            message ?? 'فشل في تعديل الطلب. الرجاء المحاولة مرة أخرى',
          );
          return false;
      }
    } catch (_) {
      statusRequest = StatusRequest.serverFailure;
      _showError('خطأ', 'فشل في تعديل الطلب. الرجاء المحاولة مرة أخرى');
      return false;
    }
  }
}