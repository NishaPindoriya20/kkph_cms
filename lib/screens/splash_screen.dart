import 'package:complain_management/constants/app_images.dart';
import 'package:complain_management/cubit/public_config_cubit.dart';
import 'package:complain_management/cubit/signIn_cubit.dart';

import 'package:complain_management/localization/app_localization.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:complain_management/widgets/custom_error_widget.dart';
import 'package:complain_management/widgets/custom_image_widget.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
  static Route<dynamic>? route(RouteSettings settings) {
    return CupertinoPageRoute(builder: (_) => const SplashScreen());
  }
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    initialize();
  }

  Future<void> initialize() async {
    try {
      await context.read<PublicConfigCubit>().fetchPublicConfigDetails();
    } catch (e) {
      debugPrint('SPLASH ERROR: $e');
    }
  }

  Future<void> nextScreen() async {
    // Maintenance
    if (context.read<PublicConfigCubit>().isAppUnderMaintenance()) {
      Navigator.of(context).pushReplacementNamed(Routes.appUnderMaintenanceScreen);
      return;
    }

    //  Force update
    if (context.read<PublicConfigCubit>().isForceUpdateAvailable()) {
      final forceUpdate = await UiUtils.forceUpdate(context.read<PublicConfigCubit>().getAppVersion());

      if (!mounted) return;

      if (forceUpdate) {
        Navigator.of(context).pushReplacementNamed(
          Routes.updateAppScreen,
        );
        return;
      }
    }

    // sceren navigation
    final authState = context.read<SignInCubit>().state;
    final localizationState = context.read<AppLocalizationCubit>().state;

    if (authState is SignInSuccess) {
      Navigator.of(context).pushReplacementNamed(
        Routes.bottomNavScreen,
      );
    } else if (!localizationState.isLanguageSelected) {
      Navigator.of(context).pushReplacementNamed(
        Routes.initialLanguageSelectionScreen,
      );
    } else {
      Navigator.of(context).pushReplacementNamed(
        Routes.loginScreen,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<PublicConfigCubit, PublicConfigState>(
        listener: (context, state) {
          if (state is PublicConfigFetchSuccess) {
            nextScreen();
          }
        },
        builder: (context, configState) {
          if (configState is PublicConfigFetchFailure) {
            return CustomErrorWidget(
              errorMessage: configState.errorMessage,
              onRetry: initialize,
            );
          }
          return Center(
            child: CustomImageWidget(
              imagePath: AppImages.applogoImage,
              height: context.height * 0.3,
            ),
          );
        },
      ),
    );
  }
}
