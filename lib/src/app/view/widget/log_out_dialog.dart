import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flx_core_flutter/flx_core_flutter.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

Future<bool?> showDialogLogout({
  required BuildContext context,
}) async {
  return showDialog<bool?>(
    context: context,
    builder: (context) {
      return PointerInterceptor(
        child: CardForm(
          popup: true,
          title: 'logout'.tr(),
          icon: Icons.warning_amber_rounded,
          actions: [
            Button.action(
              isSecondary: true,
              action: DataAction.cancel,
              onPressed: () => Navigator.pop(context),
              permission: null,
            ),
            const SizedBox(width: 10),
            Button.action(
              permission: null,
              action: DataAction.logout,
              onPressed: () {
                Navigator.pop(context, true);
              },
            ),
          ],
          child: Text('confirm_logout'.tr()),
        ),
      );
    },
  );
}
