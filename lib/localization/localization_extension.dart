
import 'package:complain_management/localization/app_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


extension LocalizationExtension on BuildContext {
  String tr(String key) {
    return watch<AppLocalizationCubit>().tr(key);
  }

  String trRead(String key) {
    return read<AppLocalizationCubit>().tr(key);
  }
}
