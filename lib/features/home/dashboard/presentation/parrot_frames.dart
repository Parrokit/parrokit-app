import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// 대시보드 앵무새 그림. GIF의 칸을 미리 모두 풀어 두고, 흐른 시간에 맞는
/// 칸을 돌려준다. 전에는 눈 깜빡임 세 칸을 이어 붙인 PNG 시트를 직접
/// 잘라 썼는데, 새 그림이 GIF로 와서 칸 나누기를 GIF에 맡긴다.
class ParrotFrames {
  ParrotFrames(this.frames, this.durationsMs)
      : totalMs = durationsMs.fold(0, (sum, ms) => sum + ms);

  final List<ui.Image> frames;
  final List<int> durationsMs;
  final int totalMs;

  static const assetPath = 'assets/characters/new_parrot/parrot_character.gif';

  /// 그림을 읽지 못하면 null. 앵무새 없이 둥지만 그린다.
  static Future<ParrotFrames?> load([String path = assetPath]) async {
    try {
      final bytes = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
      try {
        final frames = <ui.Image>[];
        final durations = <int>[];
        for (var i = 0; i < codec.frameCount; i++) {
          final frame = await codec.getNextFrame();
          frames.add(frame.image);
          final ms = frame.duration.inMilliseconds;
          durations.add(ms <= 0 ? 100 : ms);
        }
        if (frames.isEmpty) return null;
        return ParrotFrames(frames, durations);
      } finally {
        codec.dispose();
      }
    } catch (_) {
      return null;
    }
  }

  ui.Image frameAt(double elapsedMs) {
    if (frames.length == 1 || totalMs <= 0) return frames.first;
    var t = elapsedMs % totalMs;
    for (var i = 0; i < frames.length; i++) {
      t -= durationsMs[i];
      if (t < 0) return frames[i];
    }
    return frames.last;
  }

  void dispose() {
    for (final image in frames) {
      image.dispose();
    }
  }
}
