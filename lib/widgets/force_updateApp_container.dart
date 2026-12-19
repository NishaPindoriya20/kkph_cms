import 'dart:ui';
import 'package:complain_management/cubit/public_config_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateAppContainer extends StatelessWidget {
  const UpdateAppContainer({super.key});

  @override
  Widget build(BuildContext context) {
    final playStoreUrl = context.read<PublicConfigCubit>().getPlaystoreAppUrl();
    return BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: 9,
        sigmaY: 9,
      ),
      child: Container(
        color: Theme.of(context).colorScheme.surface,
        width: context.width * 0.8,
        height: context.height * 0.275,
        alignment: Alignment.center,
        child: CupertinoAlertDialog(
          title: Text(
            context.tr('warningLbl'),
            style: TextStyle(fontSize: context.sp(18)),
          ),
          content: Padding(
            padding: EdgeInsets.only(top: context.sp(5)),
            child: Text(
              context.tr('updateApplicationLbl'),
              style: TextStyle(fontSize: context.sp(14.5)),
            ),
          ),
          actions: [
            CupertinoButton(
              onPressed: () async {
                try {
                  final uri = Uri.parse(
                    playStoreUrl,
                  );

                  if (await canLaunchUrl(uri)) {
                    await launchUrl(
                      uri,
                      mode: LaunchMode.externalApplication,
                    );
                  } else {
                    await UiUtils.showCustomSnackBar(
                      errorMessage: context.tr('failedToGetUpdatedAppLbl'),
                      backgroundColor: Colors.red,
                      context: context,
                    );
                  }
                } catch (_) {
                  await UiUtils.showCustomSnackBar(
                    errorMessage: context.trRead('failedToGetUpdatedAppLbl'),
                    backgroundColor: Colors.red,
                    context: context,
                  );
                }
              },
              child: Text(
                context.tr('updateLbl'),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
