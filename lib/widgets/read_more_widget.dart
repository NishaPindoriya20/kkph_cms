import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:readmore/readmore.dart';

class ReadMoreWidget extends StatelessWidget {
  const ReadMoreWidget({required this.text, this.fontsize, this.trimLine = 3, this.fontColor, this.fontWeight, super.key});

  final String text;
  final int trimLine;
  final Color? fontColor;
  final double? fontsize;
  final FontWeight? fontWeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ReadMoreText(
      text,
      trimLines: trimLine,
      trimMode: TrimMode.Line,

      // clickable color
      colorClickableText: theme.colorScheme.primary,

      // labels
      trimCollapsedText: context.tr('readMoreLbl'),
      trimExpandedText: context.tr('showLessLbl'),

      // main text
      style: TextStyle(fontSize: fontsize ?? context.sp(13), color: fontColor ?? theme.colorScheme.onSecondary , fontWeight:fontWeight ?? FontWeight.w400),

      // "Read more"
      moreStyle: TextStyle(fontSize: context.sp(12), fontWeight: FontWeight.w600, color: theme.colorScheme.primary),

      // "Show less"
      lessStyle: TextStyle(fontSize: context.sp(12), fontWeight: FontWeight.w600, color: theme.colorScheme.error),
    );
  }
}
