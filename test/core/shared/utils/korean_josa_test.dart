// 이름 뒤 조사를 받침에 맞춰 고른다(5차).
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/korean_josa.dart';

void main() {
  test('받침에 맞춰 을/를·이/가', () {
    expect(eulReul('여행'), '여행을');
    expect(eulReul('일본어'), '일본어를');
    expect(iGa('단어'), '단어가');
    expect(iGa('문장'), '문장이');
  });

  test('으로/로: 받침 없음·ㄹ 받침은 로', () {
    expect(euro('여행'), '여행으로');
    expect(euro('오사카'), '오사카로');
    expect(euro('서울'), '서울로');
    expect(euro("'일본'"), "'일본'으로");
  });

  test('숫자는 읽는 소리로, 영어 등은 두 가지를 함께', () {
    expect(euro('폴더 2'), '폴더 2로');
    expect(euro('폴더 3'), '폴더 3으로');
    expect(euro('폴더 1'), '폴더 1로');
    expect(euro('travel'), 'travel(으)로');
    expect(eulReul('meet'), 'meet을(를)');
    expect(iGa(''), '이(가)');
  });

  // 한글 음절 범위의 양 끝(정리 잡 반복 596). `>=`·`<=`를 `>`·`<`로 바꿔도
  // 다 통과했다 - 그러면 '가'·'힣'으로 끝나는 이름이 한글 밖으로 빠져
  // '을(를)'처럼 두 가지로 붙는다.
  test('한글 음절의 첫 글자(가)와 끝 글자(힣)도 받침을 본다', () {
    expect(eulReul('바가'), '바가를');
    expect(iGa('바가'), '바가가');
    expect(eulReul('바힣'), '바힣을');
    expect(euro('바힣'), '바힣으로');
  });

  // 숫자 0~9의 받침 표(정리 잡 반복 792, 참·거짓 뒤집기). 있던 테스트는 1·2·3만
  // 봐서 나머지 일곱 칸 어느 것을 뒤집어도 다 통과했다. 뒤집히면 '폴더 4을'·
  // '6를'처럼 틀린 조사가 붙는다.
  test('숫자는 0부터 9까지 읽는 소리의 받침을 따른다', () {
    // 영·일·삼·육·칠·팔은 받침이 있고 이·사·오·구는 없다.
    const reads = {
      '0': '을', '1': '을', '2': '를', '3': '을', '4': '를', //
      '5': '를', '6': '을', '7': '을', '8': '을', '9': '를',
    };
    for (final e in reads.entries) {
      expect(eulReul('폴더 ${e.key}'), '폴더 ${e.key}${e.value}',
          reason: '숫자 ${e.key}');
    }
  });

  test('으로/로: 숫자 1·7·8은 ㄹ 받침이라 로, 받침 있는 0·3·6은 으로', () {
    for (final d in ['1', '7', '8', '2', '4', '5', '9']) {
      expect(euro('폴더 $d'), '폴더 $d로', reason: '숫자 $d');
    }
    for (final d in ['0', '3', '6']) {
      expect(euro('폴더 $d'), '폴더 $d으로', reason: '숫자 $d');
    }
  });
}
