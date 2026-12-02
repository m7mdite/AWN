import 'package:get/get.dart';

import '../../api_link.dart';
import '../../app_route.dart';
import '../../services/functions/show_snack.dart';
import '../../services/remote/crud.dart';
import '../../utils/date_format_ar.dart';
import '../../views/widgets/dialog/submit_dialog.dart';
import '../public_controllers/unified_setting_controller.dart';

class VerificationGate extends GetxController {
  static VerificationGate get instance => Get.isRegistered<VerificationGate>()
      ? Get.find<VerificationGate>()
      : Get.put(VerificationGate(), permanent: true);

  static String? _shownFor;

  final Crud _crud = Get.find<Crud>();

  bool verified = false;
  bool pending = false;
  DateTime? requestedAt;

  UnifiedSettingController get _settings => Get.isRegistered<UnifiedSettingController>()
      ? Get.find<UnifiedSettingController>()
      : Get.put(UnifiedSettingController());

  Future<bool> refreshStatus() async {
    final result = await _crud.getData('${ApiLink.verify}-status');
    switch (result) {
      case ApiSuccess(data: final body):
        final d = body['data'];
        if (d is Map) {
          verified = d['is_verified'] == true;
          pending = d['pending'] == true;
          requestedAt = parseServerDate(d['requested_at']?.toString());
          _settings.isVerified.value = verified;
          update();
          return true;
        }
        return false;
      case ApiFailure():
        return false;
    }
  }

  void markPending() {
    pending = true;
    requestedAt = DateTime.now();
    update();
  }

  Future<void> checkOnHome() async {
    for (var i = 0; i < 10 && _settings.role.value.isEmpty; i++) {
      await Future.delayed(const Duration(milliseconds: 200));
    }
    if (_settings.role.value != 'student') return;

    final ok = await refreshStatus();
    if (!ok || verified) return;

    final key = '${_settings.fullName.value}|${_settings.universityNumber.value}';
    if (_shownFor == key) return;
    _shownFor = key;

    pending ? showPendingDialog() : _showReminderDialog();
  }

  Future<void> openVerifyFlow() async {
    await refreshStatus();
    if (verified) {
      showsnack(title: 'تنبيه', message: 'حسابك موثّق بالفعل');
      return;
    }
    if (pending) {
      showPendingDialog();
      return;
    }
    Get.toNamed(AppRoute.viewVerify);
  }

  void _showReminderDialog() {
    Get.dialog(
      SubmitDialog(
        title: 'توثيق الحساب',
        question: 'حسابك غير موثّق بعد. وثّق حسابك برفع صورة بطاقتك الجامعية لتتمكن من استخدام كل الخدمات.',
        agreeBottontitle: 'توثيق الآن',
        cancelBottonTitle: 'لاحقاً',
        onTapSubmit: () => Get.toNamed(AppRoute.viewVerify),
      ),
    );
  }

  void showPendingDialog() {
    final when = requestedAt;
    Get.dialog(
      SubmitDialog(
        title: 'طلب التوثيق قيد المراجعة',
        question: 'تم إرسال الطلب بانتظار الموافقة من قبل الأدمن.'
            '${when != null ? '\nتاريخ الإرسال: ${formatDateAr(when)}' : ''}'
            '\nإذا تأخر الرد يمكنك التواصل مع الدعم.',
        agreeBottontitle: 'التواصل مع الدعم',
        cancelBottonTitle: 'إغلاق',
        onTapSubmit: () => Get.toNamed(AppRoute.contactSupport),
      ),
    );
  }
}
