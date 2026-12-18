import 'package:complain_management/Api/api.dart';
import 'package:complain_management/repository/user_repository.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class SessionManager {
  static String? token;
}

abstract class SignInState {
  Map<String, dynamic> toJson();
}

class SignInInitial extends SignInState {
  @override
  Map<String, dynamic> toJson() => {'type': 'initial'};
}

class SignInProgress extends SignInState {
  @override
  Map<String, dynamic> toJson() => {'type': 'progress'};
}

class SignInSuccess extends SignInState {
  SignInSuccess({
    required this.jwtToken,
  });

  factory SignInSuccess.fromJson(Map<String, dynamic> json) {
    return SignInSuccess(
      jwtToken: json['jwtToken'] as String? ?? '',
    );
  }

  final String jwtToken;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'success',
    'jwtToken': jwtToken,
  };
}

class SignInFailure extends SignInState {
  SignInFailure(this.errorMessage);
  final String errorMessage;

  @override
  Map<String, dynamic> toJson() => {'type': 'failure', 'error': errorMessage};
}

class SignInCubit extends HydratedCubit<SignInState> {
  SignInCubit() : super(SignInInitial());
  final UserRepository _authRepository = UserRepository();

  Future<void> signInUser({
    required String email,
    required String password,
  }) async {
    emit(SignInProgress());
    try {
      final (:userData, :jwtToken) = await _authRepository.signUser(
        email: email,
        password: password,
      );

      emit(
        SignInSuccess(
          jwtToken: jwtToken,
        ),
      );
      SessionManager.token = jwtToken;
    } on ApiException catch (e, st) {
      print('apns token error : $e $st');
      emit(SignInFailure(e.errorMessageKey));
    }
  }

  @override
  SignInState? fromJson(Map<String, dynamic> json) {
    try {
      final type = json['type'] as String;

      if (type == 'success') {
        final state = SignInSuccess.fromJson(json);

        // Restore token globally
        SessionManager.token = state.jwtToken;

        return state;
      }

      return SignInInitial();
    } catch (_) {
      return SignInInitial();
    }
  }

  @override
  Map<String, dynamic>? toJson(SignInState state) {
    return state.toJson();
  }

  void logout() {
    SessionManager.token = null;
    emit(SignInInitial());
  }
}
