// 영상 만들기 모델: 패롯 값·모델 이름 맞추기·기록 읽기·남은 보관 시간(정리 잡 반복 259).
//
// 초당 값 표는 `pricing_parity_test`가 서버와 맞췄다. 그 밖 — 1080p 값 고르기, 모델 별칭,
// 기록 읽기, 보관 시간 글 — 은 테스트가 없었다. 영상 만들기는 지금 꺼져 있지만
// (`kVideoStudioEnabled`), 켜는 날 패롯이 틀리면 돈이 어긋난다.
//
// - 값: 해상도별 초당 값 × 초, 0초 이하면 0, 모르는 모델은 Lite(서버와 같다)
// - 모델 별칭: 서버 `VEO_MODEL_ALIASES`와 같은 이름을 같은 모델로 맞춘다(읽기만)
// - 기록: 빈 영상 주소는 없음, uid가 없으면 저장 경로에서 꺼낸다(%인코딩 풀기)
// - 남은 시간: 운영자는 계속 보관, 기한 없으면 '정보 없음', 지났으면 0분, 시간·분·초 글
//
// 실행: flutter test test/features/content-studio/video/video_generation_models_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/operator_access.dart';
import 'package:parrokit/features/content-studio/video/domain/models/video_generation_models.dart';

VideoGenerationRecord _record({String uid = 'u1', DateTime? expiresAt}) =>
    VideoGenerationRecord.fromMap({
      'uid': uid,
      if (expiresAt != null) 'expiresAt': expiresAt.toIso8601String(),
    });

void main() {
  group('값', () {
    test('해상도별 초당 값 × 초', () {
      expect(veo31GenerationCost(modelId: veo31LiteModelId, durationSeconds: 8),
          11 * 8);
      expect(
          veo31GenerationCost(
              modelId: veo31FastModelId,
              durationSeconds: 8,
              resolution: veo31Resolution1080p),
          26 * 8);
      expect(veo31ModelById(veo31LiteModelId).costPerSecond('아무거나'), 11,
          reason: '1080p가 아니면 720p 값');
    });

    test('0초 이하면 0', () {
      expect(
          veo31GenerationCost(
              modelId: veo31StandardModelId, durationSeconds: 0),
          0);
      expect(
          veo31GenerationCost(
              modelId: veo31StandardModelId, durationSeconds: -3),
          0);
    });

    test('모르는 모델이나 없음은 Lite(서버도 Lite로 맞춘다)', () {
      expect(veo31ModelById('veo-9').id, veo31LiteModelId);
      expect(veo31ModelById(null).id, veo31LiteModelId);
      expect(veo31GenerationCost(modelId: 'veo-9', durationSeconds: 5), 55);
    });

    test('1080p는 8초로 묶인다', () {
      expect(veo31ResolutionRequiresEightSeconds(veo31Resolution1080p), isTrue);
      expect(veo31ResolutionRequiresEightSeconds(veo31Resolution720p), isFalse);
    });
  });

  test('모델 별칭이 서버 VEO_MODEL_ALIASES와 같다', () {
    final server = File('functions/src/contentStudioAi.ts').readAsStringSync();
    final block = RegExp(r'const VEO_MODEL_ALIASES[^=]*=\s*\{([\s\S]*?)\};')
        .firstMatch(server)!
        .group(1)!;
    final aliases = {
      for (final m in RegExp(r'"([^"]+)":\s*"([^"]+)"').allMatches(block))
        m.group(1)!: m.group(2)!,
    };
    expect(aliases, hasLength(7), reason: '서버 표 모양이 바뀌었다');
    aliases.forEach((alias, model) {
      expect(normalizeVeo31ModelId(alias), model, reason: alias);
    });
  });

  group('기록 읽기', () {
    test('칸을 읽고, 빈 영상 주소는 없음으로', () {
      final r = VideoGenerationRecord.fromMap({
        'uid': 'u1',
        'generationId': 'g1',
        'prompt': '바다',
        'modelId': veo31FastModelId,
        'aspectRatio': '16:9',
        'durationSeconds': 8.0,
        'status': 'done',
        'videoUrl': '',
        'createdAt': '2026-12-01T00:00:00.000',
        'updatedAt': DateTime(2026, 12, 2),
        'expiresAt': 'not a date',
        'ttlHours': 48.0,
      });
      expect([r.generationId, r.prompt, r.modelId, r.aspectRatio, r.status],
          ['g1', '바다', veo31FastModelId, '16:9', 'done']);
      expect(r.durationSeconds, 8);
      expect(r.videoUrl, isNull);
      expect(r.createdAt, DateTime(2026, 12, 1));
      expect(r.updatedAt, DateTime(2026, 12, 2));
      expect(r.expiresAt, isNull);
      expect(r.ttlHours, 48);
    });

    // 칸이 빠진 기록(정리 잡 반복 859). 위 테스트는 칸을 다 채워서, 빈 칸의
    // `?? ''`을 `?? 'x'`로 바꿔도 통과했다 - 그러면 칸 없는 옛 기록에 'x' 문구·
    // 모델·화면 비율·상태가 붙어, 상태 'x'는 만들기 중도 끝남도 아닌 것으로 보인다.
    test('칸이 빠진 기록은 빈 글·0초·없음으로 읽는다', () {
      final r = VideoGenerationRecord.fromMap(const <String, dynamic>{});
      expect(
          [r.uid, r.generationId, r.prompt, r.modelId, r.aspectRatio, r.status],
          ['', '', '', '', '', '']);
      expect(r.durationSeconds, 0);
      expect(r.videoUrl, isNull);
      expect([r.createdAt, r.updatedAt, r.expiresAt, r.ttlHours],
          [null, null, null, null]);
    });

    test('uid가 없으면 저장 경로에서 꺼낸다(%인코딩 풀기)', () {
      expect(
          VideoGenerationRecord.fromMap({
            'storagePath': 'users/naver%3Aabc/content-studio/videos/v.mp4',
          }).uid,
          'naver:abc');
      expect(
          VideoGenerationRecord.fromMap({
            'storage_path': 'users/u9/content-studio/videos/v.mp4',
          }).uid,
          'u9');
    });

    test('uid가 있으면 그것이 먼저, 모양이 다른 경로면 빈 글', () {
      expect(
          VideoGenerationRecord.fromMap({
            'uid': 'u1',
            'storagePath': 'users/u9/content-studio/videos/v.mp4',
          }).uid,
          'u1');
      expect(
          VideoGenerationRecord.fromMap({'storagePath': 'clips/u9/v.mp4'}).uid,
          '');
    });
  });

  group('남은 보관 시간', () {
    DateTime after(Duration d) => DateTime.now().add(d);

    test('운영자는 계속 보관, 기한 세기도 없다', () {
      final r = _record(
          uid: operatorUids.first, expiresAt: after(const Duration(hours: 1)));
      expect(r.isOperatorAccount, isTrue);
      expect(r.retentionLabel, '계속 보관');
      expect(r.hasExpiryCountdown, isFalse);
    });

    test('기한이 없으면 정보 없음, 지났으면 0분', () {
      expect(_record().retentionLabel, '보관 정보 없음');
      expect(_record().hasExpiryCountdown, isFalse);
      final past = _record(expiresAt: after(const Duration(minutes: -5)));
      expect(past.retentionLabel, '남은 시간 0분');
      expect(past.hasExpiryCountdown, isTrue);
    });

    test('시간·분·초 글', () {
      String label(Duration d) => _record(expiresAt: after(d)).retentionLabel;
      expect(label(const Duration(hours: 2, minutes: 30, seconds: 30)),
          '남은 시간 2시간 30분');
      expect(label(const Duration(hours: 3, seconds: 30)), '남은 시간 3시간');
      expect(label(const Duration(minutes: 45, seconds: 30)), '남은 시간 45분');
      expect(
          label(const Duration(seconds: 40, milliseconds: 500)), '남은 시간 40초');
    });
  });
}
