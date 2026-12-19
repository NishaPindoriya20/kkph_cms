import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/custom_error_widget.dart';
import 'package:material_ui/material_ui.dart';

class EmptyListwidget extends StatelessWidget {
  const EmptyListwidget({
    required this.emptyMsg,
    this.height,
    this.fontsize,
    super.key,
  });
  final String emptyMsg;
  final double? height;
  final double? fontsize;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CustomErrorWidget(
        errorMessage: context.tr(emptyMsg),
        errorType: CustomErrorType.noDataFound,
        errorMessageFontSize: fontsize ?? context.sp(14),
        errorMessageColor: Theme.of(context).colorScheme.onSurface,
        height: height ?? context.height * 0.30,
      ),
    );
  }
}
