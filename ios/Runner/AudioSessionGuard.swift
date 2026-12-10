// 블루투스 이어폰에서 '물먹은 소리'가 나지 않게 한다(사용자 요청 2026-12-03).
//
// 블루투스 이어폰은 두 가지 길로 소리를 낸다.
//   - A2DP: 음악용. 소리가 좋다. 이어폰 마이크는 못 쓴다.
//   - HFP : 통화용. 이어폰 마이크를 쓰는 대신 소리가 전화 음질로 떨어진다.
// 오디오 세션에 HFP를 허락(allowBluetooth)해 두면, 마이크를 쓸 수 있는 세션이
// 켜지는 순간 iOS가 이어폰을 통화용으로 돌린다. 그러면 우리 소리도, 같이 나던
// 다른 앱의 음악도 전화 음질이 된다.
//
// 우리 코드는 HFP를 청하지 않는다(lib/core/shared/utils/app_audio_session.dart).
// 그런데 음성 인식 플러그인(speech_to_text 7.4.0)은 듣기를 시작할 때마다 제
// 손으로 allowBluetooth를 넣고, 끌 방법을 주지 않는다. 그래서 세션 카테고리를
// 정하는 길목 셋에서 그 옵션 하나만 뺀다. 마이크는 폰 마이크를 쓰고, 소리는
// A2DP로 그대로 나간다.
//
// 플러그인이 나중에 바뀌어도, 새 플러그인이 들어와도 이 앱에서는 HFP가 켜지지
// 않는다. 이어폰 마이크로 말을 받아야 하는 기능이 생기면 이 파일부터 고친다.

import AVFoundation

enum AudioSessionGuard {
  /// 통화용 블루투스(HFP)를 허락하는 옵션. SDK에 따라 이름이
  /// allowBluetooth / allowBluetoothHFP로 달라서 값으로 적는다.
  static let handsFree = AVAudioSession.CategoryOptions(rawValue: 0x4)

  private static var installed = false

  /// 플러그인들이 세션을 만지기 전에 한 번 부른다(AppDelegate).
  static func install() {
    guard !installed else { return }
    installed = true
    swap(
      #selector(AVAudioSession.setCategory(_:options:)),
      #selector(AVAudioSession.pk_setCategory(_:options:)))
    swap(
      #selector(AVAudioSession.setCategory(_:mode:options:)),
      #selector(AVAudioSession.pk_setCategory(_:mode:options:)))
    swap(
      #selector(AVAudioSession.setCategory(_:mode:policy:options:)),
      #selector(AVAudioSession.pk_setCategory(_:mode:policy:options:)))
  }

  /// HFP만 뺀 옵션.
  static func withoutHandsFree(
    _ options: AVAudioSession.CategoryOptions
  ) -> AVAudioSession.CategoryOptions {
    guard options.contains(handsFree) else { return options }
    NSLog("[AudioSessionGuard] 통화용 블루투스(HFP) 옵션을 뺐다")
    return options.subtracting(handsFree)
  }

  private static func swap(_ original: Selector, _ replacement: Selector) {
    guard
      let from = class_getInstanceMethod(AVAudioSession.self, original),
      let to = class_getInstanceMethod(AVAudioSession.self, replacement)
    else {
      NSLog(
        "[AudioSessionGuard] 바꿔 끼울 길을 찾지 못했다: %@",
        NSStringFromSelector(original))
      return
    }
    method_exchangeImplementations(from, to)
  }
}

// 바꿔 끼운 뒤에는 pk_ 이름으로 부르면 원래 것이 불린다. 그래서 아래 셋은
// 자기 자신을 부르는 것처럼 보여도 옵션만 고쳐서 원래 길로 넘기는 것이다.
extension AVAudioSession {
  @objc dynamic func pk_setCategory(
    _ category: AVAudioSession.Category,
    options: AVAudioSession.CategoryOptions
  ) throws {
    try pk_setCategory(
      category, options: AudioSessionGuard.withoutHandsFree(options))
  }

  @objc dynamic func pk_setCategory(
    _ category: AVAudioSession.Category,
    mode: AVAudioSession.Mode,
    options: AVAudioSession.CategoryOptions
  ) throws {
    try pk_setCategory(
      category, mode: mode,
      options: AudioSessionGuard.withoutHandsFree(options))
  }

  @objc dynamic func pk_setCategory(
    _ category: AVAudioSession.Category,
    mode: AVAudioSession.Mode,
    policy: AVAudioSession.RouteSharingPolicy,
    options: AVAudioSession.CategoryOptions
  ) throws {
    try pk_setCategory(
      category, mode: mode, policy: policy,
      options: AudioSessionGuard.withoutHandsFree(options))
  }
}
