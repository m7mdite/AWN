import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mytooth/utils/app_constants/app_shapes.dart';
import 'package:mytooth/views/widgets/dialog/submit_dialog.dart';

import '../../controllers/public_controllers/category_request_controller.dart';
import '../../controllers/public_controllers/unified_setting_controller.dart';
import '../../models/public_models/category_request_model.dart';
import '../../utils/app_constants/colors_constant.dart';

class CategoryChangeButton extends StatefulWidget {
  const CategoryChangeButton({super.key});

  @override
  State<CategoryChangeButton> createState() => _CategoryChangeButtonState();
}

class _CategoryChangeButtonState extends State<CategoryChangeButton> {
  bool get _isStudent {
    if (!Get.isRegistered<UnifiedSettingController>()) return false;
    return Get.find<UnifiedSettingController>().role.value == 'student';
  }

  @override
  void initState() {
    super.initState();
    if (_isStudent && !Get.isRegistered<CategoryRequestController>()) {
      Get.put(CategoryRequestController());
    } else if (_isStudent) {
      Get.find<CategoryRequestController>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isStudent) return const SizedBox.shrink();

    return GetBuilder<CategoryRequestController>(
      builder: (c) {
        final s = c.state;
        if (s == null) {
          return c.loading
              ? const Padding(
                  padding: EdgeInsets.all(8),
                  child: Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))),
                )
              : const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: s.isPending ? _pending(c, s) : _action(c, s),
        );
      },
    );
  }

  Widget _pending(CategoryRequestController c, CategoryChangeState s) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: AppShapes.borderRadius,
        border: Border.all(color: AppColors.warning),
      ),
      child: Row(
        children: [
          Icon(Icons.hourglass_top, size: 20, color: AppColors.warning.shade700),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'طلبك قيد المراجعة',
                  style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                if (s.toName != null)
                  Text(
                    'الفئة المطلوبة: ${s.toName!.replaceAll('_', ' ')}',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: c.saving ? null : () => c.cancel(),
            child: const Text('إلغاء الطلب'),
          ),
        ],
      ),
    );
  }

  Widget _action(CategoryRequestController c, CategoryChangeState s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(shape: ContinuousRectangleBorder(borderRadius: AppShapes.borderRadius)),
          onPressed: c.saving ? null : () => _openDialog(c, s),
          icon: const Icon(Icons.swap_horiz, size: 18),
          label: const Text('طلب تغيير الفئة'),
        ),
        if (s.isRejected)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'رُفض طلبك الأخير${(s.adminNote != null && s.adminNote!.isNotEmpty) ? ': ${s.adminNote}' : ''}',
              style: TextStyle(fontSize: 12, color: AppColors.error),
            ),
          ),
      ],
    );
  }

  Future<void> _openDialog(CategoryRequestController c, CategoryChangeState s) async {
    await c.loadOptions();
    final options = c.options.where((o) => o.name != s.currentCategory).toList();
    if (options.isEmpty) {
      Get.snackbar('تنبيه', 'لا توجد فئات أخرى متاحة');
      return;
    }

    String? selected;
    final reason = TextEditingController();

    final ok = await Get.dialog<bool>(
      StatefulBuilder(
        builder: (ctx, setState) => SubmitDialog(
          title:  'طلب تغيير الفئة',
          onTapCansel: () => Get.back(result: false),
          onTapSubmit: selected == null ? null : () => Get.back(result: true),
         
          children:[ SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'فئتك الحالية: ${s.currentCategory?.replaceAll('_', ' ') ?? 'غير محددة'}',
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selected,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'الفئة المطلوبة', border: OutlineInputBorder()),
                  items: [
                    for (final o in options) DropdownMenuItem(value: o.id, child: Text(o.label)),
                  ],
                  onChanged: (v) => setState(() => selected = v),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: reason,
                  maxLines: 2,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    labelText: 'سبب الطلب (اختياري)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'يتم تغيير الفئة بعد موافقة الإدارة، ولا يمكن الطلب وعندك حالات قيد المعالجة.',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),],
        ),
      ),
    );

    if (ok == true && selected != null) {
      await c.submit(selected!, reason.text.trim());
    }
  }
}
