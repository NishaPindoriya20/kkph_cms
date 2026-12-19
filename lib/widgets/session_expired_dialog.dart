import 'package:complain_management/app/app.dart';
import 'package:complain_management/cubit/signIn_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void showSessionExpiredDialog() {
  final context = navigatorKey.currentContext;
  if (context == null) {
    return;
  }

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(
          context.tr('sessionExpiredLbl'),
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: context.sp(18), fontWeight: FontWeight.w400),
        ),
        content: Text(
          context.tr('yoursessionHasEndedPleaseLogInAgaiLbl'),
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        actions: [
          CustomButtonWidget(
            height: 40,
            width: context.width * 0.2,
            borderRadius: 16,
            onTap: () {
              context.read<SignInCubit>().logout();

              Navigator.of(context).pushNamedAndRemoveUntil(Routes.loginScreen, (route) => false);
            },
            text: context.tr('okLbl'),
          ),
        ],
      ),
    ),
  );
}
