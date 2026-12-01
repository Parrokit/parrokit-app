// Google Drive 저장은 더 쓰지 않는다(5차). 새로 연동하는 길이 화면에 없어야
// 하고, 이미 연동한 사람에게는 해제만 남는다.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _code(String path) => File(path)
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

const _storageSheet =
    'lib/features/settings/more/presentation/sections/remote_storage_section.dart';
const _dataSection =
    'lib/features/settings/more/presentation/sections/data_section.dart';
const _libraryFolder =
    'lib/features/collection/library/presentation/sections/library_folder_section.dart';

void main() {
  test('새로 연동하는 버튼이 없다', () {
    final code = _code(_storageSheet);
    expect(code, isNot(contains('구글 드라이브 연동하기')));
    expect(code, isNot(contains('provider.connectGoogleDrive()')));
  });

  test('이미 연동한 사람에게만 Drive 칸과 해제를 보여 준다', () {
    final code = _code(_storageSheet);
    expect(code, contains("if (context.watch<ClipProvider>().hasGoogleDriveLinked)"));
    // 422에서 묻는 창과 알림을 drive_disconnect.dart 한 곳으로 모았다.
    expect(code, contains('confirmAndDisconnectGoogleDrive(context)'));
    expect(code, contains('driveDisconnectConfirmLabel'));
  });

  test('보관함 저장 공간 카드에도 새로 연동하는 길이 없다', () {
    // 더보기 시트에서만 뺐더니 보관함 카드에 '구글 드라이브 연동하기'가 남아
    // 있었다. 없어진 기능을 누를 수 있게 두면 안 된다.
    final code = _code(_libraryFolder);
    expect(code, isNot(contains('구글 드라이브 연동하기')));
    expect(code, isNot(contains('provider.connectGoogleDrive()')));
    expect(code, contains('if (isLinked)'));
    expect(code, contains('confirmAndDisconnectGoogleDrive(context)'));
  });

  test("기기에 둔 파일을 '로컬'이라 부르지 않는다", () {
    // 저장 칩과 '받아 둔 영상' 화면은 '이 기기'로 바꿨는데, 보관함 카드 제목과
    // Drive 해제 진행 글만 앱 안쪽 말이 남아 있었다.
    for (final path in [
      _libraryFolder,
      'lib/core/state/provider/clip_provider.dart',
      'lib/core/domain/collection_clip/data/repositories/clip_migration_repository_impl.dart',
    ]) {
      for (final line in File(path).readAsLinesSync()) {
        if (line.trimLeft().startsWith('//')) continue;
        // 사람에게 보이는 글(따옴표 안)에만 해당한다. 변수·상수 이름은 둔다.
        for (final match in RegExp(r"'[^']*'").allMatches(line)) {
          final text = match.group(0)!;
          if (!RegExp(r'[가-힣]').hasMatch(text)) continue;
          expect(text.contains('로컬'), isFalse, reason: '$path: $text');
        }
      }
    }
  });

  // 위의 검사 둘은 **파일을 이름으로 적어** 보고 있었다(저장 시트와 보관함
  // 카드). 그 목록 밖에 새 화면이 생기면 그냥 지나간다 — 반복 122·129·131·
  // 133·135에서 목록 가드가 다섯 번 놓쳤고, 아래 '로컬'에서 **여섯 번째**가
  // 나왔다. 이제 `lib/` 전체를 범위로 본다(정리 잡 반복 143).
  group('범위로 본다', () {
    Iterable<File> libFiles() => Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => !file.path.endsWith('.g.dart'));

    test('어느 화면에도 새로 연동하는 글이 없다', () {
      final offenders = libFiles()
          .where((file) => _code(file.path).contains('구글 드라이브 연동'))
          .map((file) => file.path)
          .toList();
      expect(offenders, isEmpty, reason: '없어진 기능을 누를 수 있게 두면 안 된다');
    });

    /// `connectGoogleDrive`를 **아직 들고 있는** 자리. 까닭을 적어 둔다
    /// (`audio_focus_guard_test` 꼴). 화면이 부르지 않을 뿐, 길 자체는
    /// 남아 있다 — 지우는 것은 승인이 필요하다.
    const chain = {
      // 화면이 부르던 입구(지금은 부르는 화면이 없다).
      'lib/core/state/provider/clip_provider.dart',
      // 실제로 연동을 거는 곳.
      'lib/core/domain/collection_clip/data/repositories/clip_migration_repository_impl.dart',
      // 그 계약.
      'lib/core/domain/collection_clip/domain/repositories/clip_migration_repository.dart',
    };

    test('화면은 연동을 부르지 않는다', () {
      // **`dis`connectGoogleDrive와 `confirmAndDis…`를 집지 않게** 앞 글자까지
      // 본다. 처음엔 그냥 글자로 찾았다가 해제하는 자리 셋을 끌고 왔다
      // (반복 107: 넓게 잡은 가드가 엉뚱한 것을 집는다).
      final call = RegExp(r'(?<![A-Za-z])connectGoogleDrive\(');
      final callers = libFiles()
          .where((file) => call.hasMatch(_code(file.path)))
          .map((file) => file.path)
          .toSet();
      expect(callers.difference(chain), isEmpty,
          reason: '새로 연동하는 길은 화면에 없다');
    });

    test('남아 있다고 적어 둔 파일은 실제로 있다', () {
      for (final path in chain) {
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    });

    /// 사람에게 보이는 글에서 '로컬'을 쓰지 않는 규칙의 **예외 하나**.
    ///
    /// 반복 143에서 범위로 보니 여기 셋이 걸렸다('로컬 파일을 찾을 수
    /// 없습니다.' 등). 던지는 말인데, **짧은 한국어라 사용자에게 그대로
    /// 보인다**(`userErrorMessage`의 규칙). 글귀를 고치는 것은 이 잡의
    /// 범위 밖이라 사용자 몫으로 적어 두고, 여기서만 뺀다.
    const knownLocal = {
      'lib/core/domain/collection_clip/data/datasources/clip_file_sync_datasource.dart',
    };

    test("사람에게 보이는 글에 '로컬'이 없다", () {
      final offenders = <String>[];
      for (final file in libFiles()) {
        if (knownLocal.contains(file.path)) continue;
        for (final line in file.readAsLinesSync()) {
          if (line.trimLeft().startsWith('//')) continue;
          for (final match in RegExp(r"'[^']*'").allMatches(line)) {
            final text = match.group(0)!;
            if (!RegExp(r'[가-힣]').hasMatch(text)) continue;
            if (text.contains('로컬')) offenders.add('${file.path}: $text');
          }
        }
      }
      expect(offenders, isEmpty, reason: "'이 기기'라고 쓴다");
    });

    test('예외로 적어 둔 자리는 아직 그대로다', () {
      // 고쳐지면 이 예외를 지워야 한다. 남겨 두면 다음에 생기는 것을 덮는다.
      for (final path in knownLocal) {
        expect(_code(path), contains('로컬'), reason: '$path: 고쳤으면 예외를 지운다');
      }
    });
  });

  test('더보기 줄 제목에서 Google Drive를 뺐다', () {
    final code = _code(_dataSection);
    expect(code, contains("title: '저장 용량'"));
    expect(code, isNot(contains("'저장 용량 · Google Drive'")));
    // 연동이 남아 있는 사람에게만 그 사실을 적는다.
    expect(code, contains("if (driveLinked)"));
  });
}
