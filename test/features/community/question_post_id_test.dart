// 질문 글 id 규칙(6차 반복 55).
//
// 전에는 등록을 누를 때마다 새 id를 만들었다. 호출이 시간 초과로 끊겼는데
// 서버에서는 이미 글이 올라가고 크래커가 깎인 경우, 다시 누르면 다른 키로 가서
// 크래커가 두 번 깎이고 질문이 둘 올라갔다. 서버의 멱등 장치는 앱이 보낸
// postId로 거르므로, 같은 질문이면 같은 id를 다시 보내야 한다.
//
// 환전에서 똑같은 것을 고쳤다(ExchangeRequestId, 반복 44).
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/shell/data/debug_fake_community.dart';
import 'package:parrokit/features/community/question/domain/question_post_id.dart';

void main() {
  group('질문 글 id', () {
    test('같은 질문을 다시 누르면 같은 id를 준다', () {
      final ids = QuestionPostId();
      final first = ids.of(title: '제목', content: '본문', rewardCrackers: 100);
      final again = ids.of(title: '제목', content: '본문', rewardCrackers: 100);
      expect(again, first);
    });

    test('제목·본문·걸 크래커가 바뀌면 새 id를 준다', () {
      final ids = QuestionPostId();
      final first = ids.of(title: '제목', content: '본문', rewardCrackers: 100);
      expect(ids.of(title: '딴제목', content: '본문', rewardCrackers: 100),
          isNot(first));

      final ids2 = QuestionPostId();
      final second = ids2.of(title: '제목', content: '본문', rewardCrackers: 100);
      expect(ids2.of(title: '제목', content: '딴본문', rewardCrackers: 100),
          isNot(second));

      final ids3 = QuestionPostId();
      final third = ids3.of(title: '제목', content: '본문', rewardCrackers: 100);
      expect(ids3.of(title: '제목', content: '본문', rewardCrackers: 200),
          isNot(third));
    });

    test('한 번 올라간 뒤에는 새 id를 준다', () {
      final ids = QuestionPostId();
      final first = ids.of(title: '제목', content: '본문', rewardCrackers: 100);
      ids.clear();
      expect(ids.of(title: '제목', content: '본문', rewardCrackers: 100),
          isNot(first));
    });

    // 서버는 이 값을 Firestore 글 문서 id와 장부 키(question_{id})로 쓴다.
    // '/'가 들어가면 경로가 되고, '.'만으로는 문서 id가 될 수 없다.
    test('Firestore 문서 id로 쓸 수 있는 모양이다', () {
      final id =
          QuestionPostId().of(title: '제목', content: '본문', rewardCrackers: 100);
      expect(RegExp(r'^q[0-9]{10,}$').hasMatch(id), isTrue, reason: id);
      expect(id.contains('/'), isFalse);
      expect(id.length, lessThan(1500));
    });

    // 가짜 글(debug_fake_community)로 보이면 서버에 쓰지 않고 건너뛴다.
    test('가짜 글 앞머리와 겹치지 않는다', () {
      final id =
          QuestionPostId().of(title: '제목', content: '본문', rewardCrackers: 100);
      expect(isFakePost(id), isFalse);
    });
  });

  // 서버가 그 id를 받아 주는지(정리 잡 반복 124).
  //
  // 위 'Firestore 문서 id로 쓸 수 있는 모양이다'는 **이 테스트가 손으로 적은
  // 모양**을 본다. 서버가 실제로 보는 것은 `questionInput.ts`의
  // POST_ID_PATTERN이고, 그 둘이 어긋나면 **다 적어 놓고 올리기를 누른 뒤에**
  // invalid-argument로 거절된다. 그래서 서버 쪽을 읽어서 본다.
  group('서버가 받는 꼴', () {
    /// 서버가 실제로 보는 모양을 `questionInput.ts`에서 읽어 온다.
    RegExp serverPattern() {
      final ts = File('functions/src/questionInput.ts').readAsStringSync();
      final m = RegExp(r'const POST_ID_PATTERN = /([^/]+)/;').firstMatch(ts);
      if (m == null) {
        throw StateError('서버 POST_ID_PATTERN을 찾지 못했다');
      }
      return RegExp(m.group(1)!);
    }

    test('난수가 가장 작을 때도 가장 클 때도 서버가 받는다', () {
      for (final value in [0, (1 << 20) - 1]) {
        final id = QuestionPostId(random: _FixedRandom(value))
            .of(title: '제목', content: '본문', rewardCrackers: 100);
        expect(serverPattern().hasMatch(id), isTrue, reason: id);
      }
    });

    // 장부 id는 `_`·`-`도 받지만(wallet.ts) **질문 id는 안 받는다.** 앞머리에
    // 그런 글자를 넣으면 올리기가 거절된다.
    test('앞머리가 글자·숫자뿐이다', () {
      final id =
          QuestionPostId().of(title: '제목', content: '본문', rewardCrackers: 100);
      expect(RegExp(r'^[A-Za-z0-9]+$').hasMatch(id), isTrue, reason: id);
      expect(serverPattern().pattern, isNot(contains('_')),
          reason: '서버가 밑줄을 받게 바뀌었으면 이 테스트를 다시 본다');
    });

    // 꼴을 만드는 곳은 request_id.dart 하나다(반복 124에서 모았다).
    test('꼴을 손으로 다시 적지 않는다', () {
      final source = File(
              'lib/features/community/question/domain/question_post_id.dart')
          .readAsLinesSync()
          .where((line) => !line.trimLeft().startsWith('//'))
          .join('\n');
      expect(source, contains("newLedgerRequestId('q', random: _random)"));
      expect(source, isNot(contains('microsecondsSinceEpoch')),
          reason: '식을 여기 다시 적으면 서버 꼴이 바뀔 때 한쪽만 남는다');
    });
  });

  // 화면이 그 id를 실제로 넘기고, 올라가면 비우는지 지킨다. 여기가 끊기면
  // 다시 누를 때 또 새 id가 나가 크래커가 두 번 깎인다.
  group('화면이 들고 있는지', () {
    final screen = File(
      'lib/features/community/question/presentation/question_write_screen.dart',
    ).readAsStringSync();

    test('화면이 id를 들고 있다가 넘긴다', () {
      expect(screen.contains('final _postId = QuestionPostId();'), isTrue);
      expect(screen.contains('postId: _postId.of('), isTrue);
    });

    test('올라가면 비운다', () {
      expect(screen.contains('_postId.clear();'), isTrue);
    });

    // 유즈케이스가 넘겨받은 것을 쓰지 않고 또 만들면 아무 소용이 없다.
    test('유즈케이스는 넘겨받은 id를 먼저 쓴다', () {
      final useCase = File(
        'lib/features/community/shell/domain/usecases/question/'
        'add_question_usecase.dart',
      ).readAsStringSync();
      expect(
        useCase.contains("postId ?? _repository.generatePostId()"),
        isTrue,
      );
    });
  });
}

/// 정해 둔 수만 내는 난수.
class _FixedRandom implements Random {
  _FixedRandom(this._value);

  final int _value;

  @override
  int nextInt(int max) => _value;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}
