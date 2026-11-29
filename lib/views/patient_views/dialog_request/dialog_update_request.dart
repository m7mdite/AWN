import 'package:flutter/material.dart';
import '../../widgets/requests/request_form_screen.dart';
import '../../widgets/app_button.dart';

class DialogUpdateRequest extends StatelessWidget {
  final void Function()? update;
  final void Function()? cancel;
  const DialogUpdateRequest({super.key, this.update, this.cancel});

  @override
  Widget build(BuildContext context) {
    return RequestFormScreen(
      bottomNavigationBar: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        mainAxisSize: MainAxisSize.min,
        children: [
          
          AppButton(body: "تعديل", onTap: (){update!();},paddingHorizontal: 20,paddingVertical: 5,),
          AppButton(
            body: "إلغاء",
            onTap: (){
              cancel!();
            },
            paddingHorizontal: 20,
            paddingVertical: 5,
          ),
        ],
      ),
    );
  }
}
