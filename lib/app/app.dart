import 'dart:io';

import 'package:complain_management/cubit/get_message_cubit.dart';
import 'package:complain_management/cubit/logout_cubit.dart';
import 'package:complain_management/cubit/public_config_cubit.dart';
import 'package:complain_management/cubit/signIn_cubit.dart';
import 'package:complain_management/cubit/user_details_cubit.dart';
import 'package:complain_management/firebase_options.dart';

import 'package:complain_management/localization/app_localization.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/theme/app_theme.dart';
import 'package:complain_management/theme/theme_cubit.dart';
import 'package:complain_management/utils/notification_services.dart';

import 'package:complain_management/widgets/custom_circular_indicator.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Background message: ${message.notification?.title}');
}

Future<Widget> initializeApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.any<bool>([
    Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).then((_) => true),
    Future.delayed(const Duration(seconds: 3), () => false),
  ]);

  try {
    await NotificationService.init().timeout(
      const Duration(seconds: 4),
      onTimeout: () {
        print(' time out ');
      },
    );
  } catch (e) {
    print('NotificationService error: $e');
  }

  HydratedBloc.storage = await HydratedStorage.build(storageDirectory: HydratedStorageDirectory((await getApplicationDocumentsDirectory()).path));
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  return DevicePreview(
    enabled: false,
    builder: (context) => const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => Themecubit()),
        BlocProvider<AppLocalizationCubit>(create: (_) => AppLocalizationCubit()),
        //BlocProvider(create: (context) => LanguageCubit()),
        BlocProvider(create: (context) => SignInCubit()),
        BlocProvider(create: (context) => LogOutCubit()),
        BlocProvider(create: (context) => UserDetailsCubit()),
        BlocProvider(create: (context) => PublicConfigCubit()),
        BlocProvider(create: (context) => GetMessageCubit()),
      ],
      child: SafeArea(
        top: false,
        bottom: Platform.isAndroid,
        child: BlocBuilder<Themecubit, ThemeState>(
          buildWhen: (previous, current) => previous.themeMode != current.themeMode,
          builder: (context, state) {
            return BlocListener<AppLocalizationCubit, AppLocalizationState>(
              listener: (context, state) {
                if (state.status == AppLocalizationStatus.loading) {
                  _showBlockingLoader();
                } else if (state.status == AppLocalizationStatus.success || state.status == AppLocalizationStatus.failure) {
                  // Use the navigatorKey to safely access the context
                  if (navigatorKey.currentState?.canPop() ?? false) {
                    navigatorKey.currentState!.pop(); // dismiss loader
                  }
                }
              },
              child: MaterialApp(
                navigatorKey: navigatorKey,
                theme: appThemeData[state.themeMode],
                title: 'Flutter Demo',

                debugShowCheckedModeBanner: false,
                initialRoute: Routes.splash,
                onGenerateRoute: Routes.onGenerateRoute,
                //home: const WardIssuesScreen(),
              ),
            );
          },
        ),
      ),
    );
  }
}

void _showBlockingLoader() {
  showDialog<void>(
    context: navigatorKey.currentContext!,
    barrierDismissible: false,
    builder: (_) {
      return const PopScope(canPop: false, child: Center(child: CustomCircularProgressIndicator()));
    },
  );
}
