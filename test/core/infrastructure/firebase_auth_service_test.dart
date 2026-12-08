// FirebaseAuth를 얇게 감싼 서비스(반복 745).
//
// 커버리지(반복 743)에서 한 줄도 안 돌았다(0/22). 받은 값을 그대로 넘기는지,
// 로그인한 사람이 없으면 다시 읽기·고치기·탈퇴를 조용히 건너뛰는지 본다.
// 탈퇴(`deleteAccount`)와 로그아웃은 계정 데이터에 닿는 길이다.
//
// 실행: flutter test test/core/infrastructure/firebase_auth_service_test.dart
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_auth_service.dart';

class _User implements fb.User {
  final calls = <String>[];

  @override
  Future<void> reload() async => calls.add('reload');
  @override
  Future<void> updatePhotoURL(String? photoURL) async =>
      calls.add('photo $photoURL');
  @override
  Future<void> updateDisplayName(String? displayName) async =>
      calls.add('name $displayName');
  @override
  Future<void> delete() async => calls.add('delete');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Credential implements fb.UserCredential {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _OAuth implements fb.OAuthCredential {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Auth implements fb.FirebaseAuth {
  _Auth([this.user]);

  final _User? user;
  final calls = <String>[];
  final credential = _Credential();

  @override
  fb.User? get currentUser => user;

  @override
  Future<fb.UserCredential> createUserWithEmailAndPassword(
      {required String email, required String password}) async {
    calls.add('signUp $email $password');
    return credential;
  }

  @override
  Future<fb.UserCredential> signInWithEmailAndPassword(
      {required String email, required String password}) async {
    calls.add('signIn $email $password');
    return credential;
  }

  @override
  Future<fb.UserCredential> signInWithCredential(
      fb.AuthCredential credential) async {
    calls.add('credential');
    return this.credential;
  }

  @override
  Future<void> sendPasswordResetEmail(
      {required String email,
      fb.ActionCodeSettings? actionCodeSettings}) async {
    calls.add('reset $email');
  }

  @override
  Future<void> signOut() async => calls.add('signOut');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('가입·로그인·OAuth·비밀번호 찾기·로그아웃은 받은 값으로 그대로 부른다', () async {
    final auth = _Auth();
    final service = FirebaseAuthService(auth: auth);

    expect(await service.signUpWithEmail(email: 'a@b.c', password: 'pw1'),
        same(auth.credential));
    expect(await service.signInWithEmail(email: 'a@b.c', password: 'pw2'),
        same(auth.credential));
    expect(await service.signInWithCredential(_OAuth()), same(auth.credential));
    await service.sendPasswordResetEmail('a@b.c');
    await service.signOut();

    expect(auth.calls, [
      'signUp a@b.c pw1',
      'signIn a@b.c pw2',
      'credential',
      'reset a@b.c',
      'signOut',
    ]);
  });

  test('로그인한 사람에게 다시 읽기·사진·이름·탈퇴를 건다', () async {
    final user = _User();
    final service = FirebaseAuthService(auth: _Auth(user));

    expect(service.currentUser, same(user));
    await service.reloadCurrentUser();
    await service.updatePhotoUrl('https://x/p.png');
    await service.updateDisplayName('앵무');
    await service.deleteAccount();

    expect(
        user.calls, ['reload', 'photo https://x/p.png', 'name 앵무', 'delete']);
  });

  test('로그인한 사람이 없으면 넘어지지 않고 건너뛴다', () async {
    final service = FirebaseAuthService(auth: _Auth());

    expect(service.currentUser, isNull);
    await service.reloadCurrentUser();
    await service.updatePhotoUrl(null);
    await service.updateDisplayName(null);
    await service.deleteAccount();
  });
}
