import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:web/web.dart' as web;

void releasePickerUrl(String path) {
  if (path.startsWith('blob:')) web.URL.revokeObjectURL(path);
}

// Use the browser's orientation-aware decoder, even without WebGL. The
// re-encoded image contains no EXIF, GPS coordinates or original filename.
Future<Uint8List> preparePhoto(Uint8List bytes) async {
  final url = web.URL.createObjectURL(web.Blob([bytes.toJS].toJS));
  try {
    final image = web.HTMLImageElement()..src = url;
    await image.decode().toDart;
    final width = image.naturalWidth, height = image.naturalHeight;
    if (width <= 0 || height <= 0 || width * height > 64000000) {
      throw const FormatException();
    }
    final scale = math.min(1.0, 1024 / math.max(width, height));
    final canvas = web.HTMLCanvasElement()
      ..width = math.max(1, (width * scale).round())
      ..height = math.max(1, (height * scale).round());
    final context = canvas.getContext('2d') as web.CanvasRenderingContext2D;
    context.fillStyle = '#ffffff'.toJS;
    context.fillRect(0, 0, canvas.width, canvas.height);
    context.drawImage(image, 0, 0, canvas.width, canvas.height);
    final result = Completer<web.Blob?>();
    canvas.toBlob(
      ((web.Blob? blob) => result.complete(blob)).toJS,
      'image/jpeg',
      0.87.toJS,
    );
    final blob = await result.future;
    if (blob == null) throw const FormatException();
    return (await blob.arrayBuffer().toDart).toDart.asUint8List();
  } finally {
    web.URL.revokeObjectURL(url);
  }
}
