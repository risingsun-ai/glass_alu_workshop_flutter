import '../auth/rbac_models.dart';

class UserProfileDto {
  final String id;
  final String username;
  final String email;
  final String fullName;
  final String? branchId;
  final WorkshopRole role;
  final List<String> roles;
  final List<String> permissions;

  const UserProfileDto({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    this.branchId,
    required this.role,
    required this.roles,
    required this.permissions,
  });

  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    return UserProfileDto(
      id: (json['id'] ?? '').toString(),
      username: (json['username'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      fullName: (json['full_name'] ?? json['fullName'] ?? '') as String,
      branchId: (json['branch_id'] ?? json['branchId'])?.toString(),
      role: WorkshopRole.fromString((json['role'] ?? 'VIEWER') as String),
      roles: ((json['roles'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toList(),
      permissions:
          ((json['permissions'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'full_name': fullName,
        'branch_id': branchId,
        'role': role.value,
        'roles': roles,
        'permissions': permissions,
      };
}

class OAuthTokenResponse {
  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final String refreshToken;
  final String scope;
  final WorkshopRole primaryRole;
  final List<String> roles;
  final List<String> permissions;
  final UserProfileDto user;

  const OAuthTokenResponse({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    required this.refreshToken,
    required this.scope,
    required this.primaryRole,
    required this.roles,
    required this.permissions,
    required this.user,
  });

  factory OAuthTokenResponse.fromJson(Map<String, dynamic> json) {
    return OAuthTokenResponse(
      accessToken: (json['access_token'] ?? '') as String,
      tokenType: (json['token_type'] ?? 'Bearer') as String,
      expiresIn: (json['expires_in'] as num?)?.toInt() ?? 900,
      refreshToken: (json['refresh_token'] ?? '') as String,
      scope: (json['scope'] ?? 'openid profile workshop') as String,
      primaryRole: WorkshopRole.fromString((json['primary_role'] ?? 'VIEWER') as String),
      roles: ((json['roles'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toList(),
      permissions:
          ((json['permissions'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toList(),
      user: UserProfileDto.fromJson((json['user'] as Map<String, dynamic>?) ?? const {}),
    );
  }
}

class JwksDocument {
  final List<Map<String, dynamic>> keys;
  const JwksDocument({required this.keys});

  factory JwksDocument.fromJson(Map<String, dynamic> json) {
    return JwksDocument(
      keys: ((json['keys'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList(),
    );
  }
}

class CreateUserRequest {
  final String username;
  final String email;
  final String fullName;
  final String password;
  final WorkshopRole role;
  final String? branchId;

  const CreateUserRequest({
    required this.username,
    required this.email,
    required this.fullName,
    required this.password,
    required this.role,
    this.branchId,
  });

  Map<String, dynamic> toJson() => {
        'username': username,
        'email': email,
        'full_name': fullName,
        'password': password,
        'role': role.value,
        if (branchId != null) 'branch_id': branchId,
      };
}

class UpdateUserRbacRequest {
  final WorkshopRole role;
  final List<String> extraPermissions;
  final List<String> revokedPermissions;
  final bool isActive;

  const UpdateUserRbacRequest({
    required this.role,
    this.extraPermissions = const [],
    this.revokedPermissions = const [],
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
        'role': role.value,
        'extra_permissions': extraPermissions,
        'revoked_permissions': revokedPermissions,
        'is_active': isActive,
      };
}

class LockUserRequest {
  final int? durationMinutes;
  final String reason;

  const LockUserRequest({this.durationMinutes, required this.reason});

  Map<String, dynamic> toJson() => {
        if (durationMinutes != null) 'duration_minutes': durationMinutes,
        'reason': reason,
      };
}

class UpdateRolePermissionsRequest {
  final List<String> add;
  final List<String> remove;

  const UpdateRolePermissionsRequest({this.add = const [], this.remove = const []});

  Map<String, dynamic> toJson() => {'add': add, 'remove': remove};
}
