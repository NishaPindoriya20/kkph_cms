import 'package:complain_management/cubit/user_details_cubit.dart';
import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:complain_management/widgets/custom_image_widget.dart';
import 'package:complain_management/widgets/custom_textfield.dart';
import 'package:complain_management/constants/app_images.dart';
import 'package:complain_management/cubit/signIn_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
  static Route<dynamic>? route(RouteSettings settings) {
    return CupertinoPageRoute(builder: (_) => const LoginScreen());
  }
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: MultiBlocListener(
        listeners: [
          BlocListener<SignInCubit, SignInState>(
            listener: (context, state) {
              if (state is SignInSuccess) {
                Navigator.pushReplacementNamed(context, Routes.bottomNavScreen);
              }
              if (state is SignInFailure) {
                UiUtils.showCustomSnackBar(
                  context: context,
                  backgroundColor: Colors.red,
                  errorMessage: state.errorMessage,
                );
              }
            },
          ),
        ],
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.sp(context)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo placeholder
                  CustomImageWidget(
                    imagePath: AppImages.applogoImage,
                    width: 110.sp(context),
                    height: 110.sp(context),
                    borderRadius: 28,
                  ),
                  SizedBox(height: 20.sp(context)),
                  Text(
                    context.tr('complainManagementLbl'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 26.sp(context),
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 8.sp(context)),
                  Text(
                    context.tr('signInToContinueYourWorkLbl'),
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      fontSize: 14.sp(context),
                    ),
                  ),
                  SizedBox(height: 36.sp(context)),
                  // Glass Card
                  Container(
                    padding: EdgeInsets.all(24.sp(context)),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(24.sp(context)),
                      border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Employee ID
                        CustomTextField(
                          fillColor: theme.colorScheme.surface,
                          textColor: theme.colorScheme.onSurface,
                          hintText: context.tr('emailLbl'),
                          borderType: CustomTextFormFieldBorder.outline,
                          hintColor: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.sp(context)),
                            borderSide: BorderSide(
                              color: theme.colorScheme.surfaceDim.withValues(alpha: 0.3),
                            ),
                          ),
                          borderColor: theme.colorScheme.primary.withValues(alpha: 0.15),
                          prefixIcon: Icon(
                            CupertinoIcons.mail,
                            color: theme.colorScheme.primary,
                            size: 22,
                          ),
                          controller: usernameController,
                        ),

                        SizedBox(height: 16.sp(context)),

                        // Password
                        CustomTextField(
                          fillColor: theme.colorScheme.surface,
                          borderType: CustomTextFormFieldBorder.outline,
                          textColor: theme.colorScheme.onSurface,
                          hintText: context.tr('passwordLbl'),
                          obscureColor: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                          borderColor: theme.colorScheme.primary.withValues(alpha: 0.15),
                          hintColor: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                          prefixIcon: Icon(
                            CupertinoIcons.lock,
                            color: theme.colorScheme.primary,
                            size: 22,
                          ),
                          controller: passwordController,
                          isPassword: true,
                        ),
                        SizedBox(height: 24.sp(context)),

                        BlocBuilder<SignInCubit, SignInState>(
                          builder: (context, signInState) {
                            return BlocBuilder<UserDetailsCubit, UserDetailsState>(
                              builder: (context, userDetailsState) {
                                return CustomButtonWidget(
                                  height: 45,
                                  width: context.width,
                                  isLoading: signInState is SignInProgress || userDetailsState is UserDetailsFetchProgress,
                                  onTap: () {
                                    context.read<SignInCubit>().signInUser(email: usernameController.text, password: passwordController.text);
                                  },
                                  text: context.tr('signInLbl'),
                                  butttonColor: theme.colorScheme.primary,
                                  borderRadius: 14,
                                  textColor: theme.colorScheme.onPrimary,
                                  fontSize: 16,
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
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
