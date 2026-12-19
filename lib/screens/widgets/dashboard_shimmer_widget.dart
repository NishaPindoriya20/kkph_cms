import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/custom_shimmer_widget.dart';

import 'package:material_ui/material_ui.dart';

class DashboardShimmerWidget extends StatelessWidget {
  const DashboardShimmerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomShimmer(
                  height: 22.sp(context),
                  width: 180.sp(context),
                ),
                SizedBox(height: 8.sp(context)),
                CustomShimmer(
                  height: 15.sp(context),
                  width: 140.sp(context),
                ),
              ],
            ),

            // Top Right Icon Button
          ],
        ),
        SizedBox(height: 15.sp(context)),
        Expanded(
          child: ListView.builder(
            itemCount: 5,
            itemBuilder: (context, index) {
              return Container(
                margin: EdgeInsets.only(bottom: 16.sp(context)),
                padding: EdgeInsets.all(16.sp(context)),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(18.sp(context)),
                  border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
                ),
                child: Row(
                  children: [
                    CustomShimmer.circle(size: 42.sp(context)),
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
                    SizedBox(width: 12.sp(context)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
