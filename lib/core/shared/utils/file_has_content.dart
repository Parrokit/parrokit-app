// 파일이 있고 비어 있지 않은지(정리 잡 반복 302).
//
// 받아 둔 영상·썸네일을 다시 쓸지 정할 때마다 `await f.exists() &&
// await f.length() > 0`을 손으로 적었다(다섯 파일, 열네 자리). 한 자리만
// `exists()`로 줄면 받다 끊겨 0바이트로 남은 파일을 멀쩡한 것으로 보고
// 재생·썸네일이 빈다.

import 'dart:io';

/// [file]이 있고 한 바이트라도 들어 있으면 참.
Future<bool> fileHasContent(File file) async =>
    await file.exists() && await file.length() > 0;
