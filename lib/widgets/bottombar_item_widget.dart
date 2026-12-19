import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';

class BottomNavItem {
  BottomNavItem({required this.activeImageUrl, required this.disableImageUrl, required this.title});
  final String title;
  final String activeImageUrl;
  final String disableImageUrl;
}

class BottomNavItemContainer extends StatefulWidget {
  const BottomNavItemContainer({
    required this.boxConstraints,
    required this.currentIndex,
    required this.bottomNavItem,
    required this.animationController,
    required this.onTap,
    required this.index,
    super.key,
  });
  final BoxConstraints boxConstraints;
  final int index;
  final int currentIndex;
  final AnimationController animationController;
  final BottomNavItem bottomNavItem;
  final void Function(int) onTap;

  @override
  State<BottomNavItemContainer> createState() => _BottomNavItemContainerState();
}

class _BottomNavItemContainerState extends State<BottomNavItemContainer> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashColor: Colors.transparent,
      onTap: () async {
        widget.onTap(widget.index);
      },
      child: SizedBox(
        //color: Colors.teal,
        width: widget.boxConstraints.maxWidth * 0.2,
        height: widget.boxConstraints.maxHeight,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(4.sp(context)),
                //   color: Colors.amber,
                height: widget.boxConstraints.maxHeight * 0.5,
                width: widget.boxConstraints.maxWidth * 0.08,
                child: FittedBox(
                  child: AnimatedScale(
                    scale: widget.index == widget.currentIndex ? 1.2 : 1.0,
                    duration: const Duration(milliseconds: 250),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      transform: Matrix4.translationValues(0, widget.index == widget.currentIndex ? -4 : 0, 0),
                      child: SvgPicture.asset(
                        widget.index == widget.currentIndex ? widget.bottomNavItem.activeImageUrl : widget.bottomNavItem.disableImageUrl,
                        colorFilter: ColorFilter.mode(Theme.of(context).colorScheme.primary, BlendMode.srcIn),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: widget.boxConstraints.maxHeight * 0.04),
              Text(
                context.tr(widget.bottomNavItem.title),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5.sp(context),
                  color: widget.index == widget.currentIndex ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                  fontWeight: widget.index == widget.currentIndex ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
