// 자막 만드는 중에도 저장이 왜 안 되는지 적는다(5차 318).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/captioning/domain/models/clip_form_data.dart';
import 'package:parrokit/features/content-studio/captioning/domain/validators/clip_validator.dart';

void main() {
  test('자막 만드는 중 안내는 무엇을 기다리는지 말한다', () {
    expect(ClipValidator.sttRunningMessage, contains('자막'));
    expect(ClipValidator.sttRunningMessage, contains('저장'));
  });

  test('화면이 그 말을 쓴다', () {
    // 전에는 isSttProcessing일 때 단추만 꺼지고 아래 글이 없었다.
    final code = File(
            'lib/features/content-studio/captioning/presentation/screens/captioning_screen.dart')
        .readAsStringSync()
        .replaceAll(RegExp(r'\s+'), ' ');
    expect(code, contains('vm.isSttProcessing ? ClipValidator.sttRunningMessage'));
    expect(code, contains("ValueKey('save-blocked-reason')"));
  });

  test('막는 까닭은 빠진 것부터 차례로 말한다', () {
    expect(
        ClipValidator.blockedReason(filePath: '', folder: '', title: ''),
        ClipValidator.noFileMessage);
    expect(
        ClipValidator.blockedReason(
            filePath: '/tmp/a.mp4', folder: '', title: ''),
        isNot(ClipValidator.noFileMessage));
    expect(
        ClipValidator.blockedReason(
            filePath: '/tmp/a.mp4', folder: '일상', title: '제목'),
        isNull,
        reason: '구간을 주지 않으면 구간은 보지 않는다');
  });

  // 영상 길이를 아직 모르면(0) 구간으로 막지 않는다(정리 잡 반복 938). `durationMs <= 0`을
  // `< 0`으로 바꿔도 통과했다 - 바뀌면 **영상 길이를 읽기 전에는 멀쩡한 구간도 '영상보다
  // 길다'로 막혀 저장 단추가 꺼진다.** 길이를 알면 구간까지 보는 것도 함께 본다.
  test('영상 길이를 모를 때(0)는 구간으로 막지 않는다', () {
    const segment = SegmentInput(
        start: '00:00.000',
        end: '00:02.000',
        original: 'hi',
        pron: '하이',
        ko: '안녕');
    String? reason(int durationMs) => ClipValidator.blockedReason(
          filePath: '/v.mp4',
          folder: '폴더',
          title: '제목',
          segments: const [segment],
          durationMs: durationMs,
        );
    expect(reason(0), isNull);
    expect(reason(1000), isNotNull, reason: '길이를 알면 영상보다 긴 구간은 막는다');
    expect(reason(5000), isNull);
  });
}
