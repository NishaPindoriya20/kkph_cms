import 'package:complain_management/constants/app_images.dart';
import 'package:complain_management/constants/constant.dart';
import 'package:complain_management/cubit/chnage_password_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:complain_management/utils/validator.dart';
import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:complain_management/widgets/custom_image_widget.dart';
import 'package:complain_management/widgets/custom_textfield.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();

  static Route<dynamic>? route(RouteSettings settings) {
    return CupertinoPageRoute(
      builder: (_) => BlocProvider(
        create: (context) => ChangePasswordCubit(),
        child: const ChangePasswordScreen(),
      ),
    );
  }
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  final FocusNode _oldPasswordFocusNode = FocusNode();
  final FocusNode _newPasswordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        if (context.read<ChangePasswordCubit>().state is! ChangePasswordFetchProgress) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('changePasswordLbl')),
        ),
        body: Padding(
          padding: EdgeInsets.all(context.sp(screenPadding)),
          child: Form(
            key: _formKey,
            child: Padding(
              padding: EdgeInsetsGeometry.only(bottom: MediaQuery.of(context).padding.bottom),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: MediaQuery.of(context).viewInsets,
                      child: Column(
                        children: [
                          SizedBox(height: context.height * 0.02),
                          CustomImageWidget(
                            imagePath: AppImages.changePasswordImage,
                            height: context.height * 0.25,
                          ),
                          SizedBox(height: context.height * 0.02),

                          CustomTextField(
                            focusNode: _oldPasswordFocusNode,
                            nextFocus: _newPasswordFocusNode,
                            controller: _oldPasswordController,
                            textInputAction: TextInputAction.next,
                            validator: (value) => Validator.isTextFieldEmpty(value: value, context: context),
                            isPassword: true,
                            hintText: context.tr('enterOldPasswordLbl'),
                            hintStyle: TextStyle(
                              fontSize: 18.sp(context),
                            ),
                            fillColor: Theme.of(context).colorScheme.surface,
                            borderType: CustomTextFormFieldBorder.outline,
                            borderRadius: context.sp(12),
                            textColor: theme.colorScheme.onSurface,
                            obscureColor: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                          SizedBox(height: 20.sp(context)),
                          CustomTextField(
                            isPassword: true,
                            textInputAction: TextInputAction.next,
                            focusNode: _newPasswordFocusNode,
                            nextFocus: _confirmPasswordFocusNode,
                            controller: _newPasswordController,
                            validator: (value) => Validator.isTextFieldEmpty(value: value, context: context),
                            hintText: context.tr('enterNewPasswordLbl'),
                            textColor: theme.colorScheme.onSurface,
                            hintStyle: TextStyle(
                              fontSize: 18.sp(context),
                            ),
                            fillColor: Theme.of(context).colorScheme.surface,
                            borderType: CustomTextFormFieldBorder.outline,
                            borderRadius: context.sp(12),
                            obscureColor: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                          SizedBox(height: 20.sp(context)),
                          CustomTextField(
                            isPassword: true,
                            textInputAction: TextInputAction.next,
                            focusNode: _confirmPasswordFocusNode,
                            textColor: theme.colorScheme.onSurface,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return context.trRead('pleaseEnterConfirmPasswordLbl');
                              }
                              if (value != _newPasswordController.text) {
                                return context.trRead('passwordsDoNotMatchLbl');
                              }
                              return null;
                            },
                            controller: _confirmPasswordController,
                            hintText: context.tr('enterConfirmPasswordLbl'),
                            hintStyle: TextStyle(
                              fontSize: 18.sp(context),
                            ),
                            fillColor: Theme.of(context).colorScheme.surface,
                            borderType: CustomTextFormFieldBorder.outline,
                            borderRadius: context.sp(12),
                            obscureColor: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ],
                      ),
                    ),
                  ),

                  BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
                    listener: (context, state) {
                      if (state is ChangePasswordFetchSuccess) {
                        UiUtils.showCustomSnackBar(context: context, errorMessage: context.trRead('passwordChangedSuccessfully'));
                        Navigator.of(context).pop();
                      }
                      if (state is ChangePasswordFetchFailure) {
                        UiUtils.showCustomSnackBar(context: context, backgroundColor: Colors.red, errorMessage: state.errorMessage);
                      }
                    },
                    builder: (context, state) {
                      return CustomButtonWidget(
                        isLoading: state is ChangePasswordFetchProgress,
                        height: 40,
                        width: context.width,
                        onTap: () {
                          if (_formKey.currentState?.validate() ?? false) {
                            context.read<ChangePasswordCubit>().changePassword(
                              oldPassword: _oldPasswordController.text.trim(),
                              newPassword: _newPasswordController.text.trim(),
                              newConfirmPassword: _confirmPasswordController.text.trim(),
                            );
                          }
                        },
                        text: context.tr('changePasswordLbl'),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
