import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:video_player/video_player.dart';

import 'package:pandeglangtrip_mobile/providers/tiket_destinasi_provider.dart';

import 'package:pandeglangtrip_mobile/widgets/media/video_destinasi_io.dart'
    if (dart.library.js_interop) 'package:pandeglangtrip_mobile/widgets/media/video_destinasi_web.dart'
    as sumber;

class VideoDestinasiPreview extends StatefulWidget {
  final Future<({Uint8List bytes, String mimeType})> Function() ambilVideo;

  const VideoDestinasiPreview({super.key, required this.ambilVideo});

  // Video yang sudah tersimpan di server.
  factory VideoDestinasiPreview.tersimpan({
    Key? key,
    required TiketDestinasiProvider provider,
    required int id,
  }) {
    return VideoDestinasiPreview(
      key: key,
      ambilVideo: () => provider.ambilVideo(id),
    );
  }

  // Video baru yang dipilih pengelola.
  factory VideoDestinasiPreview.berkas({Key? key, required PlatformFile file}) {
    return VideoDestinasiPreview(
      key: key,

      ambilVideo: () async {
        final bytes = await file.readAsBytes();

        final ekstensi = file.name.split('.').last.toLowerCase();

        if (bytes.isEmpty || bytes.lengthInBytes > 20 * 1024 * 1024) {
          throw Exception('Ukuran video tidak valid.');
        }

        if (ekstensi != 'mp4' && ekstensi != 'webm') {
          throw Exception('Format video tidak didukung.');
        }

        return (
          bytes: bytes,
          mimeType: ekstensi == 'webm' ? 'video/webm' : 'video/mp4',
        );
      },
    );
  }

  @override
  State<VideoDestinasiPreview> createState() => _VideoDestinasiPreviewState();
}

class _VideoDestinasiPreviewState extends State<VideoDestinasiPreview> {
  static const forest = Color(0xFF103C32);
  static const emerald = Color(0xFF147D60);
  static const gold = Color(0xFFDCC078);
  static const sage = Color(0xFFE5EFE8);
  static const muted = Color(0xFF718078);

  sumber.VideoSource? _source;

  bool _loading = false;

  String? _error;

  Future<void> _bersihkan(sumber.VideoSource source) async {
    try {
      await source.dispose();
    } catch (_) {
      // Pembersihan sumber video tidak mengganggu UI.
    }
  }

  Future<void> _muatVideo() async {
    if (_loading || _source != null) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    sumber.VideoSource? video;

    try {
      final data = await widget.ambilVideo();

      if (!mounted) return;

      video = await sumber.buatVideoSource(data.bytes, data.mimeType);

      await video.controller.initialize();

      if (!mounted) {
        await _bersihkan(video);
        return;
      }

      setState(() {
        _source = video;
      });
    } catch (e) {
      if (video != null) {
        await _bersihkan(video);
      }

      if (!mounted) return;

      setState(() {
        _error =
            'Video gagal dimuat. '
            'Periksa koneksi atau format video.';
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _putarAtauJeda() async {
    final controller = _source?.controller;

    if (controller == null) return;

    try {
      if (controller.value.isPlaying) {
        await controller.pause();
      } else {
        if (controller.value.position >= controller.value.duration) {
          await controller.seekTo(Duration.zero);
        }

        await controller.play();
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Video tidak dapat diputar.')),
      );
    }
  }

  String _formatDurasi(Duration durasi) {
    final menit = durasi.inMinutes.toString().padLeft(2, '0');

    final detik = durasi.inSeconds.remainder(60).toString().padLeft(2, '0');

    return '$menit:$detik';
  }

  @override
  void dispose() {
    final source = _source;

    if (source != null) {
      unawaited(_bersihkan(source));
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _source?.controller;

    if (controller == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(
          color: sage,

          borderRadius: BorderRadius.circular(16),
        ),

        child: Column(
          children: [
            if (_loading)
              const CircularProgressIndicator(color: emerald)
            else ...[
              const Icon(
                Icons.video_collection_outlined,
                color: forest,
                size: 40,
              ),

              const SizedBox(height: 10),

              if (_error != null)
                Text(
                  _error!,
                  textAlign: TextAlign.center,

                  style: const TextStyle(color: muted, fontSize: 12),
                ),

              const SizedBox(height: 10),

              FilledButton.icon(
                onPressed: _muatVideo,

                icon: const Icon(Icons.play_circle_outline),

                label: Text(_error != null ? 'Coba Lagi' : 'Pratinjau Video'),

                style: FilledButton.styleFrom(
                  backgroundColor: forest,
                  foregroundColor: gold,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),

      child: ColoredBox(
        color: forest,

        child: Column(
          children: [
            AspectRatio(
              aspectRatio: controller.value.aspectRatio > 0
                  ? controller.value.aspectRatio
                  : 16 / 9,

              child: VideoPlayer(controller),
            ),

            VideoProgressIndicator(
              controller,
              allowScrubbing: true,

              colors: const VideoProgressColors(
                playedColor: gold,
                bufferedColor: muted,
                backgroundColor: Color(0xFF28574C),
              ),
            ),

            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: controller,

              builder: (context, value, child) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),

                  child: Row(
                    children: [
                      IconButton(
                        tooltip: value.isPlaying ? 'Jeda' : 'Putar',

                        onPressed: _putarAtauJeda,

                        color: gold,

                        icon: Icon(
                          value.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                      ),

                      Text(
                        '${_formatDurasi(value.position)} / '
                        '${_formatDurasi(value.duration)}',

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),

                      const Spacer(),

                      IconButton(
                        tooltip: value.volume == 0
                            ? 'Aktifkan suara'
                            : 'Bisukan suara',

                        onPressed: () async {
                          await controller.setVolume(value.volume == 0 ? 1 : 0);
                        },

                        color: gold,

                        icon: Icon(
                          value.volume == 0
                              ? Icons.volume_off_outlined
                              : Icons.volume_up_outlined,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
