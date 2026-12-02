// '권한 없음' 안내 글을 한 곳에서(정리 잡 반복 290).
//
// 서버 규칙이 막았을 때(로그인이 풀렸거나 남의 것을 건드렸을 때) 보여 줄 말이 커뮤니티
// (`communityErrorText`)와 음성 만들기(`ttsErrorText`)에 글자까지 같게 따로 적혀 있었다. 한쪽만 고치면
// 같은 일에 다른 말이 뜬다. 반복 290에서 `permissionDeniedMessage`(`network_error.dart`, `offlineMessage`
// 옆)로 모았다 — 글은 그대로다.
//
// 실행: flutter test test/core/shared/permission_denied_message_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/network_error.dart';
import 'package:parrokit/features/community/shared/presentation/community_error_text.dart';
import 'package:parrokit/features/content-studio/tts/presentation/tts_error_text.dart';

void main() {
  test('글은 그대로다', () {
    expect(permissionDeniedMessage, '지금은 할 수 없어요. 로그인 상태를 확인하고 다시 해 주세요.');
  });

  test('커뮤니티와 음성 만들기가 같은 말을 쓴다', () {
    for (final error in [
      Exception('[cloud_firestore/permission-denied] no'),
      Exception('unauthenticated'),
    ]) {
      for (final job in CommunityJob.values) {
        expect(communityErrorText(job, error), permissionDeniedMessage,
            reason: '$job');
      }
      expect(ttsErrorText(error), permissionDeniedMessage);
    }
  });

  test('lib에서 그 글을 손으로 적는 곳은 한 곳뿐', () {
    final owners = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => f.readAsStringSync().contains('로그인 상태를 확인하고 다시 해 주세요'))
        .map((f) => f.path)
        .toList();
    expect(owners, ['lib/core/shared/utils/network_error.dart']);
  });
}
