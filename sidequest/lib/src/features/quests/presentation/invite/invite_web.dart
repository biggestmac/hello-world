import 'dart:js_interop';
import '../../data/quest_model.dart';
import '../../data/catalog.dart';

@JS('sidequestPreview')
external JSPromise<JSBoolean> _preview(
  JSString title,
  JSString description,
  JSString group,
  JSString topic,
  JSBoolean dark,
  JSBoolean reduceMotion,
  JSNumber intensity,
  JSBoolean islamic,
);

// The web sheet is optional. Validation, creation and persistence all stay in Dart.
Future<bool?> previewLink(
  QuestModel quest,
  bool dark,
  bool reduceMotion,
  double intensity,
) async {
  try {
    return (await _preview(
      quest.title.toJS,
      quest.description.toJS,
      quest.group.toJS,
      quest.topic.toJS,
      dark.toJS,
      reduceMotion.toJS,
      intensity.toJS,
      quest.islamic.toJS,
    ).toDart).toDart;
  } catch (_) {
    return null;
  }
}
