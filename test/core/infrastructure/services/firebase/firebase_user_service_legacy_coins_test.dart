// 옛 `coins` 칸이 남은 문서를 읽을 때, 값은 합쳐서 보여 주되 문서는
// 고치지 않는지 본다.
//
// 전에는 읽으면서 `coins`를 지우고 `parrots`에 더해 썼다. 2026-11-25 규칙부터
// 앱은 그 두 칸을 쓸 수 없어서 그 쓰기는 permission-denied로 던지기만 했고,
// 그 바람에 읽기까지 실패했다(남의 문서는 그 전에도 쓸 수 없었다).
// FakeFirebaseFirestore는 규칙을 돌리지 않으므로 여기서는 '쓰지 않는다'를 본다.
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_user_service.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late FirebaseUserService service;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    service = FirebaseUserService(firestore: firestore);
  });

  Future<Map<String, dynamic>> stored(String uid) async =>
      (await firestore.collection('users').doc(uid).get()).data()!;

  test('coins만 있는 옛 문서는 그 값을 패롯으로 읽고, 문서는 그대로 둔다', () async {
    await firestore.collection('users').doc('old').set({
      'displayName': '옛사람',
      'coins': 7,
    });

    final user = await service.loadUserDocument(uid: 'old');

    expect(user!.parrots, 7);
    final data = await stored('old');
    expect(data['coins'], 7);
    expect(data.containsKey('parrots'), isFalse);
    expect(data.containsKey('updatedAt'), isFalse);
  });

  test('parrots와 coins가 같이 있으면 합쳐서 읽고, 문서는 그대로 둔다', () async {
    await firestore.collection('users').doc('both').set({
      'displayName': '둘다',
      'parrots': 10,
      'coins': 5,
    });

    final user = await service.loadUserDocument(uid: 'both');

    expect(user!.parrots, 15);
    final data = await stored('both');
    expect(data['parrots'], 10);
    expect(data['coins'], 5);
  });

  test('닉네임으로 찾을 때도 옛 문서를 고치지 않는다', () async {
    await firestore.collection('users').doc('old').set({
      'displayName': '옛사람',
      'coins': 3,
    });

    final user = await service.loadUserDocumentByDisplayName('옛사람');

    expect(user!.id, 'old');
    expect(user.parrots, 3);
    final data = await stored('old');
    expect(data['coins'], 3);
    expect(data.containsKey('parrots'), isFalse);
  });

  test('구독으로 읽을 때도 옛 문서를 고치지 않는다', () async {
    await firestore.collection('users').doc('old').set({
      'displayName': '옛사람',
      'coins': 4,
    });

    final user = await service.watchUserDocument(uid: 'old').first;

    expect(user!.parrots, 4);
    final data = await stored('old');
    expect(data['coins'], 4);
    expect(data.containsKey('parrots'), isFalse);
  });

  test('coins가 없는 문서는 parrots 그대로 읽는다', () async {
    await firestore.collection('users').doc('new').set({
      'displayName': '새사람',
      'parrots': 12,
      'crackers': 30,
    });

    final user = await service.loadUserDocument(uid: 'new');

    expect(user!.parrots, 12);
    expect(user.crackers, 30);
  });
}
