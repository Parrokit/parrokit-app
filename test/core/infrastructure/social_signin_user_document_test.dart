// 소셜 로그인 네 경로가 **같은 길로** 계정 문서를 만든다(정리 잡 반복 117).
//
// 전에는 그 열세 줄이 구글·카카오·네이버·애플에 글자까지 같게 있었다.
// **계정 문서를 만드는 자리라, 한 경로만 빠뜨리면 그 제공자로 처음 들어온
// 사람에게 문서가 없다** — 패롯·크래커·닉네임이 앉을 자리가 없다. 애플
// 경로에는 전에 갈라졌던 흔적이 주석으로 남아 있다
// ('전에는 Apple만 20·1000이라, 서버 문서는 0인데 첫 화면에 없는 패롯·
// 크래커가 보였다').
//
// UserRepository는 FirebaseAuthService·FirebaseUserService를 구체 타입으로
// 받고 그 둘이 FirebaseAuth.instance를 만든다. 가짜를 끼우려면 Firebase를
// 띄워야 하므로, 반복 79·80과 같이 **원본을 읽어** 본다.
//
// 실행: flutter test test/core/infrastructure/social_signin_user_document_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late String source;

  setUp(() {
    source = File('lib/core/infrastructure/repositories/user_repository.dart')
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');
  });

  /// [head]로 시작하는 메서드 몸통만 떼어 온다.
  String body(String head) {
    final at = source.indexOf(head);
    expect(at, greaterThan(0), reason: '$head을 찾지 못했다');
    final end = source.indexOf('\n  Future<', at + head.length);
    return source.substring(at, end == -1 ? source.length : end);
  }

  group('소셜 네 경로', () {
    const heads = [
      'Future<AppUser?> signInWithGoogle()',
      'Future<AppUser?> signInWithKakao()',
      'Future<AppUser?> signInWithNaver()',
      'Future<AppUser?> signInWithApple()',
    ];

    // 반복 307부터는 네 경로가 꼬리(_finishSocialSignIn)에 맡기고, 꼬리가
    // 공용 길을 부른다.
    test('넷 다 공용 길을 쓴다', () {
      final tail = body('Future<AppUser> _finishSocialSignIn(');
      expect(tail, contains('_loadOrInitUserDocument('));
      for (final head in heads) {
        final region = body(head);
        expect(region, contains('return _finishSocialSignIn('), reason: head);
        // 제 손으로 읽거나 만들면 안 된다.
        expect(region, isNot(contains('loadUserDocument(uid: fbUser.uid)')),
            reason: head);
        expect(region, isNot(contains('initUserDocument(')), reason: head);
      }
    });

    // 이름이 없는 계정도 있다. 그때 빈 글을 넘기는 것이 지금 동작이다.
    test('넷 다 같은 이메일 기본값을 넘긴다', () {
      for (final head in heads) {
        expect(body(head), contains('email: fbUser.email,'), reason: head);
      }
      expect(body('Future<AppUser> _finishSocialSignIn('),
          contains("email: email ?? ''"));
    });
  });

  group('공용 길', () {
    test('읽다 터지면 삼키고, 없으면 만든다', () {
      final region = body('Future<AppUser?> _loadOrInitUserDocument(');
      expect(region, contains('try {'));
      expect(region, contains('catch (_) {'));
      expect(region, contains('serverUser = null;'));
      expect(region, contains('if (serverUser == null) {'));
      expect(region, contains('initUserDocument(uid: uid, email: email)'));
    });

    // 지금 동작을 적어 둔다: 만든 뒤 **다시 읽지 않는다**. 그래서 처음 들어온
    // 사람의 mergeAppUser는 server를 null로 받는다. 고치면 보이는 것이
    // 달라지므로 정리 잡이 하지 않는다(refactor-notes.md 반복 117).
    test('만든 뒤 다시 읽지 않는다', () {
      final region = body('Future<AppUser?> _loadOrInitUserDocument(');
      expect('loadUserDocument('.allMatches(region).length, 1);
    });

    test('한 곳에만 있다', () {
      expect('_loadOrInitUserDocument({'.allMatches(source).length, 1);
    });
  });

  // 이메일 로그인은 **일부러 다르다**. 묶지 않은 까닭이 보이게 적어 둔다.
  group('이메일 로그인은 다르다', () {
    test('읽기 실패를 삼키지 않고, 만든 뒤 다시 읽는다', () {
      final region = body('Future<AppUser> signInWithEmail(');
      // 읽기를 try로 감싸지 않는다(막히면 로그인이 멈춘다).
      expect(region, contains('await _firebaseUserService.loadUserDocument('));
      // 만든 뒤 다시 읽어 server를 채운다 - 소셜 넷과 다른 점이다.
      expect('loadUserDocument('.allMatches(region).length, 2);
      // 이메일 기본값도 다르다(사람이 친 이메일로 떨어진다).
      expect(region, contains('email: fbUser.email ?? email'));
    });
  });
}
