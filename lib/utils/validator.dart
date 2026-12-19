import 'package:complain_management/localization/localization_extension.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class Validator {
  Validator._();
  static String? isValidEmail({required final String email, required BuildContext context}) {
    if (RegExp(r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$').hasMatch(email.trim())) {
      return null;
    }

    return context.trRead('pleaseEnterValidEmail');
  }

  static String? isTextFieldEmpty({required String? value, required BuildContext context}) {
    if (value == null || value.trim().isEmpty) {
      return context.trRead('fieldMustNotBeEmpty');
    }

    return null;
  }

  // static String? isValidPassword({required String password, required BuildContext context, int passwordLength = 6}) {
  //   if (password.isEmpty) {
  //     return context.trRead('enterYourPassword');
  //   }

  //   return null;
  // }
  /// 🔐 OTP Validation
  // static String? isValidOTP({
  //   required String? otp,
  //   required int requiredLength,
  //   required BuildContext context,
  // }) {
  //   if (otp == null || otp.isEmpty) {
  //     return context.trRead('enterBookingOtplbl');
  //   } else if (otp.length < requiredLength) {
  //     return context.trRead('otpMustBeOfLengthLbl');
  //   } else if (!RegExp(r'^[0-9]+$').hasMatch(otp)) {
  //     return context.trRead('otpMustBeNumericLbl');
  //   }
  //   return null;
  // }
}
