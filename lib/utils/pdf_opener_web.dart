import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

Future<String> openPdfBytes(Uint8List bytes, String filename) async {
  final blob = web.Blob(
    <JSUint8Array>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'application/pdf'),
  );
  final url = web.URL.createObjectURL(blob);

  final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
  anchor.href = url;
  anchor.download = filename;
  anchor.target = '_blank';
  anchor.rel = 'noopener';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();

  // Fallback untuk Safari iOS: buka di tab baru agar E-Ticket PDF langsung tampil.
  web.window.open(url, '_blank');

  Future<void>.delayed(const Duration(seconds: 30), () {
    web.URL.revokeObjectURL(url);
  });

  return filename;
}
