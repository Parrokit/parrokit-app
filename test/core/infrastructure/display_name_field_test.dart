// 사람 문서의 닉네임 칸(정리 잡 반복 162).
//
// **서버가 계정을 지울 때 이 칸을 읽어 그 닉네임을 풀어 준다**
// (`functions/src/accountDelete.ts`). 앱이 다른 이름으로 쓰면 탈퇴해도
// 닉네임이 안 풀려 아무도 못 쓰는 닉네임이 남는다. 닉네임으로 사람을 찾는
// 조회와, 댓글에 지금 닉네임을 붙이는 자리(반복 158에서 묶음)도 이 칸을 본다.
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_user_service.dart';
import 'package:parrokit/data/models/user.dart';

void main() {
  String code(String path) => File(path)
      .readAsLinesSync()
      .where((line) => !line.trimLeft().startsWith('//'))
      .join('\n');

  test('값은 서버에 쌓인 글자 그대로다', () {
    expect(displayNameField, 'displayName');
  });

  test('서버가 계정을 지울 때 같은 칸을 읽는다', () {
    final server = File('functions/src/accountDelete.ts').readAsStringSync();
    expect(server, contains('snap.get("$displayNameField")'));
  });

  test('닉네임을 바꾸면 서버가 읽는 그 칸에 적힌다', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('u1').set({'displayName': '옛이름'});
    final service = FirebaseUserService(firestore: firestore);

    await service.updateUserDisplayName(
        uid: 'u1', newNickname: '새이름', oldNickname: '옛이름');

    final doc = await firestore.collection('users').doc('u1').get();
    expect(doc.data()!['displayName'], '새이름');
  });

  test('닉네임으로 사람을 찾는다', () async {
    final firestore = FakeFirebaseFirestore();
    // 서버에 쌓인 꼴 그대로.
    await firestore.collection('users').doc('u1').set({'displayName': '춘배'});
    await firestore.collection('users').doc('u2').set({'displayName': '다른이'});
    final service = FirebaseUserService(firestore: firestore);

    final found = await service.loadUserDocumentByDisplayName('춘배');

    expect(found?.id, 'u1');
    expect(found?.displayName, '춘배');
  });

  test('사람 모델이 그 칸으로 쓰고 읽는다', () {
    final json = AppUser(id: 'u1', displayName: '춘배').toJson();
    expect(json['displayName'], '춘배');
    expect(AppUser.fromJson(json).displayName, '춘배');
  });

  group('손으로 적은 이름이 없다', () {
    test('lib 어디에도', () {
      final offenders = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => file.path != 'lib/data/models/user.dart')
          .where((file) => code(file.path).contains("'displayName'"))
          .map((file) => file.path)
          .toList();
      expect(offenders, isEmpty);
    });

    test('선언한 파일 안에서도 한 번만 적는다', () {
      expect("'displayName'".allMatches(code('lib/data/models/user.dart')).length,
          1);
    });
  });
}
