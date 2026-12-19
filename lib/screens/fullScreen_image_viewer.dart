import 'package:complain_management/widgets/custom_image_widget.dart';
import 'package:material_ui/material_ui.dart';

class FullScreenImageViewer extends StatefulWidget {
  const FullScreenImageViewer({
    required this.images,
    required this.initialIndex,
    super.key,
  });
  final List<String> images;
  final int initialIndex;

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
  static Route<dynamic>? route(RouteSettings settings) {
    final args = settings.arguments! as Map<String, dynamic>;
    return MaterialPageRoute(
      builder: (_) => FullScreenImageViewer(
        images: List<String>.from(args['images'] as List),
        initialIndex: args['initialIndex'] as int,
      ),
    );
  }
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  late PageController _controller;

  late ValueNotifier<int> _currentIndexNotifier;

  @override
  void initState() {
    super.initState();

    _currentIndexNotifier = ValueNotifier<int>(widget.initialIndex);

    _controller = PageController(
      initialPage: _currentIndexNotifier.value,
    );
  }

  @override
  void dispose() {
    _currentIndexNotifier.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder<int>(
          valueListenable: _currentIndexNotifier,
          builder: (context, currentIndex, _) {
            return Text('${currentIndex + 1}/${widget.images.length}');
          },
        ),
      ),

      body: PageView.builder(
        controller: _controller,
        itemCount: widget.images.length,
        onPageChanged: (index) {
          _currentIndexNotifier.value = index;
        },
        itemBuilder: (context, index) {
          return Center(
            child: CustomImageWidget(
              imagePath: widget.images[index],
              fit: BoxFit.contain,
              //height: context.height,
            ),
          );
        },
      ),
    );
  }
}
