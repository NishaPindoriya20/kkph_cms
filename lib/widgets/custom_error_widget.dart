import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:complain_management/widgets/custom_image_widget.dart';
import 'package:complain_management/constants/app_images.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';

import 'package:material_ui/material_ui.dart';

enum CustomErrorType {
  noInternet(AppImages.noInternetImage),
  noDataFound(AppImages.noDataImage),
  generalError(AppImages.generalErrorImage),
  noImageError(null);

  final String? imagePath;

  const CustomErrorType(this.imagePath);
}

class CustomErrorWidget extends StatelessWidget {
  const CustomErrorWidget({
    required this.errorMessage,
    super.key,
    this.onRetry,
    this.retryButtonText,
    this.errorType = CustomErrorType.generalError,
    this.errorTitle,
    this.height,
    this.errorMessageColor,
    this.errorMessageFontSize,
    this.retryButtonBackgroundColor,
    this.retryButtonTextColor,
    this.showRetryButton = true,
    this.retryButtonWidth,
  });

  /// Core fields
  final String errorMessage;
  final String? errorTitle;
  final VoidCallback? onRetry;
  final String? retryButtonText;
  final CustomErrorType errorType;

  /// Styling
  final Color? errorMessageColor;
  final double? errorMessageFontSize;
  final Color? retryButtonBackgroundColor;
  final Color? retryButtonTextColor;
  final bool showRetryButton;
  final double? retryButtonWidth;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            if (errorType.imagePath != null) CustomImageWidget(imagePath: errorType.imagePath!, height: height ?? context.height * 0.3, fit: BoxFit.contain),

            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                context.tr(errorMessage),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: errorMessageFontSize ?? context.sp(20), fontWeight: FontWeight.w400, color: errorMessageColor ?? Theme.of(context).colorScheme.onSurface),
              ),
            ),
            if (showRetryButton && onRetry != null)
              CustomButtonWidget(
                height: 40,
                width: retryButtonWidth ?? context.width * 0.7,
                onTap: onRetry!,
                text: retryButtonText ?? context.tr('retryLbl'),

                butttonColor: retryButtonBackgroundColor ?? Theme.of(context).colorScheme.primary,
                textColor: retryButtonTextColor ?? Theme.of(context).colorScheme.onPrimary,
              ),
          ],
        ),
      ),
    );
  }

  String _getDefaultTitle(CustomErrorType type) {
    switch (type) {
      case CustomErrorType.noInternet:
        return 'noInternetFoundTitle';
      case CustomErrorType.noDataFound:
        return 'noDataFoundTitle';
      case CustomErrorType.generalError:
        return 'somethingWentWrongTitle';
      case CustomErrorType.noImageError:
        return 'errorTitle';
    }
  }
}
