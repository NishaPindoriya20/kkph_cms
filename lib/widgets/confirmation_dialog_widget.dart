import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:material_ui/material_ui.dart';

class ConformationDialogWidget extends StatelessWidget {
  const ConformationDialogWidget({required this.isLoading, required this.onYesTap, required this.text, this.subText, super.key});

  final bool isLoading;
  final VoidCallback onYesTap;
  final String text;
  final String? subText;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.sp(12))),
      //backgroundColor: Theme.of(context).colorScheme.surface,
      child: SizedBox(
        height: (subText != null) ? context.sp(170) : context.sp(140),
        width: context.width * (context.isMobile ? 0.85 : 0.65),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: context.sp(20)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr(text),
                style: TextStyle(fontSize: context.sp(18), fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface),
                textAlign: TextAlign.center,
              ),

              if (subText != null) SizedBox(height: context.sp(10)),
              if (subText != null)
                Text(
                  context.tr(subText!),
                  style: TextStyle(fontSize: context.sp(15), color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),

              SizedBox(height: context.sp(20)),
              Row(
                children: [
                  Expanded(
                    child: CustomButtonWidget(
                      width: context.width,
                      height: context.sp(35),
                      butttonColor: Colors.red,
                      bordercolor: Colors.transparent,
                      onTap: () {
                        isLoading ? null : Navigator.of(context).pop();
                      },
                      //onTap: () => Navigator.of(context).pop(),
                      text: context.tr('noLbl'),
                    ),
                  ),
                  SizedBox(width: context.sp(10)),
                  Expanded(
                    child: CustomButtonWidget(
                      isLoading: isLoading,
                      width: context.width,
                      height: context.sp(35),
                      butttonColor: Theme.of(context).colorScheme.primary,
                      bordercolor: Colors.transparent,
                      onTap: onYesTap,
                      text: context.tr('yesLbl'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
