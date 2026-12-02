// 파일 이름에 붙이는 시각 도장(정리 잡 반복 325).
//
// 백업(`Parrokit_백업_…`)·음성(`Parrokit_음성_…`)·문장단어(`Parrokit_문장단어_…`)
// 파일 이름이 "같은 꼴로 맞춘다"면서 같은 세 줄을 저마다 적고 있었다. 한 곳만
// 바뀌면 파일 앱에서 세 가지가 서로 다른 차례로 줄 서거나, 백업 찌꺼기를
// 알아보는 쪽과 이름이 어긋난다.

/// [at]을 `20261117_124400`(연월일_시분초, 기기 시각) 꼴로.
String fileTimeStamp(DateTime at) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${at.year}${two(at.month)}${two(at.day)}_'
      '${two(at.hour)}${two(at.minute)}${two(at.second)}';
}
