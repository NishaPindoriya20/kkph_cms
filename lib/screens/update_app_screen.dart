import 'package:complain_management/cubit/public_config_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateAppScreen extends StatelessWidget {
  const UpdateAppScreen({super.key});

  static Route<dynamic> route(RouteSettings settings) {
    return CupertinoPageRoute(builder: (_) => const UpdateAppScreen());
  }

  @override
  Widget build(BuildContext context) {
    final playStoreUrl = context.read<PublicConfigCubit>().getPlaystoreAppUrl();
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: context.width * 0.08, vertical: context.height * 0.04),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
        
              // Beautiful Premium Illustration/Icon Container
              Container(
                padding: EdgeInsets.all(context.sp(24)),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: Container(
                  padding: EdgeInsets.all(context.sp(20)),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withAlpha(38),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.system_update_rounded,
                    size: context.sp(72),
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
        
              SizedBox(height: context.height * 0.05),
        
              // Warning / Title Label
              Text(
                context.tr('warningLbl').toUpperCase(),
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: Colors.orange.shade700,
                ),
              ),
              SizedBox(height: context.height * 0.015),
        
              // Update Headline
              Text(
                '${context.tr('updateRequiredLbl')} ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: context.sp(24),
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: context.height * 0.02),
        
              // Details description
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.sp(8)),
                child: Text(
                  context.tr('updateApplicationLbl'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: context.sp(15),
                    color: theme.colorScheme.onSurface.withAlpha(178),
                    height: 1.5,
                  ),
                ),
              ),
        
              const Spacer(),
        
              // Premium Styled Action Button
              GestureDetector(
                onTap: () async {
                  try {
                    final uri = Uri.parse(playStoreUrl);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    } else {
                      if (context.mounted) {
                        await UiUtils.showCustomSnackBar(
                          errorMessage: context.tr('failedToGetUpdatedAppLbl'),
                          backgroundColor: Colors.red,
                          context: context,
                        );
                      }
                    }
                  } on Exception catch (_) {
                    if (context.mounted) {
                      await UiUtils.showCustomSnackBar(
                        errorMessage: context.tr('failedToGetUpdatedAppLbl'),
                        backgroundColor: Colors.red,
                        context: context,
                      );
                    }
                  } catch (_) {
                    if (context.mounted) {
                      await UiUtils.showCustomSnackBar(
                        errorMessage: context.tr('failedToGetUpdatedAppLbl'),
                        backgroundColor: Colors.red,
                        context: context,
                      );
                    }
                  }
                },
                child: Container(
                  width: double.infinity,
                  height: context.height * 0.065,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withBlue(220),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(context.sp(16)),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withAlpha(76),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Text(
                    context.tr('updateLbl').toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: context.sp(16),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ),
        
              SizedBox(height: context.height * 0.02),
            ],
          ),
        ),
      ),
    );
  }
}
