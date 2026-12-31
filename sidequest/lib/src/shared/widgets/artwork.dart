import 'dart:typed_data';
import 'package:flutter/painting.dart';

ImageProvider artwork(String asset) => AssetImage(asset);

ImageProvider photoImage(Uint8List bytes) => MemoryImage(bytes);
