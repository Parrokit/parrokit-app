// 열려는 클립이 없을 때 플레이어가 하는 말은 한 곳에서 꺼낸다(정리 잡 반복 397).
//
// 뷰모델(서버·기기에서 못 찾았을 때)과 화면(클립이나 구간이 비었을 때)이 같은
// 글을 따로 적고 있었다. 뷰모델이 그 말을 내는 길은
// `clip_player_view_model_state_test`가 이미 돌린다.
//
// 실행: flutter test test/features/player/clip_not_found_message_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/collection/clip/player/presentation/clip_player_view_model.dart';

void main() {
  test('말은 그대로다', () {
    expect(clipNotFoundMessage, '클립을 찾을 수 없어요.');
  });

  test('lib 어디에도 이 말을 손으로 적은 곳이 없다', () {
    final handWritten = <String>[];
    var users = 0;
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final lines = entity
          .readAsLinesSync()
          .where((line) => !line.trimLeft().startsWith('//'));
      for (final line in lines) {
        if (line.contains("'클립을 찾을 수 없어요.'") &&
            !line.contains('const String clipNotFoundMessage')) {
          handWritten.add(entity.path);
        }
        if (line.contains('clipNotFoundMessage') &&
            !line.contains('const String clipNotFoundMessage')) {
          users++;
        }
      }
    }
    expect(handWritten, isEmpty);
    expect(users, greaterThanOrEqualTo(2), reason: '뷰모델과 화면');
  });

  test('플레이어 화면과 뷰모델이 그 이름을 쓴다', () {
    const dir = 'lib/features/collection/clip/player/presentation';
    expect(File('$dir/clip_player_screen.dart').readAsStringSync(),
        contains('Text(clipNotFoundMessage)'));
    expect(File('$dir/clip_player_view_model.dart').readAsStringSync(),
        contains('_errorMessage = clipNotFoundMessage;'));
  });
}
