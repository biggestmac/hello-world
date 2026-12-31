import 'dart:typed_data';
import 'dart:ui' as ui;

// Encode a new raster from decoded pixels. No camera metadata or file names
// are copied to the journal.
Future<Uint8List> preparePhoto(Uint8List bytes) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  try {
    final info = await ui.ImageDescriptor.encoded(buffer);
    try {
      if (info.width * info.height > 64000000) throw const FormatException();
      final landscape = info.width >= info.height;
      final codec = await info.instantiateCodec(
        targetWidth: landscape && info.width > 1024 ? 1024 : null,
        targetHeight: !landscape && info.height > 1024 ? 1024 : null,
      );
      try {
        final frame = await codec.getNextFrame();
        try {
          final png = await frame.image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (png == null) throw const FormatException();
          return png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes);
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } finally {
      info.dispose();
    }
  } finally {
    buffer.dispose();
  }
}

void releasePickerUrl(String path) {}
