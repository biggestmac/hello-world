import 'dart:async';
import 'dart:js_interop';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:web/web.dart' as web;

final bool _useRaster = _needsRaster();

bool _needsRaster() {
  final canvas = web.HTMLCanvasElement();
  final gl = canvas.getContext('webgl2') ?? canvas.getContext('webgl');
  return gl == null;
}

ImageProvider artwork(String asset) =>
    _useRaster ? _RasterAsset(asset) : AssetImage(asset);

ImageProvider photoImage(Uint8List bytes) =>
    _useRaster ? _RasterAsset.photo(bytes) : MemoryImage(bytes);

// CanvasKit can render the rest of the app in software, but texture-backed
// browser images may paint blank when WebGL is disabled. Decode each local
// asset into a CPU image once and let Flutter's normal image cache own it.
class _RasterAsset extends ImageProvider<Object> {
  const _RasterAsset(this.asset) : bytes = null;
  const _RasterAsset.photo(this.bytes) : asset = null;
  final String? asset;
  final Uint8List? bytes;
  @override
  Future<Object> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(bytes ?? 'raster:$asset');

  @override
  ImageStreamCompleter loadImage(Object key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(_load());

  Future<ImageInfo> _load() async {
    final local = this.bytes;
    final src = local == null
        ? 'assets/$asset'
        : web.URL.createObjectURL(web.Blob([local.toJS].toJS));
    final image = web.HTMLImageElement()..src = src;
    try {
      await image.decode().toDart;
    } finally {
      if (local != null) web.URL.revokeObjectURL(src);
    }
    final width = image.naturalWidth, height = image.naturalHeight;
    final canvas = web.HTMLCanvasElement()
      ..width = width
      ..height = height;
    final context = canvas.getContext('2d') as web.CanvasRenderingContext2D;
    context.drawImage(image, 0, 0);
    final data = context.getImageData(0, 0, width, height).data.toDart;
    final bytes = Uint8List.view(data.buffer, data.offsetInBytes, data.length);
    // Browser canvas reads straight alpha. Flutter expects premultiplied RGBA.
    for (var i = 0; i < bytes.length; i += 4) {
      final a = bytes[i + 3];
      if (a == 255 || a == 0) continue;
      for (var channel = i; channel < i + 3; channel++) {
        bytes[channel] = (bytes[channel] * a + 127) ~/ 255;
      }
    }
    final result = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      bytes,
      width,
      height,
      ui.PixelFormat.rgba8888,
      result.complete,
    );
    return ImageInfo(
      image: await result.future.timeout(const Duration(seconds: 10)),
    );
  }
}
