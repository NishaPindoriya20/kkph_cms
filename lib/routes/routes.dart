import 'dart:developer';

import 'package:complain_management/screens/bottom_navbar_screen.dart';
import 'package:complain_management/screens/change_password_screen.dart';
import 'package:complain_management/screens/complaints_form_screen.dart';
import 'package:complain_management/screens/task_screen.dart';
import 'package:complain_management/screens/completion_details_screen.dart';
import 'package:complain_management/screens/dept_complaints_details_screen.dart';
import 'package:complain_management/screens/dept_complaints_screen.dart';

import 'package:complain_management/screens/edit_profile_screen.dart';
import 'package:complain_management/screens/fullScreen_image_viewer.dart';

import 'package:complain_management/screens/initial_language_selection_screen.dart';
import 'package:complain_management/screens/login_screen.dart';
import 'package:complain_management/screens/room_selection_screen.dart';

import 'package:complain_management/screens/app_under_maintenance_screen.dart';
import 'package:complain_management/screens/splash_screen.dart';
import 'package:complain_management/screens/update_app_screen.dart';
import 'package:complain_management/screens/task_details_screen.dart';
import 'package:complain_management/screens/ward_selection_screen.dart';
import 'package:complain_management/screens/discussion_communication_screen.dart';
import 'package:complain_management/widgets/video_player/custom_video_player.dart';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

// ignore: avoid_classes_with_only_static_members
class Routes {
  static const splash = 'splash';

  static String currentRoute = splash;
  static const String loginScreen = 'login_screen';
  static const String bottomNavScreen = 'bottom_nav_screen';
  static const String homeScreen = 'home_screen';
  static const String initialLanguageSelectionScreen = 'initial_language_selection_screen';
  static const String taskDetailsScreen = 'task_details_screen';
  static const String fullScreenImageViewer = 'full_screen_image_viewer';
  static const String taskScreen = 'task_screen';
  static const String editProfileScreen = 'edit_profile_screen';
  static const String changePasswordScreen = 'change_password_screen';
  static const String completionDetailsScreen = 'completion_details_screen';
  static const String customVideoPlayer = 'customVideoPlayer';
  static const String roomSelectionScreen = 'roomSelectionScreen';
  static const String wardSelectionScreen = 'wardSelectionScreen';
  static const String complaintsFormScreen = 'complaintsFormScreen';
  static const String departmentComplaintsScreen = 'departmentComplaintsScreen';
  static const String deptComplaintsDetailsScreen = 'deptComplaintsDetailsScreen';
  static const String discussionCommunicationScreen = 'discussionCommunicationScreen';
  static const String updateAppScreen = 'updateAppScreen';
  static const String appUnderMaintenanceScreen = 'appUnderMaintenanceScreen';

  static Route<dynamic>? onGenerateRoute(RouteSettings routeSettings) {
    currentRoute = routeSettings.name ?? '';
    log(name: 'Current Route', currentRoute);

    switch (routeSettings.name) {
      case splash:
        return SplashScreen.route(routeSettings);
      case updateAppScreen:
        return UpdateAppScreen.route(routeSettings);
      case appUnderMaintenanceScreen:
        return AppUnderMaintenanceScreen.route(routeSettings);
      case loginScreen:
        return LoginScreen.route(routeSettings);
      case bottomNavScreen:
        return BottomNavScreen.route(routeSettings);
      case complaintsFormScreen:
        return ComplaintsFormScreen.route(routeSettings);
      case deptComplaintsDetailsScreen:
        return DeptComplaintsDetailsScreen.route(routeSettings);
      case discussionCommunicationScreen:
        return DiscussionCommunicationScreen.route(routeSettings);

      case departmentComplaintsScreen:
        return DeptComplaintsScreen.route(routeSettings);
      case initialLanguageSelectionScreen:
        return InitialLanguageSelectionScreen.route(routeSettings);
      case taskDetailsScreen:
        return TaskDetailsScreen.route(routeSettings);
      case taskScreen:
        return TaskScreen.route(routeSettings);
      case fullScreenImageViewer:
        return FullScreenImageViewer.route(routeSettings);
      case completionDetailsScreen:
        return CompletionDetailsScreen.route(routeSettings);
      // case editProfileScreen:
      //   return EditProfileScreen.route(routeSettings);
      case changePasswordScreen:
        return ChangePasswordScreen.route(routeSettings);
      case roomSelectionScreen:
        return RoomSelectionScreen.route(routeSettings);
      case customVideoPlayer:
        return CustomVideoPlayer.route(routeSettings);
      case wardSelectionScreen:
        return WardSelectionScreen.route(routeSettings);
      default:
        return CupertinoPageRoute(builder: (_) => const Scaffold());
    }
  }
}
