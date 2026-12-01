import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parrokit/data/models/user.dart';

/// 옛 `coins` 칸을 **읽을 때만** 패롯에 합친다. 문서는 고치지 않는다.
///
/// 전에는 읽으면서 `coins`를 지우고 `parrots`에 더해 썼다. 지금은 규칙이
/// 앱의 `parrots`·`coins` 쓰기를 막아서(firestore.rules) 그 쓰기는
/// permission-denied로 던지기만 했고, 그 때문에 옛 칸이 남은 문서는 읽기까지
/// 실패했다. 남의 문서라면 규칙이 바뀌기 전에도 쓸 수 없었다.
///
/// 칸을 실제로 옮기는 것은 서버다(functions/src/wallet.ts). 잔액을 고치는
/// 첫 장부 쓰기에서 `coins`를 지운다.
class CoinsToParrotsMigration {
  int readParrots(Map<String, dynamic> data) {
    final parrots = (data['parrots'] as num?)?.toInt() ?? 0;
    final coins = (data['coins'] as num?)?.toInt() ?? 0;
    return parrots + coins;
  }

  AppUser buildAppUser({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    return AppUser(
      id: uid,
      displayName: data[displayNameField],
      email: data['email'],
      photoUrl: data['photoUrl'],
      parrots: readParrots(data),
      crackers: (data['crackers'] as num?)?.toInt() ?? 0,
      // 구독으로 받은 패롯. 서버만 쓰고 앱은 읽기만 한다(5차).
      subParrots: (data['subParrots'] as num?)?.toInt() ?? 0,
      unreadNotificationCount:
          (data[unreadNotificationCountField] as num?)?.toInt() ?? 0,
      blockedUserIds: (data['blockedUserIds'] as List<dynamic>?)
              ?.map((value) => value.toString())
              .where((value) => value.isNotEmpty)
              .toList() ??
          const [],
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
      lastNicknameChangedAt: data['lastNicknameChangedAt'] != null
          ? (data['lastNicknameChangedAt'] as Timestamp).toDate()
          : null,
    );
  }
}
