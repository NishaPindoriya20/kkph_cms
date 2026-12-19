import 'package:complain_management/constants/app_images.dart';
import 'package:complain_management/cubit/public_config_cubit.dart';
import 'package:complain_management/cubit/user_details_cubit.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/screens/widgets/logout_dialog.dart';

import 'package:complain_management/localization/app_localization.dart';
import 'package:complain_management/localization/language_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/theme/app_theme.dart';
import 'package:complain_management/theme/theme_cubit.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/custom_image_widget.dart';
import 'package:complain_management/widgets/custom_marquee_widget.dart';
import 'package:complain_management/widgets/custom_shimmer_widget.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

typedef MenuItem = ({String title, IconData icon, String type});

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
  }

  // List<MenuItem> menuItems = [
  //   (title: 'themeLbl', icon: Icons.palette_outlined, type: 'Theme'),
  //   (title: 'languageLbl', icon: Icons.language, type: 'Language'),
  //   (title: 'changePasswordLbl', icon: Icons.lock_outline, type: 'ChangePassword'),
  //   (title: 'logoutLbl', icon: Icons.logout, type: 'Logout'),
  // ];
  List<MenuItem> getMenuItems(BuildContext context) {
    final isSuperAdmin = context.read<UserDetailsCubit>().isSuperAdmin();

    return [
      (title: 'themeLbl', icon: Icons.palette_outlined, type: 'Theme'),
      (title: 'languageLbl', icon: Icons.language, type: 'Language'),

      if (!isSuperAdmin) (title: 'changePasswordLbl', icon: Icons.lock_outline, type: 'ChangePassword'),

      (title: 'logoutLbl', icon: Icons.logout, type: 'Logout'),
    ];
  }

  static void _showThemeBottomSheet(BuildContext context) {
    final cubit = context.read<Themecubit>();
    final selectedTheme = cubit.state.themeMode;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        final theme = Theme.of(context);
        return Container(
          padding: EdgeInsets.all(16.sp(context)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.tr('chooseThemeLbl'),
                // 'Choose Theme',
                style: TextStyle(fontSize: 18.sp(context), fontWeight: FontWeight.bold, color: theme.primaryColor),
              ),

              Divider(color: theme.dividerColor),

              /// LIGHT
              _buildThemeRow(
                context: context,
                theme: theme,
                selectedTheme: selectedTheme,
                rowTheme: AppTheme.light,
                themeName: context.tr('lightThemeLbl'),
                icon: Icons.light_mode,
              ),

              _buildThemeRow(
                context: context,
                theme: theme,
                selectedTheme: selectedTheme,
                rowTheme: AppTheme.dark,
                themeName: context.tr('darkThemeLbl'),
                icon: Icons.dark_mode,
              ),

              SizedBox(height: 10.sp(context)),
            ],
          ),
        );
      },
    );
  }

  Future<String?> showLanguageSelectionSheet(BuildContext context) {
    //final supportedLanguages = context.read<LanguageCubit>().languageList;
    final supportedLanguages = context.read<PublicConfigCubit>().languageList;
    String? selectedLang;

    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.primary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return BlocBuilder<AppLocalizationCubit, AppLocalizationState>(
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: supportedLanguages.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final language = supportedLanguages[i];
                  return Container(
                    decoration: BoxDecoration(
                      //border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: .7)),
                      borderRadius: BorderRadius.circular(10),
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    child: RadioGroup(
                      groupValue: selectedLang ?? state.languageCode,

                      onChanged: (value) async {
                        if (value == null) return;
                        selectedLang = value;

                        /// Change language
                        await context.read<AppLocalizationCubit>().changeLanguage(language.code);

                        /// Close sheet and return selected
                        Navigator.pop(context, language.code);
                      },
                      child: Material(
                        child: RadioListTile<String>(
                          value: language.code,

                          title: Text(
                            language.name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          activeColor: Theme.of(context).colorScheme.primary,
                          fillColor: WidgetStateProperty.resolveWith<Color>((states) {
                            if (states.contains(WidgetState.selected)) {
                              return Theme.of(context).colorScheme.primary;
                            }
                            return Theme.of(context).colorScheme.primary;
                          }),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  static Widget _buildThemeRow({
    required BuildContext context,
    required String themeName,
    required IconData icon,
    required ThemeData theme,
    required AppTheme selectedTheme,
    required AppTheme rowTheme,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.read<Themecubit>().setTheme(rowTheme);
        Navigator.pop(context);
      },
      child: Padding(
        padding: EdgeInsets.all(16.sp(context)),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            SizedBox(width: 14.sp(context)),
            Text(
              themeName,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 16.sp(context),
              ),
            ),
            const Spacer(),
            if (selectedTheme == rowTheme)
              Icon(
                Icons.check,
                color: theme.colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(16.sp(context)),
        child: Column(
          children: [
            _buildUserProfileWidget(theme),
            SizedBox(height: 16.sp(context)),
            _buildMenuWidget(theme, context),
          ],
        ),
      ),
    );
  }

  Container _buildMenuWidget(ThemeData theme, BuildContext context) {
    final menuItems = getMenuItems(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18.sp(context)),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: menuItems.length,
        separatorBuilder: (_, _) => Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.sp(context)),
          child: Divider(
            color: theme.dividerColor.withValues(alpha: 0.5),
          ),
        ),
        itemBuilder: (context, index) {
          final item = menuItems[index];
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (item.type == 'Theme') {
                _showThemeBottomSheet(context);
              }
              if (item.type == 'Language') {
                showLanguageSelectionSheet(context);
              }
              if (item.type == 'Logout') {
                showLogoutDialog(context);
              }
              if (item.type == 'ChangePassword') {
                Navigator.pushNamed(context, Routes.changePasswordScreen);
              }
            },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.sp(context), vertical: 10.sp(context)),
              child: Row(
                children: [
                  Container(
                    height: 30.sp(context),
                    width: 30.sp(context),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(8.sp(context)),
                    ),
                    child: Icon(
                      item.icon,
                      color: theme.primaryColor,
                      size: 18.sp(context),
                    ),
                  ),

                  SizedBox(width: 8.sp(context)),
                  Text(
                    context.tr(item.title),
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                      fontSize: 17.sp(context),
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.arrow_forward_ios, color: theme.dividerColor.withValues(alpha: 0.5), size: 14.sp(context)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  BlocBuilder<UserDetailsCubit, UserDetailsState> _buildUserProfileWidget(ThemeData theme) {
    return BlocBuilder<UserDetailsCubit, UserDetailsState>(
      builder: (context, state) {
        if (state is UserDetailsFetchSuccess) {
          final user = state.userDetail;
          return GestureDetector(
            onTap: () {
              // Navigator.pushNamed(context, Routes.editProfileScreen);
            },
            child: Container(
              padding: EdgeInsets.all(16.sp(context)),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18.sp(context)),
                border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  if (user.profileImage.isNotEmpty)
                    Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.sp(context))),
                      width: 50.sp(context),
                      height: 50.sp(context),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10.sp(context)),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10.sp(context)),
                            border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(context.sp(3)),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8.sp(context)),
                              child: CustomImageWidget(
                                imagePath: user.profileImage,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 46.sp(context),
                      width: 46.sp(context),
                      decoration: BoxDecoration(
                        color: theme.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        user.name[0],
                        style: TextStyle(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 18.sp(context),
                        ),
                      ),
                    ),

                  SizedBox(width: 14.sp(context)),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: TextStyle(
                            fontSize: 18.sp(context),
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 2.sp(context)),
                        SizedBox(
                          height: 25.sp(context),
                          child: marqueeText(
                            text: state.userDetail.email,
                            textStyle: TextStyle(fontSize: 15.sp(context), color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                            width: context.width,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        if (state is UserDetailsFetchProgress) {
          return Container(
            padding: EdgeInsets.all(16.sp(context)),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(18.sp(context)),
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
            ),
            child: Row(
              children: [
                CustomShimmer.circle(size: 46.sp(context)),
                SizedBox(width: 14.sp(context)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomShimmer(
                        height: 18.sp(context),
                        width: context.width,
                      ),
                      SizedBox(height: 8.sp(context)),
                      CustomShimmer(
                        height: 15.sp(context),
                        width: context.width,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox();
      },
    );
  }
}
