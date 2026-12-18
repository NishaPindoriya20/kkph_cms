import 'package:complain_management/theme/app_theme.dart';
import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class ThemeState extends Equatable {
  const ThemeState(this.themeMode);
  final AppTheme themeMode;

  @override
  List<Object> get props => [themeMode];
}

class Themecubit extends HydratedCubit<ThemeState> {
  Themecubit() : super(const ThemeState(AppTheme.light));

  // void toggleTheme() {
  //   final newTheme = state.themeMode == AppTheme.light ? AppTheme.dark : AppTheme.light;
  //   emit(ThemeState(newTheme));
  // }

  void setTheme(AppTheme theme) {
    emit(ThemeState(theme));
  }

  @override
  ThemeState? fromJson(Map<String, dynamic> json) {
    final index = json['theme'] as int;
    return ThemeState(AppTheme.values[index]);
  }

  @override
  Map<String, dynamic>? toJson(ThemeState state) {
    return {'theme': state.themeMode.index};
  }
}
