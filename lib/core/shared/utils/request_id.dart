import 'dart:math';

final Random _sharedRandom = Random();

/// 요청에 이 id를 싣는 칸 이름(정리 잡 반복 177). 서버는
/// `requestIdOf(request.data?.requestId)`로 읽는다. 이름이 틀리면 서버는 **칸이
/// 없다고 보고 새 id를 만든다** - 꼴이 틀린 것과 같은 일이 난다(다시 청해도
/// 알아보지 못해 두 번 깎이거나 두 번 받는다). `request_id_field_test`가 서버와
/// 맞춘다.
const String requestIdField = 'requestId';

/// 서버 장부 키에 쓰는 요청 id를 만든다. 꼴은 `{앞머리}{지금 시각(µs)}{난수}`.
///
/// 서버(`functions/src/wallet.ts`의 `requestIdOf`)는 `[A-Za-z0-9_-]{8,64}`만
/// 받는다. 그 꼴이 아니면 **말없이 다른 id를 만들어 쓴다.** 그러면 같은 id를
/// 다시 보내도 서버가 알아보지 못해서 두 번 깎이거나 두 번 받는다. 그래서
/// 만드는 곳을 여기 하나로 두고 꼴을 시험으로 묶는다.
///
/// 여기는 **만들기만** 한다. 같은 일을 다시 청할 때 지난 id를 다시 쓸지 새로
/// 만들지는 부르는 쪽이 정한다(환전과 몫 사기는 끝날 때까지 같은 id를 들고
/// 있고, 연습 보상은 부를 때마다 새로 만든다).
String newLedgerRequestId(String prefix, {Random? random}) =>
    '$prefix${DateTime.now().microsecondsSinceEpoch}'
    '${(random ?? _sharedRandom).nextInt(1 << 20)}';
