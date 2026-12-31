import 'package:flutter/material.dart';
import '../../features/quests/data/catalog.dart';
import '../../features/quests/data/quest_model.dart';

/// Stop order follows the reference swatches, from highlight to shadow.
enum ModePalette {
  summit('summit', [
    0xffffb45c,
    0xffff7d14,
    0xffb0502a,
    0xff33303c,
    0xff05070d,
  ], 0xff8d3814),
  north('north', [
    0xffb9ec8a,
    0xff80cd66,
    0xff3e9c55,
    0xff176239,
    0xff05231a,
  ], 0xff105832),
  violet('violet', [
    0xfff5ebff,
    0xffdbbcff,
    0xff894de3,
    0xff492285,
    0xff0d051f,
  ], 0xff6b32be),
  graphite('graphite', [
    0xfff4f5f7,
    0xffd5d8de,
    0xff81858d,
    0xff41444b,
    0xff111216,
  ], 0xff303238);

  const ModePalette(this.asset, this.stops, this.action);
  final String asset;
  final List<int> stops;
  final int action;
  Color get light => Color(stops[0]);
  Color get bright => Color(stops[1]);
  Color get mid => Color(stops[2]);
  Color get shade => Color(stops[3]);
  Color get deep => Color(stops[4]);
  Color get accent => Color(action);
  Color get highlight => this == violet ? bright : light;
  Color paper(bool dark) => dark
      ? Color.lerp(deep, shade, .23)!
      : Color.lerp(light, Colors.white, .88)!;
  String scene(bool dark) => dark ? '$asset-dark' : asset;
}

extension QuestPalette on QuestModel {
  ModePalette get illustrationPalette =>
      isActive ? ModePalette.graphite : board.palette;
}

extension BoardPalette on Board {
  ModePalette get palette => switch (this) {
    Board.everyday => ModePalette.summit,
    Board.islamic => ModePalette.north,
    Board.impact => ModePalette.violet,
  };
}
