import 'package:complain_management/constants/app_images.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';

class AppUnderMaintenanceScreen extends StatelessWidget {
  const AppUnderMaintenanceScreen({super.key});

  static Route<dynamic> route(RouteSettings settings) {
    return CupertinoPageRoute(builder: (_) => const AppUnderMaintenanceScreen());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: Stack(
          children: [
            // Ambient glow effect behind illustration
            Positioned(
              top: context.height * 0.15,
              left: context.width * 0.15,
              right: context.width * 0.15,
              child: Container(
                height: context.height * 0.3,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.primary.withAlpha(12),
                      blurRadius: 100,
                      spreadRadius: 20,
                    ),
                  ],
                ),
              ),
            ),
        
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.width * 0.08, vertical: context.height * 0.03),
              child: Column(
                children: [
                  const Spacer(),
        
                  // // 1. Status Pill Badge
                  // Container(
                  //   padding: EdgeInsets.symmetric(horizontal: context.sp(14), vertical: context.sp(6)),
                  //   decoration: BoxDecoration(
                  //     color: Colors.orange.shade50.withAlpha(200),
                  //     borderRadius: BorderRadius.circular(context.sp(20)),
                  //     border: Border.all(color: Colors.orange.shade200),
                  //   ),
                  //   child: Row(
                  //     mainAxisSize: MainAxisSize.min,
                  //     children: [
                  //       Container(
                  //         width: context.sp(8),
                  //         height: context.sp(8),
                  //         decoration: const BoxDecoration(
                  //           color: Colors.orange,
                  //           shape: BoxShape.circle,
                  //         ),
                  //       ),
                  //       SizedBox(width: context.sp(8)),
                  //       Text(
                  //         'SYSTEM STATUS: MAINTENANCE',
                  //         style: TextStyle(
                  //           color: Colors.orange.shade800,
                  //           fontWeight: FontWeight.bold,
                  //           fontSize: context.sp(11),
                  //           letterSpacing: 0.5,
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),
        
                  // SizedBox(height: context.height * 0.04),
        
                  // 2. Beautiful SVG Illustration
                  Container(
                    padding: EdgeInsets.all(context.sp(20)),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withAlpha(15),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(
                      height: context.height * 0.22,
                      width: context.height * 0.22,
                      child: SvgPicture.asset(
                        AppImages.maintenanceImage,
                      ),
                    ),
                  ),
        
                  SizedBox(height: context.height * 0.04),
        
                  // 3. Maintenance Title
                  Text(
                    context.tr('appUnderMaintenanceLbl'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: context.sp(22),
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
        
                  SizedBox(height: context.height * 0.02),
        
                  // 4. Detailed Description Text
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.sp(8)),
                    child: Text(
                      context.tr('appUnderMaintenanceDescLbl'),
               
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: theme.colorScheme.onSurface.withAlpha(160),
                        fontSize: context.sp(14.5),
                        height: 1.5,
                      ),
                    ),
                  ),
        
                  const Spacer(),
        
                  // 5. Interactive Refresh / Check Again Button
                  GestureDetector(
                    onTap: () async {
                      // Re-trigger the initial splash check to see if maintenance is done
                      await Navigator.of(context).pushReplacementNamed(Routes.splash);
                    },
                    child: Container(
                      width: double.infinity,
                      height: context.height * 0.062,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            theme.colorScheme.primary,
                            theme.colorScheme.primary.withBlue(210),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(context.sp(16)),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary.withAlpha(60),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.refresh_rounded, color: Colors.white, size: context.sp(20)),
                          SizedBox(width: context.sp(8)),
                          Text(
                            context.tr('checkAgainLbl'),
                            // 'CHECK AGAIN',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: context.sp(15),
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
        
                  SizedBox(height: context.height * 0.02),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
