import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 기기에 글로 적어 둔 목록을 읽는다(정리 잡 반복 114).
///
/// 전에는 이 열한 줄이 **저장소 셋에 거의 같게** 있었다(내 문장, 내 낱말,
/// 연습 기록). 다른 것은 **낱개를 무엇으로 바꾸나** 하나뿐이었다.
///
/// **왜 거리인가**: 이 머리는 전부 '망가진 글을 만나도 앱이 안 터지게' 하는
/// 일이다 — 칸이 없으면 빈 목록, 글이 JSON이 아니면 빈 목록, 목록이 아니면
/// 빈 목록, 낱개가 이상하면 그것만 버린다. 한 곳만 `try`나 `is! List`를
/// 빠뜨리면 **그 저장소만 망가진 글에 터지고**, 사람은 제 문장·낱말을 통째로
/// 못 본다.
///
/// [parse]가 null을 돌려준 낱개는 **버린다**(통째로 버리지 않는다). 하나가
/// 깨졌다고 나머지를 잃으면 안 된다.
///
/// 읽기만 한다. 쓰는 쪽은 저장소마다 담는 모양이 달라 묶지 않았다.
Future<List<T>> loadJsonListFromPrefs<T>(
  String key,
  T? Function(Object? item) parse,
) async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(key);
  if (raw == null) return [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return [
      for (final item in decoded)
        if (parse(item) case final value?) value,
    ];
  } catch (_) {
    return [];
  }
}
