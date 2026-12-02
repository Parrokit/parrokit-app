// 사람 모델(AppUser): 쓸 수 있는 패롯, 고쳐 만들기, JSON 오가기, 같음(정리 잡 반복 241).
//
// `data/models/user.dart`는 92줄 중 34줄이 안 돌았다(재화 더하기, 같음·해시, 글 꼴).
// 옛 coins 칸은 `coins_to_parrots_migration_test.dart`, 시간 읽기 일부는 `parsed_time_test.dart`가 묶었다.
//
// 묶는 약속:
// - 쓸 수 있는 패롯 = 보통 + 구독(`coins`도 같은 값)
// - 더하기는 새 사람을 돌려주고 원래 것은 그대로
// - 고쳐 만들기는 준 칸만 바꾸고, 이름·사진은 '지우기' 표시로만 비운다
// - JSON으로 갔다 오면 모든 칸이 같다(구독 패롯·닉네임 바꾼 날 포함)
// - JSON 읽기: 없으면 0, 빈 차단 id는 버림, 시간은 글·ms·DateTime, 못 읽으면 null
// - **지금 동작: 같음(==)은 구독 패롯·닉네임 바꾼 날을 안 본다**(아래 테스트, 노트에 적음)
//
// 실행: flutter test test/data/models/app_user_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/models/user.dart';

void main() {
  final created = DateTime.utc(2026, 1, 2, 3, 4, 5);
  final full = AppUser(
    id: 'u1',
    displayName: '앵무',
    email: 'a@b.c',
    photoUrl: 'https://p/1.png',
    parrots: 7,
    crackers: 300,
    subParrots: 40,
    unreadNotificationCount: 2,
    blockedUserIds: const ['x', 'y'],
    createdAt: created,
    updatedAt: created.add(const Duration(days: 1)),
    lastNicknameChangedAt: created.add(const Duration(days: 2)),
  );

  test('쓸 수 있는 패롯은 보통과 구독을 더한 값', () {
    expect(full.spendableParrots, 47);
    expect(full.coins, 47);
  });

  test('더하기는 새 사람을 돌려주고 원래 것은 그대로', () {
    final more = full.addParrots(3).addCrackers(-50).addCoins(1);
    expect(more.parrots, 11);
    expect(more.crackers, 250);
    expect(more.subParrots, 40, reason: '구독 패롯은 더하기가 안 건드린다');
    expect(full.parrots, 7);
    expect(full.crackers, 300);
  });

  group('고쳐 만들기', () {
    test('준 칸만 바꾸고 나머지(구독 패롯·닉네임 바꾼 날 포함)는 그대로', () {
      final next = full.copyWith(parrots: 1);
      expect(next.parrots, 1);
      expect(
          next.toJson()..remove('parrots'), full.toJson()..remove('parrots'));
    });

    test('null을 넘겨서는 이름·사진을 못 비우고, 지우기 표시로만 비운다', () {
      expect(full.copyWith(displayName: null).displayName, '앵무');
      expect(full.copyWith(clearDisplayName: true).displayName, isNull);
      expect(full.copyWith(clearPhotoUrl: true).photoUrl, isNull);
      expect(full.copyWith(clearPhotoUrl: true).displayName, '앵무');
    });
  });

  group('JSON', () {
    test('갔다 오면 모든 칸이 같다', () {
      final back = AppUser.fromJson(full.toJson());
      expect(back.toJson(), full.toJson());
      expect(back.subParrots, 40);
      expect(back.lastNicknameChangedAt, full.lastNicknameChangedAt);
    });

    test('없는 칸은 0, 빈 차단 id는 버리고 글이 아닌 것은 글로', () {
      final user = AppUser.fromJson({
        'id': 'u2',
        'blockedUserIds': ['a', '', 7],
      });
      expect([user.parrots, user.crackers, user.subParrots], [0, 0, 0]);
      expect(user.unreadNotificationCount, 0);
      expect(user.blockedUserIds, ['a', '7']);
      expect(user.displayName, isNull);
    });

    test('시간은 ISO 글·ms 숫자·DateTime을 읽고, 못 읽으면 null', () {
      final ms = DateTime(2026, 3, 4).millisecondsSinceEpoch;
      final user = AppUser.fromJson({
        'id': 'u3',
        'createdAt': '2026-03-04T05:06:07.000Z',
        'updatedAt': ms,
        'lastNicknameChangedAt': true,
      });
      expect(user.createdAt, DateTime.utc(2026, 3, 4, 5, 6, 7));
      expect(user.updatedAt, DateTime(2026, 3, 4));
      expect(user.lastNicknameChangedAt, isNull);
      expect(AppUser.fromJson({'id': 'u', 'createdAt': 'not a date'}).createdAt,
          isNull);
      expect(
          AppUser.fromJson({'id': 'u', 'createdAt': DateTime(2026, 5)})
              .createdAt,
          DateTime(2026, 5));
    });
  });

  group('같음', () {
    test('칸이 같으면 같고 해시도 같다', () {
      final copy = AppUser.fromJson(full.toJson());
      expect(copy, full);
      expect(copy.hashCode, full.hashCode);
    });

    test('차단 목록은 차례까지 본다, 보통 패롯·크래커가 다르면 다르다', () {
      expect(full.copyWith(blockedUserIds: ['y', 'x']), isNot(full));
      expect(full.copyWith(parrots: 8), isNot(full));
      expect(full.copyWith(crackers: 1), isNot(full));
    });

    test('지금 동작: 구독 패롯·닉네임 바꾼 날만 다르면 같다고 본다', () {
      expect(full.copyWith(subParrots: 0), full);
      expect(full.copyWith(lastNicknameChangedAt: DateTime(2030)), full);
    });
  });
}
