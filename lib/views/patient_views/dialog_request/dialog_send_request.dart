import 'package:flutter/material.dart';
import '../../widgets/requests/request_form_screen.dart';
import '../../widgets/app_button.dart';

class DialogSendRequest extends StatelessWidget {
  final void Function()? send;
  final void Function()? cancel;
  const DialogSendRequest({super.key, this.send, this.cancel});

  @override
  Widget build(BuildContext context) {
        return RequestFormScreen(
      allowTargetStudent: true,
      bottomNavigationBar: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        mainAxisSize: MainAxisSize.min,
        children: [
          
          AppButton(body: "إرسال", onTap: (){send!();},paddingHorizontal: 20,paddingVertical: 5,),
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
