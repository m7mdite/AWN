import 'package:get/get.dart';

import '../../api_link.dart';
import '../../models/public_models/category_request_model.dart';
import '../../services/functions/show_snack.dart';
import '../../services/remote/crud.dart';

/// طلب تغيير فئة الطالب (الإدارة توافق أو ترفض).
class CategoryRequestController extends GetxController {
  final Crud _crud = Get.find<Crud>();

  CategoryChangeState? state;
  List<CategoryOption> options = [];
  bool loading = false;
  bool saving = false;

  String get _base => '${ApiLink.baseApi}/users';

  @override
  void onInit() {
    load();
    super.onInit();
  }

  Future<void> load() async {
    loading = true;
    update();
    final result = await _crud.getData('$_base/category-request');
    switch (result) {
      case ApiSuccess(data: final body):
        final d = body['data'];
        if (d is Map) state = CategoryChangeState.fromJson(Map<String, dynamic>.from(d));
      case ApiFailure():
        break;
    }
    loading = false;
    update();
  }

  Future<void> loadOptions() async {
    if (options.isNotEmpty) return;
    final result = await _crud.getData('$_base/categories');
    switch (result) {
      case ApiSuccess(data: final body):
        final raw = body['data'];
        if (raw is List) {
          options = raw
              .whereType<Map>()
              .map((e) => CategoryOption(e['_id']?.toString() ?? '', e['category']?.toString() ?? ''))
              .where((o) => o.id.isNotEmpty)
              .toList();
        }
      case ApiFailure(:final message):
        showsnack(title: 'خطأ', message: message ?? 'تعذر تحميل الفئات');
    }
    update();
  }

  Future<bool> submit(String categoryId, String reason) async {
    saving = true;
    update();
    final result = await _crud.postData('$_base/category-request', {
      'category_id': categoryId,
      if (reason.isNotEmpty) 'reason': reason,
    });
    var ok = false;
    switch (result) {
      case ApiSuccess(data: final body):
        showsnack(title: 'تم', message: body['message']?.toString() ?? 'تم إرسال طلبك');
        ok = true;
      case ApiFailure(:final message):
        showsnack(title: 'تعذر الإرسال', message: message ?? 'حدث خطأ');
    }
    saving = false;
    update();
    if (ok) await load();
    return ok;
  }

  Future<void> cancel() async {
    saving = true;
    update();
    final result = await _crud.postData('$_base/category-request/cancel', {});
    switch (result) {
      case ApiSuccess(data: final body):
        showsnack(title: 'تم', message: body['message']?.toString() ?? 'تم إلغاء الطلب');
      case ApiFailure(:final message):
        showsnack(title: 'خطأ', message: message ?? 'تعذر إلغاء الطلب');
    }
    saving = false;
    update();
    await load();
  }
}
