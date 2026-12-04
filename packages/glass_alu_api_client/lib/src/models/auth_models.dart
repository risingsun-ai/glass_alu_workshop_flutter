import '../auth/rbac_models.dart';

class UserProfileDto {
  final String id;
  final String username;
  final String email;
  final String fullName;
  final String? branchId;
  final String? branchCode;
  final String? branchName;
  final WorkshopRole role;
  final List<String> roles;
  final List<String> permissions;

  const UserProfileDto({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    this.branchId,
    this.branchCode,
    this.branchName,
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
      branchCode: (json['branch_code'] ?? json['branchCode']) as String?,
      branchName: (json['branch_name'] ?? json['branchName']) as String?,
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
        'branch_code': branchCode,
        'branch_name': branchName,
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

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'token_type': tokenType,
        'expires_in': expiresIn,
        'refresh_token': refreshToken,
        'scope': scope,
        'primary_role': primaryRole.value,
        'roles': roles,
        'permissions': permissions,
        'user': user.toJson(),
      };
}

class JwkPublicKey {
  final String alg;
  final String? crv;
  final String? e;
  final String kid;
  final String kty;
  final String? n;
  final String use;
  final String? x;
  final String? y;

  const JwkPublicKey({
    required this.alg,
    this.crv,
    this.e,
    required this.kid,
    required this.kty,
    this.n,
    required this.use,
    this.x,
    this.y,
  });

  factory JwkPublicKey.fromJson(Map<String, dynamic> json) {
    return JwkPublicKey(
      alg: (json['alg'] ?? '') as String,
      crv: json['crv'] as String?,
      e: json['e'] as String?,
      kid: (json['kid'] ?? '') as String,
      kty: (json['kty'] ?? '') as String,
      n: json['n'] as String?,
      use: (json['use'] ?? 'sig') as String,
      x: json['x'] as String?,
      y: json['y'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'alg': alg,
        if (crv != null) 'crv': crv,
        if (e != null) 'e': e,
        'kid': kid,
        'kty': kty,
        if (n != null) 'n': n,
        'use': use,
        if (x != null) 'x': x,
        if (y != null) 'y': y,
      };
}

class JwksDocument {
  final List<JwkPublicKey> keys;
  const JwksDocument({required this.keys});

  factory JwksDocument.fromJson(Map<String, dynamic> json) {
    return JwksDocument(
      keys: ((json['keys'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(JwkPublicKey.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'keys': keys.map((k) => k.toJson()).toList(),
      };
}

class LoginRequest {
  final String username;
  final String password;
  final String? clientId;

  const LoginRequest({
    required this.username,
    required this.password,
    this.clientId,
  });

  Map<String, dynamic> toJson() => {
        'username': username,
        'password': password,
        if (clientId != null) 'client_id': clientId,
      };
}

class LogoutRequest {
  final String? refreshToken;
  const LogoutRequest({this.refreshToken});

  Map<String, dynamic> toJson() => {
        if (refreshToken != null) 'refresh_token': refreshToken,
      };
}

class LogoutResponseDto {
  final String revokedJti;
  final String status;

  const LogoutResponseDto({required this.revokedJti, required this.status});

  factory LogoutResponseDto.fromJson(Map<String, dynamic> json) {
    return LogoutResponseDto(
      revokedJti: (json['revoked_jti'] ?? '').toString(),
      status: (json['status'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'revoked_jti': revokedJti,
        'status': status,
      };
}

class OAuthTokenRequest {
  final String grantType; // 'password', 'authorization_code', 'refresh_token'
  final String? clientId;
  final String? username;
  final String? password;
  final String? code;
  final String? codeVerifier;
  final String? redirectUri;
  final String? refreshToken;
  final String? scope;

  const OAuthTokenRequest({
    required this.grantType,
    this.clientId,
    this.username,
    this.password,
    this.code,
    this.codeVerifier,
    this.redirectUri,
    this.refreshToken,
    this.scope,
  });

  Map<String, dynamic> toJson() => {
        'grant_type': grantType,
        if (clientId != null) 'client_id': clientId,
        if (username != null) 'username': username,
        if (password != null) 'password': password,
        if (code != null) 'code': code,
        if (codeVerifier != null) 'code_verifier': codeVerifier,
        if (redirectUri != null) 'redirect_uri': redirectUri,
        if (refreshToken != null) 'refresh_token': refreshToken,
        if (scope != null) 'scope': scope,
      };
}

class OobAuthorizeResponseDto {
  final String code;
  final int expiresIn;
  final String? state;

  const OobAuthorizeResponseDto({
    required this.code,
    required this.expiresIn,
    this.state,
  });

  factory OobAuthorizeResponseDto.fromJson(Map<String, dynamic> json) {
    return OobAuthorizeResponseDto(
      code: (json['code'] ?? '') as String,
      expiresIn: (json['expires_in'] as num?)?.toInt() ?? 0,
      state: json['state'] as String?,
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

class UserAdminDto {
  final String id;
  final String username;
  final String email;
  final String fullName;
  final String? branchId;
  final String? branchCode;
  final String? branchName;
  final String role;
  final bool isActive;
  final List<String> extraPermissions;
  final List<String> revokedPermissions;
  final int failedLoginAttempts;
  final String? lockedUntil;
  final String? lockReason;
  final String? lockedBy;
  final String? lastLoginAt;
  final String createdAt;
  final String updatedAt;

  const UserAdminDto({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    this.branchId,
    this.branchCode,
    this.branchName,
    required this.role,
    required this.isActive,
    this.extraPermissions = const [],
    this.revokedPermissions = const [],
    this.failedLoginAttempts = 0,
    this.lockedUntil,
    this.lockReason,
    this.lockedBy,
    this.lastLoginAt,
    required this.createdAt,
    this.updatedAt = '',
  });

  factory UserAdminDto.fromJson(Map<String, dynamic> json) {
    return UserAdminDto(
      id: (json['id'] ?? '').toString(),
      username: (json['username'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      fullName: (json['full_name'] ?? '') as String,
      branchId: json['branch_id']?.toString(),
      branchCode: json['branch_code'] as String?,
      branchName: json['branch_name'] as String?,
      role: (json['role'] ?? 'VIEWER') as String,
      isActive: (json['is_active'] as bool?) ?? true,
      extraPermissions: ((json['extra_permissions'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      revokedPermissions: ((json['revoked_permissions'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      failedLoginAttempts: (json['failed_login_attempts'] as num?)?.toInt() ?? 0,
      lockedUntil: json['locked_until'] as String?,
      lockReason: json['lock_reason'] as String?,
      lockedBy: json['locked_by'] as String?,
      lastLoginAt: json['last_login_at'] as String?,
      createdAt: (json['created_at'] ?? '') as String,
      updatedAt: (json['updated_at'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'full_name': fullName,
        'branch_id': branchId,
        'branch_code': branchCode,
        'branch_name': branchName,
        'role': role,
        'is_active': isActive,
        'extra_permissions': extraPermissions,
        'revoked_permissions': revokedPermissions,
        'failed_login_attempts': failedLoginAttempts,
        'locked_until': lockedUntil,
        'lock_reason': lockReason,
        'locked_by': lockedBy,
        'last_login_at': lastLoginAt,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}

class CreatedUserDto {
  final String id;
  final String username;
  final String email;
  final String fullName;
  final String? branchId;
  final WorkshopRole role;
  final bool isActive;

  const CreatedUserDto({
    required this.id,
    required this.username,
    required this.email,
    this.fullName = '',
    this.branchId,
    required this.role,
    required this.isActive,
  });

  factory CreatedUserDto.fromJson(Map<String, dynamic> json) {
    return CreatedUserDto(
      id: (json['id'] ?? '').toString(),
      username: (json['username'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      fullName: (json['full_name'] ?? '') as String,
      branchId: json['branch_id']?.toString(),
      role: WorkshopRole.fromString((json['role'] ?? 'VIEWER') as String),
      isActive: (json['is_active'] as bool?) ?? true,
    );
  }
}

class UpdatedUserRbacDto {
  final String userId;
  final WorkshopRole role;
  final List<String> inheritedRoles;
  final List<String> effectivePermissions;
  final bool isActive;

  const UpdatedUserRbacDto({
    required this.userId,
    required this.role,
    this.inheritedRoles = const [],
    this.effectivePermissions = const [],
    required this.isActive,
  });

  factory UpdatedUserRbacDto.fromJson(Map<String, dynamic> json) {
    return UpdatedUserRbacDto(
      userId: (json['user_id'] ?? '').toString(),
      role: WorkshopRole.fromString((json['role'] ?? 'VIEWER') as String),
      inheritedRoles: ((json['inherited_roles'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      effectivePermissions: ((json['effective_permissions'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      isActive: (json['is_active'] as bool?) ?? true,
    );
  }
}

class LockUserResponseDto {
  final String userId;
  final String status;
  final String lockedUntil;
  final String reason;
  final String lockedBy;

  const LockUserResponseDto({
    required this.userId,
    required this.status,
    required this.lockedUntil,
    required this.reason,
    required this.lockedBy,
  });

  factory LockUserResponseDto.fromJson(Map<String, dynamic> json) {
    return LockUserResponseDto(
      userId: (json['user_id'] ?? '').toString(),
      status: (json['status'] ?? '') as String,
      lockedUntil: (json['locked_until'] ?? '') as String,
      reason: (json['reason'] ?? '') as String,
      lockedBy: (json['locked_by'] ?? '') as String,
    );
  }
}

class UnlockUserResponseDto {
  final String userId;
  final String status;
  final String unlockedBy;

  const UnlockUserResponseDto({
    required this.userId,
    required this.status,
    required this.unlockedBy,
  });

  factory UnlockUserResponseDto.fromJson(Map<String, dynamic> json) {
    return UnlockUserResponseDto(
      userId: (json['user_id'] ?? '').toString(),
      status: (json['status'] ?? '') as String,
      unlockedBy: (json['unlocked_by'] ?? '') as String,
    );
  }
}

class RolePermissionsMatrixItemDto {
  final WorkshopRole role;
  final int tierRank;
  final List<String> inheritedRoles;
  final List<String> directPermissions;
  final List<String> effectivePermissions;

  const RolePermissionsMatrixItemDto({
    required this.role,
    required this.tierRank,
    this.inheritedRoles = const [],
    this.directPermissions = const [],
    this.effectivePermissions = const [],
  });

  factory RolePermissionsMatrixItemDto.fromJson(Map<String, dynamic> json) {
    return RolePermissionsMatrixItemDto(
      role: WorkshopRole.fromString((json['role'] ?? 'VIEWER') as String),
      tierRank: (json['tier_rank'] as num?)?.toInt() ?? 0,
      inheritedRoles: ((json['inherited_roles'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      directPermissions: ((json['direct_permissions'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      effectivePermissions: ((json['effective_permissions'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'role': role.value,
        'tier_rank': tierRank,
        'inherited_roles': inheritedRoles,
        'direct_permissions': directPermissions,
        'effective_permissions': effectivePermissions,
      };
}

class UpdatedRolePermissionsDto {
  final WorkshopRole role;
  final List<String> effectivePermissions;

  const UpdatedRolePermissionsDto({
    required this.role,
    this.effectivePermissions = const [],
  });

  factory UpdatedRolePermissionsDto.fromJson(Map<String, dynamic> json) {
    return UpdatedRolePermissionsDto(
      role: WorkshopRole.fromString((json['role'] ?? 'VIEWER') as String),
      effectivePermissions: ((json['effective_permissions'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
