import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

class VideoSource {
  final VideoPlayerController controller;
  final Directory directory;

  VideoSource(this.controller, this.directory);

  Future<void> dispose() async {
    try {
      await controller.dispose();
    } finally {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    }
  }
}

Future<VideoSource> buatVideoSource(Uint8List bytes, String mimeType) async {
  if (!Platform.isAndroid && !Platform.isIOS && !Platform.isMacOS) {
    throw UnsupportedError('Pemutar video belum mendukung perangkat ini.');
  }

  final temporary = await getTemporaryDirectory();

  final directory = await temporary.createTemp('pandeglangtrip_video_');

  try {
    final ekstensi = mimeType == 'video/webm' ? 'webm' : 'mp4';

    final file = File('${directory.path}/video.$ekstensi');

    await file.writeAsBytes(bytes);

    return VideoSource(VideoPlayerController.file(file), directory);
  } catch (_) {
    await directory.delete(recursive: true);
    rethrow;
  }
}
