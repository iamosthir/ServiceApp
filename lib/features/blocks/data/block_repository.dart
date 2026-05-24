import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';
import '../../../core/models/paginated_response.dart';

/// A single blocked user entry returned by the API.
class BlockedUserModel {
  final int id;
  final int userId;
  final String userUuid;
  final String fullName;
  final DateTime? createdAt;

  const BlockedUserModel({
    required this.id,
    required this.userId,
    required this.userUuid,
    required this.fullName,
    this.createdAt,
  });

  factory BlockedUserModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return BlockedUserModel(
      id: json['id'] as int,
      userId: user['id'] as int? ?? 0,
      userUuid: user['uuid'] as String? ?? '',
      fullName: user['full_name'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}

/// Custom response for blocked users list.
class BlocksResponse {
  final List<BlockedUserModel> blocks;
  final PaginationMeta meta;

  const BlocksResponse({required this.blocks, required this.meta});
}

class BlockRepository extends BaseRepository {
  BlockRepository(super.dio);

  /// `GET /blocks` — paginated list of blocked users.
  Future<Result<BlocksResponse>> listBlocks({
    int page = 1,
    int perPage = 20,
  }) {
    return get<BlocksResponse>(
      ApiEndpoints.blocks.list,
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
      mapper: (json) {
        final map = json as Map<String, dynamic>;
        final rawList = map['blocks'] as List? ?? [];
        final items = rawList
            .whereType<Map<String, dynamic>>()
            .map(BlockedUserModel.fromJson)
            .toList();

        final metaJson = map['meta'] is Map<String, dynamic>
            ? map['meta'] as Map<String, dynamic>
            : map;

        return BlocksResponse(
          blocks: items,
          meta: PaginationMeta.fromJson(metaJson),
        );
      },
    );
  }

  /// `POST /blocks` — block a user.
  Future<Result<void>> blockUser(int userId) {
    return post<void>(
      ApiEndpoints.blocks.create,
      data: {'user_id': userId},
      mapper: (_) {},
    );
  }

  /// `DELETE /blocks/{userId}` — unblock a user.
  Future<Result<void>> unblockUser(int userId) {
    return delete<void>(
      ApiEndpoints.blocks.unblock(userId.toString()),
      mapper: (_) {},
    );
  }
}

final blockRepositoryProvider = Provider<BlockRepository>((ref) {
  return BlockRepository(ref.watch(dioProvider));
});
