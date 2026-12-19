import 'dart:ui';

import 'package:complain_management/constants/app_images.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';

class AppUnderMaintenanceDialog extends StatelessWidget {
  const AppUnderMaintenanceDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AlertDialog(
          //backgroundColor: Theme.of(context).colorScheme.surface,
          content: Column(
            spacing: context.sp(10),
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: context.height * 0.2,
                width: context.width * 0.8,
                child: SvgPicture.asset(
                  AppImages.maintenanceImage,
                  // colorFilter: ColorFilter.mode(Theme.of(context).colorScheme.primary, BlendMode.srcIn),
                ),
              ),
              Text(
                context.tr('appUnderMaintenanceLbl'),
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: context.sp(20), fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
