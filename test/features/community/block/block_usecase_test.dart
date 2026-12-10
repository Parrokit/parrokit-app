// 차단 usecase 두 갈래(닉네임·uid)가 같은 규칙으로 막는지(정리 잡 반복 294).
//
// 전에는 두 갈래가 '못 찾음 → null, 나 자신 → 던짐, 이미 막았으면 건너뜀'을
// 따로 적었다. 한쪽만 바뀌면 그 길로만 다르게 막힌다. 두 갈래를 같은 표로
// 돌려 본다.
//
// 실행: flutter test test/features/community/block/block_usecase_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/block/domain/entities/blocked_user.dart';
import 'package:parrokit/features/community/block/domain/repositories/block_repository.dart';
import 'package:parrokit/features/community/block/domain/usecases/block_user_usecase.dart';
import 'package:parrokit/features/community/block/domain/usecases/unblock_user_usecase.dart';

class _Repo implements BlockRepository {
  /// 닉네임·uid가 가리키는 사람. 없으면 못 찾은 것.
  final Map<String, String> people = {
    '철수': 'u2',
    'u2': 'u2',
    '나': 'me',
    'me': 'me',
    '빈칸': '',
    'blank': '',
  };
  final blocked = <(String, String)>[];
  final unblocked = <(String, String)>[];

  @override
  Future<String?> resolveUserIdByDisplayName(String displayName) async =>
      people[displayName];

  @override
  Future<String?> resolveUserIdByUid(String uid) async => people[uid];

  @override
  Future<void> blockUser(
          {required String uid, required String blockedUserId}) async =>
      blocked.add((uid, blockedUserId));

  @override
  Future<void> unblockUser(
          {required String uid, required String blockedUserId}) async =>
      unblocked.add((uid, blockedUserId));

  @override
  Future<List<BlockedUser>> loadBlockedUsers(List<String> ids) async => [];
}

void main() {
  late _Repo repo;
  late BlockUserUseCase useCase;

  setUp(() {
    repo = _Repo();
    useCase = BlockUserUseCase(repo);
  });

  // 같은 사람을 닉네임과 uid로 가리킨다.
  final ways = <String,
      Future<String?> Function(BlockUserUseCase, String, List<String>)>{
    '닉네임으로': (u, who, ids) => u.executeByDisplayName(
        uid: 'me', blockedUserIds: ids, displayName: who),
    'uid로': (u, who, ids) =>
        u.executeByUid(uid: 'me', blockedUserIds: ids, blockedUserId: who),
  };
  const names = {
    '닉네임으로': (found: '철수', self: '나', blank: '빈칸'),
    'uid로': (found: 'u2', self: 'me', blank: 'blank'),
  };

  ways.forEach((way, call) {
    final n = names[way]!;
    group('$way 차단', () {
      test('찾으면 서버에 쓰고 그 id를 돌려준다', () async {
        expect(await call(useCase, n.found, const []), 'u2');
        expect(repo.blocked, [('me', 'u2')]);
      });

      test('이미 막았으면 서버에 또 쓰지 않는다', () async {
        expect(await call(useCase, n.found, const ['u2']), 'u2');
        expect(repo.blocked, isEmpty);
      });

      test('못 찾으면 null이고 쓰지 않는다', () async {
        expect(await call(useCase, 'ghost', const []), isNull);
        expect(await call(useCase, n.blank, const []), isNull);
        expect(repo.blocked, isEmpty);
      });

      test('나 자신이면 그 말로 던지고 쓰지 않는다', () async {
        await expectLater(
          call(useCase, n.self, const []),
          throwsA(isA<Exception>().having((e) => e.toString(), 'message',
              contains('자기 자신은 차단할 수 없습니다.'))),
        );
        expect(repo.blocked, isEmpty);
      });
    });
  });

  test('두 갈래는 같은 꼬리를 부르고 따로 적지 않는다', () {
    final code = File(
            'lib/features/community/block/domain/usecases/block_user_usecase.dart')
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
    expect('_blockResolved('.allMatches(code).length, 3,
        reason: '선언 하나와 두 갈래의 부름');
    expect('_repository.blockUser('.allMatches(code).length, 1);
    expect("'자기 자신은 차단할 수 없습니다.'".allMatches(code).length, 1);
  });

  group('차단 풀기', () {
    test('서버에 쓰고 그 id를 돌려준다', () async {
      final u = UnblockUserUseCase(repo);
      expect(await u.execute(uid: 'me', blockedUserId: 'u2'), 'u2');
      expect(repo.unblocked, [('me', 'u2')]);
    });

    test('빈 id면 던지고 쓰지 않는다', () async {
      final u = UnblockUserUseCase(repo);
      await expectLater(
          u.execute(uid: 'me', blockedUserId: ''), throwsA(isA<Exception>()));
      expect(repo.unblocked, isEmpty);
    });
  });
}
