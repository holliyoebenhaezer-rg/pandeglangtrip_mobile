import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;
import 'package:video_player/video_player.dart';

class VideoSource {
  final VideoPlayerController controller;
  final String objectUrl;

  VideoSource(this.controller, this.objectUrl);

  Future<void> dispose() async {
    try {
      await controller.dispose();
    } finally {
      web.URL.revokeObjectURL(objectUrl);
    }
  }
}

Future<VideoSource> buatVideoSource(Uint8List bytes, String mimeType) async {
  final blob = web.Blob(
    <JSAny>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );

  final url = web.URL.createObjectURL(blob);

  try {
    return VideoSource(VideoPlayerController.networkUrl(Uri.parse(url)), url);
  } catch (_) {
    web.URL.revokeObjectURL(url);
    rethrow;
  }
}
