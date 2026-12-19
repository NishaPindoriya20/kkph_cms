import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

class CustomCircularProgressIndicator extends StatelessWidget {
  const CustomCircularProgressIndicator({super.key, this.color, this.strokeWidth, this.widthAndHeight});
  final Color? color;
  final double? strokeWidth;
  final double? widthAndHeight;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: widthAndHeight ?? 30,
        width: widthAndHeight ?? 30,
        child: Platform.isAndroid
            ? CircularProgressIndicator(color: color ?? Theme.of(context).colorScheme.onPrimary, backgroundColor: Colors.transparent, strokeWidth: 1.5)
            : CupertinoActivityIndicator(color: color ?? Theme.of(context).colorScheme.onPrimary),
      ),
    );
  }
}
