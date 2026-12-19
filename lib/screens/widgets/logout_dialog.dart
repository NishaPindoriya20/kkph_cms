import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:complain_management/widgets/custom_image_widget.dart';
import 'package:complain_management/constants/app_images.dart';
import 'package:complain_management/cubit/logout_cubit.dart';
import 'package:complain_management/cubit/signIn_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void showLogoutDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (_) {
      final size = MediaQuery.of(context).size;

      return BlocListener<LogOutCubit, LogOutState>(
        listener: (context, state) {
          if (state is LogOutSuccess) {
            context.read<SignInCubit>().logout();
            Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(Routes.loginScreen, (route) => false);
          }
          if (state is LogOutFailure) {
            UiUtils.showCustomSnackBar(context: context, errorMessage: state.errorMessage);
            Navigator.of(context).pop();
          }
        },
        child: BlocBuilder<LogOutCubit, LogOutState>(
          builder: (context, state) {
            final isLoading = state is LogOutProgress;
            return AlertDialog(
              // backgroundColor: Theme.of(context).colorScheme.surface,
              surfaceTintColor: Colors.transparent,

              alignment: Alignment.center,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

              title: SizedBox(
                width: context.width,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomImageWidget(
                      imagePath: AppImages.logoutIcon,
                      color: Theme.of(context).colorScheme.primary,
                      height: size.width * 0.07,
                      fit: BoxFit.contain,
                    ),

                    SizedBox(height: context.sp(10)),

                    Text(
                      context.tr('logoutLbl'),
                      style: TextStyle(
                        fontSize: 20.sp(context),

                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: context.sp(5)),
                    Text(
                      context.tr('logoutDialogLbl'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.7),
                        fontSize: 16.sp(context),
                      ),

                      textAlign: TextAlign.center,
                      maxLines: 2,
                    ),

                    SizedBox(height: context.sp(20)),

                    Row(
                      children: [
                        Expanded(
                          child: CustomButtonWidget(
                            height: 40,
                            width: context.width,
                            onTap: isLoading
                                ? () {}
                                : () {
                                    Navigator.of(context).pop();
                                  },
                            text: context.tr('cancelLbl'),
                            fontSize: 15,
                          ),
                        ),

                        SizedBox(width: context.sp(10)),

                        Expanded(
                          child: CustomButtonWidget(
                            height: 40,
                            isLoading: isLoading,
                            width: context.width,
                            onTap: isLoading
                                ? () {}
                                : () {
                                    context.read<LogOutCubit>().logOutUser();
                                  },
                            text: context.tr('logoutLbl'),
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    },
  );
}
