import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/requests_controllers/fill_request_controller.dart';
import '../../../models/requests_models/target_student_model.dart';
import '../../../utils/app_constants/app_shapes.dart';
import '../../../utils/app_constants/colors_constant.dart';
import '../app_button.dart';
import 'submit_dialog.dart';

class TargetStudentDialog extends StatefulWidget {
  const TargetStudentDialog({super.key});

  @override
  State<TargetStudentDialog> createState() => _TargetStudentDialogState();
}

class _TargetStudentDialogState extends State<TargetStudentDialog> {
  final FillRequestControllerImp controller =
      Get.find<FillRequestControllerImp>();
  final TextEditingController numberController = TextEditingController();
  bool loading = false;
  TargetStudent? found;

  @override
  void dispose() {
    numberController.dispose();
    super.dispose();
  }

  Future<void> search() async {
    final number = numberController.text.trim();
    if (number.isEmpty) {
      Get.snackbar('تنبيه', 'أدخل الرقم الجامعي للطالب');
      return;
    }
    setState(() {
      loading = true;
      found = null;
    });
    final student = await controller.lookupStudent(number);
    if (!mounted) return;
    setState(() {
      loading = false;
      found = student;
    });
  }

  void confirm() {
    controller.setTargetStudent(found);
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return SubmitDialog(
      title: 'اختيار طالب محدد',
      question: 'أدخل الرقم الجامعي للطالب الذي ترغب أن يستلم حالتك',
      withButton: false,
      children: [
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: numberController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            onChanged: (_) {
              if (found != null) setState(() => found = null);
            },
            decoration: InputDecoration(
              hintText: 'الرقم الجامعي',
              filled: true,
              fillColor: AppColors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              border: OutlineInputBorder(
                borderRadius: AppShapes.borderRadius,
                borderSide: BorderSide(color: AppColors.primary),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (loading)
          const CircularProgressIndicator()
        else if (found != null) ...[
          Text(
            'الطالب: ${found!.name}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'هل هذا هو الطالب المقصود؟',
            style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            AppButton(
              body: 'إلغاء',
              paddingHorizontal: 14,
              paddingVertical: 5,
              onTap: () => Get.back(),
            ),
            AppButton(
              body: found == null ? 'بحث' : 'تأكيد',
              paddingHorizontal: 14,
              paddingVertical: 5,
              onTap: found == null ? search : confirm,
            ),
          ],
        ),
      ],
    );
  }
}