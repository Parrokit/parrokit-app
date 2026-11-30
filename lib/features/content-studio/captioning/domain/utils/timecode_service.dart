// ============================================================================
// lib/features/content-studio/captioning/domain/utils/timecode_service.dart
// ============================================================================
//
// [역할]
// 타임코드 변환 유틸.
// 밀리초 ↔ MM:SS.mmm 형식 변환.
//
// [레이어]
// Domain Layer
// ============================================================================

class TimecodeService {
  static final RegExp mmssmmm = RegExp(r'^\d{2}:\d{2}\.\d{3}$');

  String msToMMSSmmm(int ms) {
    final m = ms ~/ 60000;
    final s = (ms % 60000) ~/ 1000;
    final u = ms % 1000;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}.${u.toString().padLeft(3, '0')}';
  }

  /// 사람이 적은 글을 ms로 바꾼다. **빈 글이거나 모양이 아니면 null**
  /// (정리 잡 반복 116).
  ///
  /// [parseToMs]는 모양이 틀리면 터진다(`firstMatch(...)!`). 그래서 사람이
  /// 치는 칸에서는 늘 이 길로 불러야 한다.
  ///
  /// 전에는 이 여덟 줄이 **세 곳에 글자까지 같게** 있었다(구간 고치기 mixin,
  /// 구간 카드, 고른 파일 화면). 한 곳만 `try`를 빠뜨리면 **그 칸에서 글자를
  /// 지우는 중에 앱이 터진다** — '12:3'처럼 치다 만 글은 모양이 아니다.
  static int? tryParseToMs(String value) {
    final text = value.trim();
    if (text.isEmpty) return null;
    try {
      return TimecodeService().parseToMs(text);
    } catch (_) {
      return null;
    }
  }

  int parseToMs(String normalized) {
    final m = RegExp(r'^(\d{2}):(\d{2})\.(\d{3})$').firstMatch(normalized)!;
    final mm = int.parse(m.group(1)!);
    final ss = int.parse(m.group(2)!);
    final ms = int.parse(m.group(3)!);
    return mm * 60000 + ss * 1000 + ms;
  }
}
