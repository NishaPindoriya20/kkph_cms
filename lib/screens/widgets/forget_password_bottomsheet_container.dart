import 'package:complain_management/constants/constant.dart';
import 'package:complain_management/cubit/forget_password_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:complain_management/utils/validator.dart';
import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:complain_management/widgets/custom_textfield.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ForgetPasswordBottomSheetContainer extends StatefulWidget {
  const ForgetPasswordBottomSheetContainer({super.key});

  @override
  State<ForgetPasswordBottomSheetContainer> createState() => _ForgetPasswordBottomSheetContainerState();
}

class _ForgetPasswordBottomSheetContainerState extends State<ForgetPasswordBottomSheetContainer> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<CustomTextFieldState> textFieldKey = GlobalKey<CustomTextFieldState>();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
      listener: (context, state) {
        if (state is ForgotPasswordFetchSuccess) {
          Navigator.of(context).pop();

          UiUtils.showCustomSnackBar(context: context, errorMessage: "${context.trRead('resetPasswordLinkSentOnLbl')} ${_emailController.text.trim()}");
        }
        if (state is ForgotPasswordFetchFailure) {
          UiUtils.showCustomSnackBar(context: context, errorMessage: state.errorMessage);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.sp(context))),
        ),
        width: double.infinity,
        child: SingleChildScrollView(
          padding: EdgeInsets.zero,
          physics: const ClampingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.all(context.sp(screenPadding)),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(2.sp(context)), color: Theme.of(context).colorScheme.onSurface),
                      height: 5.sp(context),
                      width: 60.sp(context),
                    ),
                  ),
                  SizedBox(height: 20.sp(context)),
                  Text(
                    context.tr('forgotPasswordLbl'),
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  ),
                  SizedBox(height: 10.sp(context)),
                  CustomTextField(
                    borderColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                    controller: _emailController,
                    hintText: context.tr('enterEmailLbl'),
                    hintStyle: TextStyle(fontSize: 19.sp(context)),
                    fillColor: Theme.of(context).colorScheme.surface,
                    borderType: CustomTextFormFieldBorder.outline,
                    borderRadius: context.sp(12),
                    validator: (value) {
                      return Validator.isValidEmail(email: value ?? '', context: context);
                    },
                  ),
                  SizedBox(height: 20.sp(context)),
                  BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
                    builder: (context, state) {
                      return CustomButtonWidget(
                        width: context.width,
                        isLoading: state is ForgotPasswordFetchProgress,
                        height: 50.sp(context),

                        onTap: () {
                          if (!_formKey.currentState!.validate()) {
                            textFieldKey.currentState?.shake();
                            return;
                          }
                          _formKey.currentState!.save();
                          print('email id: ${_emailController.text.trim()}');
                          context.read<ForgotPasswordCubit>().forgotPassword(email: _emailController.text.trim());
                        },
                        text: context.tr('sendResetPasswordLinkLbl'),
                      );
                    },
                  ),
                  SizedBox(height: 20.sp(context)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
