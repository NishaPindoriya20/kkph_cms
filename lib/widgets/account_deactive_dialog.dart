import 'dart:ui';

import 'package:complain_management/app/app.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:material_ui/material_ui.dart';

void showDeactivatedDialog() {
  final context = navigatorKey.currentContext;

  if (context == null) return;

  showDialog(
    context: context,
    barrierDismissible: false,

    builder: (_) => PopScope(
      canPop: false,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 6,
          sigmaY: 6,
        ),
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          //backgroundColor: Theme.of(context).colorScheme.surface,
          elevation: 10,
          contentPadding: EdgeInsets.all(24.sp(context)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.tr('accountDeactivated'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),

              SizedBox(height: 12.sp(context)),

              Text(
                context.tr('accountDeactivatedMsgLbl'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                  height: 1.5,
                ),
              ),

              SizedBox(height: 24.sp(context)),
              CustomButtonWidget(
                height: 45,
                butttonColor: Colors.red,
                bordercolor: Colors.red,
                width: context.width,
                onTap: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    Routes.loginScreen,
                    (route) => false,
                  );
                },
                text: context.tr('okLbl'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
