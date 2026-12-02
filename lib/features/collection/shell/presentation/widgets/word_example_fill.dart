// 받은 예문을 예문 칸에 놓는 일(정리 잡 반복 184).
//
// 단어 추가 시트(`word_collection_preview`)와 고치기 창(`word_edit_sheet`)이 예문
// 채우기를 저마다 적고 있었다 - 빈 칸 찾기, 빈 칸부터 채우고 남으면 상한까지 뒤에
// 붙이기, 못 받았을 때의 말까지 글자 그대로 두 벌. 두 파일 주석에 같은 결함
// 번호(5차 506·507·513)가 따로 적혀 있다 - 한쪽만 고치면 비대칭이 생기는 꼴이다.
//
// 여기는 **칸 놓기만** 한다. 서버에 묻기·`setState`·`mounted`는 화면 몫이다
// (반복 104와 같은 까닭: 공용 함수는 위젯이 살아 있는지 모른다).

import 'package:flutter/widgets.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/core/content/sentence_assist.dart';

/// 예문을 못 받았을 때 시트에 적는 말.
const String exampleFillFailedNote = '예문을 받지 못했어요. 잠시 뒤 다시 해 주세요.';

/// 글이 빈 예문 칸의 자리.
List<int> emptyExampleSlots(List<TextEditingController> texts) => [
      for (final (index, c) in texts.indexed)
        if (c.text.trim().isEmpty) index,
    ];

/// 글이 있는 예문(앞뒤 공백을 뗀 것).
List<String> filledExampleTexts(List<TextEditingController> texts) => [
      for (final c in texts)
        if (c.text.trim().isNotEmpty) c.text.trim(),
    ];

/// 받은 [examples]를 [emptySlots]부터 채우고, 남으면 [maxCount]까지 뒤에 붙인다.
///
/// 뒤에 붙일 때마다 [onAppend]를 부른다 - 고치기 창은 예문마다 출처 칸을 함께
/// 들고 있어 그 칸도 하나 늘린다.
void placeSuggestedExamples({
  required List<SuggestedExample> examples,
  required List<int> emptySlots,
  required List<TextEditingController> texts,
  required List<TextEditingController> meanings,
  required int maxCount,
  VoidCallback? onAppend,
}) {
  var slot = 0;
  for (final example in examples) {
    if (slot < emptySlots.length) {
      final at = emptySlots[slot];
      texts[at].text = example.text;
      meanings[at].text = example.translation;
    } else {
      if (texts.length >= maxCount) break;
      texts.add(TextEditingController(text: example.text));
      meanings.add(TextEditingController(text: example.translation));
      onAppend?.call();
    }
    slot++;
  }
}

/// 예문 단추가 막힌 까닭. 막히지 않았으면 null(반복 185에서 두 시트의 것을 모았다).
///
/// [exhausted]는 오늘 몫이 바닥났는지 - 시트마다 언제부터 믿을지가 달라서
/// (고치기 창은 사용량을 한 번 읽은 뒤부터) 받아 쓴다. [maxPerWord]를 모르면
/// 낱말당 상한으로는 막지 않는다.
String? examplesBlockedText({
  required bool exhausted,
  required int? maxPerWord,
  required List<TextEditingController> texts,
}) {
  if (exhausted) return exampleQuotaExhaustedText;
  if (maxPerWord == null) return null;
  final filled = filledExampleTexts(texts).length;
  if (filled >= maxPerWord && texts.length >= maxPerWord) {
    return exampleFillCapText(maxPerWord);
  }
  return null;
}

/// 몇 개를 받을지 물을 때 고를 수 있는 개수의 위. 물을 수 없으면 null.
///
/// 오늘 몫이 0이거나 빈 칸도 더 둘 자리도 없으면 null - 그 까닭은
/// [examplesBlockedText]가 단추 바로 아래에 적는다. 시트 아래 알림에도 넣으면
/// 같은 말이 두 번 나오고(5차 513), 알림에만 넣으면 눌러도 아무 일 없는 것처럼
/// 보인다(5차 506). 그래서 부르는 쪽은 null이면 다시 그리기만 한다.
int? exampleAskRoom({
  required int? remainingToday,
  required int? maxPerWord,
  required List<TextEditingController> texts,
}) {
  if (remainingToday == 0) return null;
  final empty = emptyExampleSlots(texts).length;
  final room = (maxPerWord ?? examplesMaxCount) - texts.length;
  if (empty == 0 && room <= 0) return null;
  return empty + room < 1 ? 1 : empty + room;
}
