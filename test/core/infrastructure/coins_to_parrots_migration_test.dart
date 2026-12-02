// 사람 문서를 앱의 AppUser로 읽는 길(정리 잡 반복 191, 테스트 없는 파일 묶기).
//
// `firebase_user_service`가 사람 문서를 읽는 세 자리가 모두 이 함수를 거친다 -
// 화면에 보이는 **패롯·크래커·구독 패롯 잔액**이 여기서 정해진다. 그런데 이 파일을
// 부르는 테스트가 **하나도 없었다.**
//
// 지금 동작을 그대로 못 박는다. 옛 칸 `coins`는 `parrots`에 **더한다**(서버가 첫 장부
// 쓰기에서 `coins`를 지울 때까지 잠깐 남는 칸, `functions/src/wallet.ts`).
// `AppUser.fromJson`은 같은 칸을 `parrots ?? coins`로 **하나만** 고른다 - 둘이 다른
// 것은 반복 143에 적힌 사용자 결정이고 여기서 맞추지 않는다.
//
// 실행: flutter test test/core/infrastructure/coins_to_parrots_migration_test.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/firebase/migrations/coins_to_parrots_migration.dart';
import 'package:parrokit/data/models/user.dart';

void main() {
  final migration = CoinsToParrotsMigration();

  group('패롯 잔액(옛 coins 칸 합치기)', () {
    test('parrots만 있으면 그대로', () {
      expect(migration.readParrots({'parrots': 30}), 30);
    });

    test('옛 coins만 남은 문서도 잔액이 보인다', () {
      expect(migration.readParrots({'coins': 12}), 12);
    });

    test('지금 동작: 둘 다 있으면 더한다', () {
      expect(migration.readParrots({'parrots': 30, 'coins': 12}), 42);
    });

    test('둘 다 없으면 0, 소수는 버린다', () {
      expect(migration.readParrots({}), 0);
      expect(migration.readParrots({'parrots': 2.9, 'coins': 1.9}), 3);
    });

    test('문서를 고치지 않는다(읽기만)', () {
      final data = <String, dynamic>{'parrots': 1, 'coins': 2};
      migration.readParrots(data);
      expect(data, {'parrots': 1, 'coins': 2});
    });
  });

  group('AppUser 만들기', () {
    test('칸마다 제자리로 간다', () {
      final created = DateTime.utc(2026, 1, 2);
      final updated = DateTime.utc(2026, 3, 4);
      final nick = DateTime.utc(2026, 5, 6);
      final user = migration.buildAppUser(uid: 'u1', data: {
        displayNameField: '앵무',
        'email': 'a@b.c',
        'photoUrl': 'https://x/p.png',
        'parrots': 5,
        'coins': 1,
        'crackers': 700,
        'subParrots': 40,
        unreadNotificationCountField: 3,
        'blockedUserIds': ['x', 'y'],
        'createdAt': Timestamp.fromDate(created),
        'updatedAt': Timestamp.fromDate(updated),
        'lastNicknameChangedAt': Timestamp.fromDate(nick),
      });
      expect(user.id, 'u1');
      expect(user.displayName, '앵무');
      expect(user.email, 'a@b.c');
      expect(user.photoUrl, 'https://x/p.png');
      expect(user.parrots, 6);
      expect(user.crackers, 700);
      expect(user.subParrots, 40);
      expect(user.unreadNotificationCount, 3);
      expect(user.blockedUserIds, ['x', 'y']);
      expect(user.createdAt!.toUtc(), created); // 같은 순간(기기 시간대로 돌려준다)
      expect(user.updatedAt!.toUtc(), updated); // 같은 순간(기기 시간대로 돌려준다)
      expect(user.lastNicknameChangedAt!.toUtc(), nick); // 같은 순간(기기 시간대로 돌려준다)
    });

    // 모델 기본값(parrots 20, crackers 1000)과 다르다 - 문서에 칸이 없으면 0이다.
    // 새 사람에게 주는 처음 잔액은 서버가 문서를 만들 때 적는다.
    test('지금 동작: 칸이 없으면 잔액은 0, 목록은 비고 시각은 null', () {
      final user = migration.buildAppUser(uid: 'u2', data: {});
      expect(user.parrots, 0);
      expect(user.crackers, 0);
      expect(user.subParrots, 0);
      expect(user.unreadNotificationCount, 0);
      expect(user.blockedUserIds, isEmpty);
      expect(user.createdAt, isNull);
      expect(user.updatedAt, isNull);
      expect(user.lastNicknameChangedAt, isNull);
      expect(user.displayName, isNull);
    });

    test('차단 목록은 글로 바꾸고 빈 글은 뺀다', () {
      final user = migration.buildAppUser(uid: 'u3', data: {
        'blockedUserIds': ['a', '', 7],
      });
      expect(user.blockedUserIds, ['a', '7']);
    });

    test('잔액 칸이 소수로 와도 정수로 읽는다', () {
      final user = migration.buildAppUser(uid: 'u4', data: {
        'crackers': 10.0,
        'subParrots': 3.0,
        unreadNotificationCountField: 2.0,
      });
      expect(user.crackers, 10);
      expect(user.subParrots, 3);
      expect(user.unreadNotificationCount, 2);
    });
  });
}
