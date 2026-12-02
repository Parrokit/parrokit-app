import 'package:flutter/foundation.dart';

/// 하단 탭을 그 탭의 첫 화면에서 다시 눌렀을 때 알린다.
///
/// 하위 화면에 있을 때는 [AppShell]이 `context.go`로 첫 화면에 돌려보내므로
/// 여기로 오지 않는다. 이미 첫 화면이면 각 화면이 듣고 맨 위로 스크롤한다.
/// 탭 번호는 AppShell과 같다: 0 쇼츠, 1 커뮤니티, 2 홈, 3 보관함, 4 더보기.
/// 번호는 [BottomTab]에서 꺼낸다.
class TabReselect extends ChangeNotifier {
  TabReselect._();

  static final TabReselect instance = TabReselect._();

  int? _lastIndex;

  /// 마지막으로 다시 눌린 탭 번호.
  int? get lastIndex => _lastIndex;

  void fire(int index) {
    _lastIndex = index;
    notifyListeners();
  }
}

/// 하단 탭 번호(정리 잡 반복 288). 차례는 `tabRootPaths`·하단 막대와 같다.
///
/// 전에는 다시 누름을 듣는 화면마다 번호를 손으로 적었다(커뮤니티 `1`,
/// 홈 `2`, 더보기 `4`). 탭 차례가 바뀌면 한 화면만 엉뚱한 탭에 반응한다.
abstract final class BottomTab {
  static const int shorts = 0;
  static const int community = 1;
  static const int home = 2;
  static const int collection = 3;
  static const int more = 4;
}
