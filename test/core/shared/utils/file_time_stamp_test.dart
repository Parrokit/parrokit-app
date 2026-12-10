// 파일 이름의 시각 도장을 한 곳에서 만든다(정리 잡 반복 325).
//
// 백업·음성·문장단어 파일 이름이 "같은 꼴로 맞춘다"면서 같은 세 줄을 따로
// 적고 있었다.
//
// 실행: flutter test test/core/shared/utils/file_time_stamp_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/study_file_name.dart';
import 'package:parrokit/core/infrastructure/services/backup_file_name.dart';
import 'package:parrokit/core/shared/utils/file_time_stamp.dart';
import 'package:parrokit/features/content-studio/tts/presentation/tts_file_name.dart';

void main() {
  test('연월일_시분초, 한 자리 수는 0을 채운다', () {
    expect(fileTimeStamp(DateTime(2026, 11, 17, 12, 44, 0)), '20261117_124400');
    expect(fileTimeStamp(DateTime(2026, 1, 5, 3, 7, 9)), '20260105_030709');
  });

  test('세 파일 이름이 전과 같은 글이고 같은 도장을 쓴다', () {
    final at = DateTime(2026, 1, 5, 3, 7, 9);
    expect(backupFileName(at), 'Parrokit_백업_20260105_030709.zip');
    expect(ttsFileName(at), 'Parrokit_음성_20260105_030709');
    expect(studyFileName(at), 'Parrokit_문장단어_20260105_030709.json');
    // 만든 백업 이름을 찌꺼기 알아보기가 알아본다.
    expect(isBackupFileName(backupFileName(at)), isTrue);
  });

  test('세 곳이 도장을 따로 짓지 않는다', () {
    for (final path in [
      'lib/core/content/study_file_name.dart',
      'lib/core/infrastructure/services/backup_file_name.dart',
      'lib/features/content-studio/tts/presentation/tts_file_name.dart',
    ]) {
      final code = File(path).readAsStringSync();
      expect(code, contains('fileTimeStamp(now)'), reason: path);
      expect(code, isNot(contains('padLeft')), reason: path);
    }
  });
}
