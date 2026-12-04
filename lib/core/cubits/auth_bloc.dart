import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:http/http.dart' as http;

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthSessionChecked extends AuthEvent {
  const AuthSessionChecked();
}

class AuthPasswordSignInRequested extends AuthEvent {
  const AuthPasswordSignInRequested({
    required this.username,
    required this.password,
  });
  final String username;
  final String password;
  @override
  List<Object?> get props => [username, password];
}

class AuthPkceStartRequested extends AuthEvent {
  const AuthPkceStartRequested({
    this.username = '',
    this.password = '',
  });
  final String username;
  final String password;
  @override
  List<Object?> get props => [username, password];
}

class AuthPkceCodeExchanged extends AuthEvent {
  const AuthPkceCodeExchanged(this.code);
  final String code;
  @override
  List<Object?> get props => [code];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthSessionRevoked extends AuthEvent {
  const AuthSessionRevoked([this.reason]);
  final String? reason;
  @override
  List<Object?> get props => [reason];
}

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthChecking extends AuthState {
  const AuthChecking();
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({this.errorMessage});
  final String? errorMessage;
  @override
  List<Object?> get props => [errorMessage];
}

class AuthSubmitting extends AuthState {
  const AuthSubmitting();
}

class AuthPkceAwaitingCallback extends AuthState {
  const AuthPkceAwaitingCallback(this.authorizeUri);
  final Uri authorizeUri;
  @override
  List<Object?> get props => [authorizeUri];
}

class AuthRateLimited extends AuthState {
  const AuthRateLimited(this.retryAfterSeconds, this.message);
  final int retryAfterSeconds;
  final String message;
  @override
  List<Object?> get props => [retryAfterSeconds, message];
}

class AuthLockedOut extends AuthState {
  const AuthLockedOut({required this.message, this.lockedUntil});
  final String message;
  final String? lockedUntil;
  @override
  List<Object?> get props => [message, lockedUntil];
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({
    required this.user,
    required this.primaryRole,
    required this.permissions,
  });

  final UserProfileDto user;
  final WorkshopRole primaryRole;
  final List<String> permissions;

  bool hasRole(WorkshopRole minRole) => primaryRole.isAtLeast(minRole);
  bool hasPermission(String permission) => permissions.contains(permission);

  String get defaultLandingRoute {
    if (primaryRole == WorkshopRole.operator) return '/floor/scanner';
    if (primaryRole == WorkshopRole.estimator) return '/sales/quotes';
    if (primaryRole.isAtLeast(WorkshopRole.supervisor)) return '/reports/sales';
    return '/cutting/jobs';
  }

  @override
  List<Object?> get props => [user.id, primaryRole, permissions];
}

/// Manages OAuth 2.0 Password Bearer and Authorization Code + PKCE (`S256`)
/// via [GlassAluApiClient.authSession].
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._client) : super(const AuthChecking()) {
    on<AuthSessionChecked>(_onSessionChecked);
    on<AuthPasswordSignInRequested>(_onPasswordSignIn);
    on<AuthPkceStartRequested>(_onPkceStart);
    on<AuthPkceCodeExchanged>(_onPkceExchange);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthSessionRevoked>(_onRevoked);
  }

  final GlassAluApiClient _client;

  Future<void> _onSessionChecked(
    AuthSessionChecked e,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthChecking());
    final sw = Stopwatch()..start();
    final user = _client.authSession.currentUser;
    final access = await _client.tokenStorage.getAccessToken();
    final refresh = await _client.tokenStorage.getRefreshToken();
    const minDisplay = Duration(milliseconds: 850);
    if (sw.elapsed < minDisplay) {
      await Future<void>.delayed(minDisplay - sw.elapsed);
    }
    if (user != null &&
        ((access != null && access.isNotEmpty) ||
            (refresh != null && refresh.isNotEmpty))) {
      emit(
        AuthAuthenticated(
          user: user,
          primaryRole: user.role,
          permissions: user.permissions,
        ),
      );
    } else {
      await _client.authSession.clearLocalSession();
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onPasswordSignIn(
    AuthPasswordSignInRequested e,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthSubmitting());
    try {
      final resp = await _client.authSession.signInWithPassword(
        username: e.username.trim(),
        password: e.password,
      );
      emit(
        AuthAuthenticated(
          user: resp.user,
          primaryRole: resp.primaryRole,
          permissions: resp.permissions,
        ),
      );
    } on ApiException catch (err) {
      _emitAuthError(err, emit);
    } catch (err) {
      emit(AuthUnauthenticated(errorMessage: err.toString()));
    }
  }

  Future<void> _onPkceStart(
    AuthPkceStartRequested e,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthSubmitting());
    try {
      final authorizeUri =
          await _client.authSession.buildPkceAuthorizationUri();

      // Backend /oauth/authorize requires a Bearer token to issue the PKCE code.
      var bearer = await _client.tokenStorage.getAccessToken();
      if ((bearer == null || bearer.isEmpty) &&
          e.username.trim().isNotEmpty &&
          e.password.isNotEmpty) {
        final loginResp = await _client.auth.login(
          LoginRequest(
            username: e.username.trim(),
            password: e.password,
            clientId: _client.config.oauthClientId,
          ),
        );
        bearer = loginResp.data.accessToken;
      }

      if (bearer != null && bearer.isNotEmpty) {
        final req = http.Request('GET', authorizeUri)
          ..followRedirects = false
          ..headers['Authorization'] = 'Bearer $bearer';
        final streamed = await req.send();
        final loc = streamed.headers['location'];
        var code =
            loc == null ? null : Uri.tryParse(loc)?.queryParameters['code'];
        if ((code == null || code.isEmpty) &&
            streamed.statusCode >= 200 &&
            streamed.statusCode < 300) {
          final raw = await streamed.stream.bytesToString();
          if (raw.trim().isNotEmpty) {
            final decoded = jsonDecode(raw);
            if (decoded is Map<String, dynamic>) {
              code = OobAuthorizeResponseDto.fromJson(decoded).code;
            }
          }
        }
        if (code != null && code.isNotEmpty) {
          final tokenResp =
              await _client.authSession.exchangePkceCode(code: code);
          emit(
            AuthAuthenticated(
              user: tokenResp.user,
              primaryRole: tokenResp.primaryRole,
              permissions: tokenResp.permissions,
            ),
          );
          return;
        }
        if (streamed.statusCode >= 400) {
          final body = await streamed.stream.bytesToString();
          emit(
            AuthUnauthenticated(
              errorMessage: body.isNotEmpty
                  ? 'SSO authorization failed (HTTP ${streamed.statusCode}): $body'
                  : 'SSO authorization failed (HTTP ${streamed.statusCode}).',
            ),
          );
          return;
        }
      }

      emit(AuthPkceAwaitingCallback(authorizeUri));
    } on ApiException catch (err) {
      _emitAuthError(err, emit);
    } catch (err) {
      emit(AuthUnauthenticated(errorMessage: err.toString()));
    }
  }

  Future<void> _onPkceExchange(
    AuthPkceCodeExchanged e,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthSubmitting());
    try {
      final resp = await _client.authSession.exchangePkceCode(
        code: e.code.trim(),
      );
      emit(
        AuthAuthenticated(
          user: resp.user,
          primaryRole: resp.primaryRole,
          permissions: resp.permissions,
        ),
      );
    } on ApiException catch (err) {
      _emitAuthError(err, emit);
    } catch (err) {
      emit(AuthUnauthenticated(errorMessage: err.toString()));
    }
  }

  Future<void> _onLogout(
    AuthLogoutRequested e,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _client.authSession.logout();
    } catch (_) {
      await _client.authSession.clearLocalSession();
    }
    emit(const AuthUnauthenticated());
  }

  Future<void> _onRevoked(
    AuthSessionRevoked e,
    Emitter<AuthState> emit,
  ) async {
    await _client.authSession.clearLocalSession();
    emit(AuthUnauthenticated(errorMessage: e.reason));
  }

  void _emitAuthError(ApiException err, Emitter<AuthState> emit) {
    if (err.code == AppErrorCode.rateLimited) {
      emit(AuthRateLimited(30, err.message));
    } else if (err.code == AppErrorCode.accountLocked ||
        err.code == AppErrorCode.accountInactive) {
      emit(AuthLockedOut(message: err.message));
    } else {
      emit(AuthUnauthenticated(errorMessage: err.message));
    }
  }
}
