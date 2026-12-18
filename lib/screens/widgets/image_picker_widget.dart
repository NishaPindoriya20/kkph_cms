import 'dart:io';

import 'package:image_picker/image_picker.dart';

class ImagePickerHelper {
  ImagePickerHelper._();

  static final ImagePicker _picker = ImagePicker();

  /// Pick a single image
  static Future<File?> pickSingleImage({
    ImageSource source = ImageSource.gallery,
    int imageQuality = 80,
  }) async {
    final image = await _picker.pickImage(
      source: source,
      imageQuality: imageQuality,
    );

    if (image == null) return null;

    return File(image.path);
  }

  /// Pick multiple images
  static Future<List<File>> pickMultipleImages({
    int imageQuality = 80,
  }) async {
    final images = await _picker.pickMultiImage(
      imageQuality: imageQuality,
    );

    return images.map((e) => File(e.path)).toList();
  }

  /// Pick a single video
  static Future<File?> pickVideo({
    int videoQuality = 80,
  }) async {
    final video = await _picker.pickVideo(
      source: ImageSource.gallery,
    );

    if (video == null) return null;

    return File(video.path);
  }
}
