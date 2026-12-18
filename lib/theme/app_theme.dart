import 'package:complain_management/theme/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

enum AppTheme { light, dark }

final Map<AppTheme, ThemeData> appThemeData = {
  AppTheme.light: ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: klPrimaryColor,

    canvasColor: klCanvasColor,

    scaffoldBackgroundColor: const Color(0XFFfbfbfc),
    cupertinoOverrideTheme: _cupertinoOverrideTheme,

    shadowColor: klPrimaryColor.withValues(alpha: .25),

    dialogTheme: _dialogThemeData,
    dividerTheme: _dividerThemeData,
    textButtonTheme: _textButtonTheme,
    tabBarTheme: _tabBarTheme,

    textTheme: const TextTheme().apply(
      bodyColor: klTextColor,
      displayColor: klTextColor,
    ),

    highlightColor: Colors.transparent,
    splashColor: Colors.transparent,

    radioTheme: const RadioThemeData(
      fillColor: WidgetStatePropertyAll(klPrimaryColor),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: klPrimaryColor,
      foregroundColor: klOnPrimaryColor,
      centerTitle: true,
      iconTheme: IconThemeData(
        color: klOnPrimaryColor,
      ),
    ),

    datePickerTheme: DatePickerThemeData(
      backgroundColor: klPageBackgroundColor,
      headerBackgroundColor: klBackgroundColor,
      headerForegroundColor: klTextColor,

      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.white;
        }
        return klTextColor;
      }),

      todayForegroundColor: WidgetStateProperty.all(
        klTextColor,
      ),

      todayBackgroundColor: WidgetStateProperty.all(
        klBorderColor.withValues(alpha: .2),
      ),

      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return klPrimaryColor;
        }
        return Colors.transparent;
      }),

      dayShape: WidgetStateProperty.all(
        const CircleBorder(),
      ),
    ),

    colorScheme:
        ColorScheme.fromSeed(
          seedColor: klPrimaryColor,
        ).copyWith(
          primary: klPrimaryColor,
          onPrimary: Colors.white,
          secondary: kdCanvasColor,
          onSecondary: Colors.white,
          surface: klBackgroundColor,

          onSurface: const Color.fromARGB(255, 0, 0, 0),
          outline: klBorderColor,
          onTertiary: klBackgroundColor,
          surfaceTint: Colors.transparent,
        ),
  ),

  AppTheme.dark: ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,

    primaryColor: kdPrimaryColor,
    canvasColor: kdCanvasColor,
    scaffoldBackgroundColor: kdPageBackgroundColor,

    cupertinoOverrideTheme: _cupertinoOverrideTheme,

    shadowColor: kdPrimaryColor.withValues(alpha: .25),

    dialogTheme: _dialogThemeData.copyWith(
      backgroundColor: kdPageBackgroundColor,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: const TextStyle(
        color: kdTextColor,
        fontWeight: FontWeight.w500,
      ),
      contentTextStyle: const TextStyle(
        color: kdTextColor,
      ),
    ),

    dividerTheme: _dividerThemeData,
    textButtonTheme: _textButtonTheme,

    tabBarTheme: _tabBarTheme.copyWith(
      labelColor: Colors.white,
      unselectedLabelColor: Colors.grey.shade400,
      indicator: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        color: kdPrimaryColor,
      ),
    ),

    textTheme: const TextTheme().apply(
      bodyColor: kdTextColor,
      displayColor: kdTextColor,
    ),

    highlightColor: Colors.transparent,
    splashColor: Colors.transparent,

    radioTheme: const RadioThemeData(
      fillColor: WidgetStatePropertyAll(
        kdPrimaryColor,
      ),
    ),

    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: kdPrimaryColor,
      foregroundColor: kdOnPrimaryColor,
      iconTheme: IconThemeData(
        color: kdOnPrimaryColor,
      ),
    ),

    datePickerTheme: DatePickerThemeData(
      backgroundColor: kdPageBackgroundColor,
      headerBackgroundColor: kdPageBackgroundColor,
      headerForegroundColor: kdTextColor,

      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.white;
        }
        return kdTextColor;
      }),

      todayForegroundColor: WidgetStateProperty.all(
        kdTextColor,
      ),

      todayBackgroundColor: WidgetStateProperty.all(
        kdSecondaryColor,
      ),

      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return kdPrimaryColor;
        }
        return Colors.transparent;
      }),

      dayShape: WidgetStateProperty.all(
        const CircleBorder(),
      ),
    ),

    colorScheme:
        ColorScheme.fromSeed(
          seedColor: kdPrimaryColor,
          brightness: Brightness.dark,
        ).copyWith(
          // primary: kdPrimaryColor, // Header + selected day
          // onPrimary: Colors.white, // Header text
          // surface: const Color.fromARGB(255, 77, 105, 155), // Calendar background
          // onSurface: kdTextColor, // Day text
          // //onSecondary: Colors.black,
          // onTertiary: kdTextColor,
          // surfaceTint: Colors.transparent,
          primary: kdPrimaryColor,
          onPrimary: Colors.white,

          secondary: kdSecondaryColor,
          onSecondary: Colors.white,

          surface: kdPrimaryColor.withValues(alpha: 0.1),
          onSurface: kdTextColor,
          outline: kdBorderColor,
          surfaceTint: Colors.transparent,
        ),
  ),
};

final _textButtonTheme = TextButtonThemeData(
  style: TextButton.styleFrom(
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(
        Radius.circular(8),
      ),
    ),
  ),
);

const _dividerThemeData = DividerThemeData(
  color: klBorderColor,
  thickness: .5,
);

const _dialogThemeData = DialogThemeData(
  alignment: Alignment.center,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.all(
      Radius.circular(20),
    ),
  ),
  titleTextStyle: TextStyle(
    fontWeight: FontWeight.w500,
    color: klTextColor,
  ),
  backgroundColor: klPageBackgroundColor,
  shadowColor: Colors.transparent,
  surfaceTintColor: Colors.transparent,
);

const _cupertinoOverrideTheme = NoDefaultCupertinoThemeData(
  textTheme: CupertinoTextThemeData(),
);

final _tabBarTheme = TabBarThemeData(
  tabAlignment: TabAlignment.center,
  dividerHeight: 0,
  overlayColor: const WidgetStatePropertyAll(
    Colors.transparent,
  ),
  labelColor: Colors.white,
  unselectedLabelColor: Colors.black45,
  labelStyle: const TextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 14,
  ),
  indicatorSize: TabBarIndicatorSize.tab,
  indicator: BoxDecoration(
    borderRadius: BorderRadius.circular(25),
    color: klPrimaryColor,
  ),
);
