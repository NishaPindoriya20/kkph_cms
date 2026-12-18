import 'package:youtube_explode_dart/youtube_explode_dart.dart';

// ignore: avoid_classes_with_only_static_members
/// Resolves a video source into a directly playable URL.
///
/// Kept separate from the player so the YouTube logic stays isolated and the
/// pure URL/asset paths have no dependency on [YoutubeExplode].
class SourceResolver {
  /// Resolves a YouTube video id (or full URL) into a playable stream URL.
  ///
  /// Prefers a muxed (video + audio) stream; falls back to the highest
  /// resolution video-only mp4. Throws [SourceResolveException] when nothing
  /// playable is found, and rethrows network/parse failures wrapped the same way.
  static Future<String> resolveYoutube(String idOrUrl) async {
    final yt = YoutubeExplode();
    try {
      final manifest = await yt.videos.streamsClient.getManifest(idOrUrl);

      final muxed = manifest.muxed;
      if (muxed.isNotEmpty) {
        return muxed.withHighestBitrate().url.toString();
      }

      final mp4 = manifest.videoOnly.where((s) => s.container.name == 'mp4').toList()..sort((a, b) => b.videoResolution.compareTo(a.videoResolution));
      if (mp4.isNotEmpty) {
        return mp4.first.url.toString();
      }

      throw const SourceResolveException('No playable stream found.');
    } on SourceResolveException {
      rethrow;
    } catch (e) {
      throw SourceResolveException('Could not load YouTube video.\n$e');
    } finally {
      yt.close();
    }
  }
}

/// Thrown when a source cannot be resolved into a playable URL.
class SourceResolveException implements Exception {
  const SourceResolveException(this.message);
  final String message;

  @override
  String toString() => message;
}
