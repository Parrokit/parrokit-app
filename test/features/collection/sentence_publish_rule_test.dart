// 둘러보기에 공유할 수 있는 문장의 기준(정리 잡 반복 822).
//
// 카드 메뉴(`_MySentenceTile._canPublish`)와 상세 시트(`publishBlockedReason`)가
// 같은 기준을 저마다 손으로 적고 있었다. `sentencePublishBlockedReason` 하나로
// 모았다(기준·까닭 글귀 그대로). 예전엔 카드 쪽 네 칸을 뒤집어도 아무 테스트가
// 안 잡았다(`==`·`!=` 바꾸기에서 살아남음) - 그러면 남의 문장에도 '공유하기'가
// 뜨거나 내 문장에서 사라진다.
//
// 실행: flutter test test/features/collection/sentence_publish_rule_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/sentence_collection_preview.dart';

String? reason({
  String id = 'my-1',
  String author = '',
  String account = 'me',
  bool repo = true,
}) =>
    sentencePublishBlockedReason(
        sentenceId: id,
        authorId: author,
        accountId: account,
        hasRepository: repo);

void main() {
  test('내가 등록한 문장은 글쓴이가 비었거나 나면 공유할 수 있다', () {
    expect(reason(), isNull);
    expect(reason(author: 'me'), isNull);
  });

  test('기본 문장·남의 문장·공유 기능 없음은 까닭을 준다', () {
    expect(reason(id: 'default-1'), '기본 문장은 공유할 수 없어요. 내가 등록한 문장만 공유할 수 있어요.');
    expect(reason(author: 'mina'), '다른 사람이 만든 문장은 공유할 수 없어요.');
    expect(reason(repo: false), '지금은 공유 기능을 쓸 수 없어요.');
  });

  test('까닭은 공유 기능 → 기본 문장 → 남의 문장 차례로 본다', () {
    expect(reason(repo: false, id: 'default-1', author: 'mina'),
        '지금은 공유 기능을 쓸 수 없어요.');
    expect(reason(id: 'default-1', author: 'mina'),
        '기본 문장은 공유할 수 없어요. 내가 등록한 문장만 공유할 수 있어요.');
  });

  test('카드 메뉴와 상세 시트가 이 기준 하나를 쓴다', () {
    final code = File(
            'lib/features/collection/shell/presentation/widgets/sentence_collection_preview.dart')
        .readAsStringSync();
    // 선언 하나 + 카드 + 시트.
    expect('sentencePublishBlockedReason('.allMatches(code).length, 3);
    // 카드는 로그인한 사람에게만 공유를 보인다(시트는 누를 때 막는다).
    expect(
        code.contains(
            "accountId != 'guest' &&\n      sentencePublishBlockedReason("),
        isTrue);
    // 글쓴이 비교를 손으로 다시 적은 곳이 없다.
    expect(
        RegExp(r'authorId\.isEmpty \|\| sentence\.authorId == accountId')
            .hasMatch(code),
        isFalse);
  });
}
