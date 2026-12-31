import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'photo_native.dart' if (dart.library.js_interop) 'photo_web.dart';

const photoBoxName = 'quest-photos.v1';
const _pendingKey = 'picker.quest.v1';

class PhotoProblem implements Exception {
  const PhotoProblem(this.message);
  final String message;
}

// Only successfully decoded and re-encoded still images can authorize a finish.
class QuestPhoto {
  QuestPhoto._(Uint8List bytes) : bytes = bytes.asUnmodifiableView();
  final Uint8List bytes;
  static const maxBytes = 20 * 1024 * 1024;

  static Future<QuestPhoto> fromFile(XFile file) async {
    try {
      if (await file.length() > maxBytes) {
        throw const PhotoProblem('Choose a photo under 20 MB.');
      }
      final raw = await file.readAsBytes();
      if (raw.length < 12 || raw.length > maxBytes) {
        throw const FormatException();
      }
      final tag = String.fromCharCodes(raw, 4, 12);
      if (!((raw[0] == 0xff && raw[1] == 0xd8 && raw[2] == 0xff) ||
          (raw[0] == 0x89 && raw[1] == 80 && raw[2] == 78 && raw[3] == 71) ||
          tag.endsWith('WEBP') ||
          const [
            'ftypheic',
            'ftypheix',
            'ftypmif1',
            'ftypavif',
          ].contains(tag))) {
        throw const FormatException();
      }
      final clean = await preparePhoto(raw);
      if (clean.isEmpty) throw const FormatException();
      return QuestPhoto._(clean);
    } on PhotoProblem {
      rethrow;
    } catch (_) {
      throw const PhotoProblem(
        'Couldn’t open this image. Try a JPEG, PNG or WebP photo.',
      );
    } finally {
      releasePickerUrl(file.path);
    }
  }
}

final photoPickerProvider = Provider((_) => QuestPhotoPicker());

class QuestPhotoPicker {
  bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool get hasCamera =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;

  Future<QuestPhoto?> pick(String questId, ImageSource source) async {
    final stats = Hive.box('stats');
    if (_android) await stats.put(_pendingKey, questId);
    try {
      // On web, keep the picker call inside the initiating tap. Browsers
      // will block a file dialog opened after an asynchronous operation.
      final file = await ImagePicker().pickImage(
        source: source,
        requestFullMetadata: false,
        maxWidth: kIsWeb ? null : 1600,
        maxHeight: kIsWeb ? null : 1600,
        imageQuality: kIsWeb ? null : 90,
      );
      if (file == null) return null;
      return await QuestPhoto.fromFile(file);
    } on PlatformException catch (e) {
      if (e.code.contains('denied') || e.code.contains('restricted')) {
        throw PhotoProblem(
          source == ImageSource.camera
              ? 'Camera access is off. Choose a photo or allow camera access in Settings.'
              : 'Photo access is off. Allow access in Settings or take a new photo.',
        );
      }
      throw const PhotoProblem(
        'Couldn’t open the picker. Try a different photo source.',
      );
    } finally {
      if (_android) await stats.delete(_pendingKey);
    }
  }

  // Android may reclaim the app while the camera is open. Return to review
  // only for the same quest. Recovery can never award XP by itself.
  Future<({String id, QuestPhoto photo})?> recover() async {
    if (!_android) return null;
    final stats = Hive.box('stats');
    final id = stats.get(_pendingKey);
    if (id is! String) return null;
    try {
      final lost = await ImagePicker().retrieveLostData();
      if (lost.exception != null) throw lost.exception!;
      final file = lost.files?.firstOrNull;
      if (file == null) return null;
      return (id: id, photo: await QuestPhoto.fromFile(file));
    } finally {
      await stats.delete(_pendingKey);
    }
  }
}
