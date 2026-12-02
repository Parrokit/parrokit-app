// 구글 드라이브 저장소의 폴더·파일 길(정리 잡 반복 221, 커버리지 27/378이던 파일 묶기).
//
// 드라이브에 둔 클립은 사용자 데이터다. 이 파일은 `Parrokit/` 아래 폴더를 찾거나 만들고,
// 찾은 폴더 id를 **계정마다** 기기에 적어 두고(SharedPreferences), 다음에는 그 id가 아직
// 살아 있는 폴더인지 물어 다시 쓴다. 여기가 틀리면 폴더가 둘로 갈라져 파일이 흩어진다.
//
// `http.Client()`로 부르는 길은 `http.runWithClient`로 가짜 드라이브에 붙인다. `dart:io`
// HttpClient로 부르는 길(파일 올리기·JSON 올리기·용량 조회)은 이 테스트 밖이다.
//
// 실행: flutter test test/core/infrastructure/google_drive_storage_service_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:parrokit/core/infrastructure/services/cloud/google_drive_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _folderMime = 'application/vnd.google-apps.folder';

class _Auth implements GoogleSignInAuthentication {
  _Auth(this.accessToken);
  @override
  final String? accessToken;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Account implements GoogleSignInAccount {
  _Account(this.email, {this.token = 'tok'});
  @override
  final String email;
  final String? token;
  @override
  Future<GoogleSignInAuthentication> get authentication async => _Auth(token);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SignIn implements GoogleSignIn {
  _Account? silent;
  _Account? interactive;
  final calls = <String>[];

  @override
  Future<GoogleSignInAccount?> signInSilently({
    bool suppressErrors = true,
    bool reAuthenticate = false,
  }) async {
    calls.add('silent');
    return silent;
  }

  @override
  Future<GoogleSignInAccount?> signIn() async {
    calls.add('signIn');
    return interactive;
  }

  @override
  Future<GoogleSignInAccount?> signOut() async {
    calls.add('signOut');
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 기억 속 드라이브. 받은 요청을 `METHOD 경로` 꼴로 적는다.
class _Drive {
  final items = <String, Map<String, dynamic>>{};
  final log = <String>[];
  final authHeaders = <String?>[];
  int _next = 0;

  /// 이 꼴로 시작하는 요청에 이 상태 코드를 돌려준다.
  final failWith = <String, int>{};

  String add(String name,
      {String parent = 'root',
      String mime = _folderMime,
      bool trashed = false,
      String content = ''}) {
    final id = 'id${_next++}';
    items[id] = {
      'id': id,
      'name': name,
      'parents': [parent],
      'mimeType': mime,
      'trashed': trashed,
      'content': content,
    };
    return id;
  }

  List<Map<String, dynamic>> foldersNamed(String name) => items.values
      .where((f) => f['name'] == name && f['mimeType'] == _folderMime)
      .toList();

  Future<http.Response> handle(http.Request req) async {
    final path = req.url.path;
    final key = '${req.method} $path';
    log.add(key);
    authHeaders.add(req.headers['Authorization']);
    for (final e in failWith.entries) {
      if (key.startsWith(e.key)) return http.Response('boom', e.value);
    }
    const base = '/drive/v3/files';
    if (path == base && req.method == 'GET') {
      return _json({'files': _query(req.url.queryParameters['q'] ?? '')});
    }
    if (path == base && req.method == 'POST') {
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      final id = add(body['name'] as String,
          parent: (body['parents'] as List).first as String,
          mime: body['mimeType'] as String);
      return _json({'id': id, 'name': body['name']});
    }
    final id = path.substring(base.length + 1);
    final item = items[id];
    if (item == null) return http.Response('not found', 404);
    if (req.method == 'DELETE') {
      items.remove(id);
      return http.Response('', 204);
    }
    if (req.url.queryParameters['alt'] == 'media') {
      return http.Response.bytes(utf8.encode(item['content'] as String), 200);
    }
    return _json(Map.of(item)..remove('content'));
  }

  List<Map<String, dynamic>> _query(String q) {
    final parent = RegExp(r"'([^']*)' in parents").firstMatch(q)!.group(1);
    final nameMatch =
        RegExp(r"name = '((?:[^'\\]|\\.)*)'").firstMatch(q)?.group(1);
    final name = nameMatch?.replaceAllMapped(
        RegExp(r'\\(.)'), (m) => m.group(1)!);
    final onlyFolders = q.contains("mimeType = '$_folderMime'");
    return items.values
        .where((f) =>
            (f['parents'] as List).contains(parent) &&
            f['trashed'] != true &&
            (name == null || f['name'] == name) &&
            (!onlyFolders || f['mimeType'] == _folderMime))
        .map((f) => {'id': f['id'], 'name': f['name']})
        .toList();
  }

  http.Response _json(Object body) => http.Response(jsonEncode(body), 200,
      headers: {'content-type': 'application/json; charset=utf-8'});
}

void main() {
  late _SignIn signIn;
  late _Drive drive;
  late GoogleDriveStorageService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    signIn = _SignIn()..silent = _Account('me@x.com');
    drive = _Drive();
    service = GoogleDriveStorageService(googleSignIn: signIn);
  });

  /// 가짜 드라이브에 붙여 돈다.
  Future<T> onDrive<T>(Future<T> Function() body) =>
      http.runWithClient(body, () => MockClient(drive.handle));

  Future<Map<String, Object>> cachedIds() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final k in prefs.getKeys()) k: prefs.get(k)!,
    };
  }

  group('계정', () {
    test('계정 키는 메일, 메일이 비면 unknown, 연결 없으면 null', () async {
      expect(await service.currentAccountKey(), 'me@x.com');
      signIn.silent = _Account('');
      expect(await service.currentAccountKey(), 'unknown');
      signIn.silent = null;
      expect(await service.currentAccountKey(), isNull);
      expect(await service.hasConnectedAccount(), isFalse);
    });

    test('연결은 조용히 먼저, 없을 때만 창을 띄운다. 끊기는 로그아웃', () async {
      await service.connect();
      expect(signIn.calls, ['silent']);
      signIn.calls.clear();
      signIn.silent = null;
      signIn.interactive = _Account('b@x.com');
      final account = await service.connect();
      expect(account?.email, 'b@x.com');
      expect(signIn.calls, ['silent', 'signIn']);
      await service.disconnect();
      expect(signIn.calls.last, 'signOut');
    });

    test('쓰는 길은 연결이 없으면 던지고 드라이브를 안 부른다', () async {
      signIn.silent = null;
      await onDrive(() async {
        await expectLater(service.deleteFile('f'),
            throwsA(isA<StateError>().having(
                (e) => e.message, 'message', contains('연결이 필요'))));
        await expectLater(service.fetchFileMetadata('f'), throwsStateError);
        await expectLater(
            service.downloadClipFile(
                fileId: 'f', destination: File('${Directory.systemTemp.path}/x')),
            throwsStateError);
      });
      expect(drive.log, isEmpty);
    });

    test('읽는 길은 연결이 없으면 빈 것을 돌려주고 드라이브를 안 부른다', () async {
      signIn.silent = null;
      await onDrive(() async {
        expect(await service.listClipFolders(), isEmpty);
        expect(await service.listFilesInFolderPath(['groups']), isEmpty);
        expect(await service.listFilesInFolder('f'), isEmpty);
        expect(await service.downloadFileContent('f'), isNull);
      });
      expect(drive.log, isEmpty);
    });

    test('접근 토큰이 비면 던진다', () async {
      signIn.silent = _Account('me@x.com', token: '');
      await onDrive(() async {
        await expectLater(service.deleteFile('f'), throwsStateError);
      });
      expect(drive.log, isEmpty);
    });
  });

  group('파일 하나', () {
    test('지우기: 있으면 지우고, 이미 없으면(404) 조용히 끝, 다른 실패는 던진다', () async {
      final id = drive.add('a.mp4', mime: 'video/mp4');
      await onDrive(() async {
        await service.deleteFile(id);
        expect(drive.items, isEmpty);
        await service.deleteFile(id); // 404
        drive.failWith['DELETE'] = 500;
        await expectLater(service.deleteFile('zz'), throwsStateError);
      });
      expect(drive.authHeaders.toSet(), {'Bearer tok'});
    });

    test('메타데이터: 있으면 맵, 없으면 null, 다른 실패는 던진다', () async {
      final id = drive.add('a.mp4', mime: 'video/mp4');
      await onDrive(() async {
        expect((await service.fetchFileMetadata(id))?['name'], 'a.mp4');
        expect(await service.fetchFileMetadata('nope'), isNull);
        drive.failWith['GET /drive/v3/files/'] = 500;
        await expectLater(service.fetchFileMetadata(id), throwsStateError);
      });
    });

    test('글 내려받기: 있으면 내용, 실패면 null', () async {
      final id = drive.add('m.json', mime: 'application/json', content: '{"a":1}');
      await onDrive(() async {
        expect(await service.downloadFileContent(id), '{"a":1}');
        expect(await service.downloadFileContent('nope'), isNull);
      });
    });

    test('파일 내려받기: 폴더를 만들어 쓰고 진행을 알린다, 실패면 던지고 파일을 안 만든다', () async {
      final dir = await Directory.systemTemp.createTemp('drive_test');
      addTearDown(() => dir.delete(recursive: true));
      final id = drive.add('a.mp4', mime: 'video/mp4', content: 'VIDEO');
      final progress = <String>[];
      await onDrive(() async {
        final out = await service.downloadClipFile(
          fileId: id,
          destination: File('${dir.path}/sub/a.mp4'),
          onProgress: (c, t, m) => progress.add('$c/$t'),
        );
        expect(await out.readAsString(), 'VIDEO');
        expect(progress, ['0/0', '1/1']);

        final missing = File('${dir.path}/sub/b.mp4');
        await expectLater(
            service.downloadClipFile(fileId: 'nope', destination: missing),
            throwsStateError);
        expect(missing.existsSync(), isFalse);
      });
    });
  });

  group('폴더 목록', () {
    test('파일 목록은 이름→id, 이름이나 id가 없는 것은 뺀다, 실패면 빈 맵', () async {
      final folder = drive.add('groups');
      final a = drive.add('a.json', parent: folder, mime: 'application/json');
      drive.add('gone.json',
          parent: folder, mime: 'application/json', trashed: true);
      await onDrive(() async {
        expect(await service.listFilesInFolder(folder), {'a.json': a});
        drive.failWith['GET /drive/v3/files'] = 500;
        expect(await service.listFilesInFolder(folder), isEmpty);
      });
    });
  });

  group('Parrokit 폴더 찾기·만들기', () {
    test('처음이면 Parrokit/clips를 만들고 계정별로 id를 적어 둔다', () async {
      await onDrive(() async {
        expect(await service.listClipFolders(), isEmpty);
      });
      final root = drive.foldersNamed('Parrokit').single;
      final clips = drive.foldersNamed('clips').single;
      expect(root['parents'], ['root']);
      expect(clips['parents'], [root['id']]);
      final ids = await cachedIds();
      expect(ids['google_drive_folder_id_me@x.com_root'], root['id']);
      expect(ids['google_drive_folder_id_me@x.com_Parrokit__clips'], clips['id']);
    });

    test('클립 폴더 목록은 clips 아래 폴더의 (이름, id)', () async {
      final root = drive.add('Parrokit');
      final clips = drive.add('clips', parent: root);
      final c1 = drive.add('doc1', parent: clips);
      drive.add('note.txt', parent: clips, mime: 'text/plain');
      await onDrive(() async {
        expect(await service.listClipFolders(), [('doc1', c1)]);
      });
      expect(drive.log.where((l) => l.startsWith('POST')), isEmpty,
          reason: '있는 폴더는 다시 만들지 않는다');
    });

    test('두 번째는 적어 둔 id를 확인만 하고 찾거나 만들지 않는다', () async {
      await onDrive(() => service.listClipFolders());
      drive.log.clear();
      await onDrive(() => service.listClipFolders());
      expect(drive.log.where((l) => l.startsWith('POST')), isEmpty);
      final root = drive.foldersNamed('Parrokit').single['id'];
      final clips = drive.foldersNamed('clips').single['id'];
      expect(drive.log.take(2),
          ['GET /drive/v3/files/$root', 'GET /drive/v3/files/$clips']);
    });

    test('적어 둔 폴더가 휴지통에 있으면 새로 찾거나 만들고 id를 바꿔 적는다', () async {
      await onDrive(() => service.listClipFolders());
      final oldRoot = drive.foldersNamed('Parrokit').single['id'] as String;
      drive.items[oldRoot]!['trashed'] = true;
      await onDrive(() => service.listClipFolders());
      final live = drive
          .foldersNamed('Parrokit')
          .where((f) => f['trashed'] != true)
          .single['id'];
      expect(live, isNot(oldRoot));
      expect((await cachedIds())['google_drive_folder_id_me@x.com_root'], live);
    });

    test('적어 둔 id가 폴더가 아니면 다시 찾는다', () async {
      final file = drive.add('Parrokit', mime: 'text/plain');
      SharedPreferences.setMockInitialValues(
          {'google_drive_folder_id_me@x.com_root': file});
      await onDrive(() => service.listFilesInFolderPath(const []));
      expect(drive.foldersNamed('Parrokit'), hasLength(1));
      expect((await cachedIds())['google_drive_folder_id_me@x.com_root'],
          drive.foldersNamed('Parrokit').single['id']);
    });

    test('계정이 다르면 적어 둔 것도 따로다', () async {
      await onDrive(() => service.listClipFolders());
      signIn.silent = _Account('other@x.com');
      await onDrive(() => service.listClipFolders());
      final keys = (await cachedIds()).keys.toSet();
      expect(keys, containsAll([
        'google_drive_folder_id_me@x.com_root',
        'google_drive_folder_id_other@x.com_root',
      ]));
    });

    test('이름의 작은따옴표는 검색 글에서 풀어 쓴다', () async {
      final root = drive.add('Parrokit');
      final odd = drive.add("it's", parent: root);
      final f = drive.add('a.json', parent: odd, mime: 'application/json');
      await onDrive(() async {
        expect(await service.listFilesInFolderPath(["it's"]), {'a.json': f});
      });
      expect(drive.foldersNamed("it's"), hasLength(1));
    });

    test('지금 동작(결함 후보): 이름 찾기가 실패하면 있는 폴더를 두고 하나 더 만든다', () async {
      drive.add('Parrokit');
      drive.failWith['GET /drive/v3/files'] = 503;
      await onDrive(() => service.listFilesInFolderPath(const []));
      expect(drive.foldersNamed('Parrokit'), hasLength(2));
    });
  });
}
