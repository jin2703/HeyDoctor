import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_api_client.dart';
import '../models/auth_session.dart';

class AuthState {
  const AuthState({
    required this.language,
    this.session,
  });

  factory AuthState.initial() {
    return const AuthState(language: 'en');
  }

  final String language;
  final AuthSession? session;

  bool get isSignedIn => session != null;

  AuthState copyWith({
    String? language,
    AuthSession? session,
    bool clearSession = false,
  }) {
    return AuthState(
      language: language ?? this.language,
      session: clearSession ? null : session ?? this.session,
    );
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(apiClient: AuthApiClient());
});

class AuthController extends StateNotifier<AuthState> {
  AuthController({required AuthApiClient apiClient})
      : _apiClient = apiClient,
        super(AuthState.initial());

  final AuthApiClient _apiClient;

  Future<void> signup({
    required String email,
    required String password,
    required String preferredLanguage,
  }) async {
    final session = await _apiClient.signup(
      email: email,
      password: password,
      preferredLanguage: preferredLanguage,
    );
    state = state.copyWith(
      language: session.user.preferredLanguage,
      session: session,
    );
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final session = await _apiClient.login(
      email: email,
      password: password,
    );
    state = state.copyWith(
      language: session.user.preferredLanguage,
      session: session,
    );
  }

  Future<void> updateLanguage(String preferredLanguage) async {
    final session = state.session;
    if (session == null) {
      state = state.copyWith(language: preferredLanguage);
      return;
    }

    final user = await _apiClient.updateLanguage(
      accessToken: session.accessToken,
      preferredLanguage: preferredLanguage,
    );
    state = state.copyWith(
      language: user.preferredLanguage,
      session: session.copyWith(user: user),
    );
  }

  void continueAsGuest(String preferredLanguage) {
    state = state.copyWith(
      language: preferredLanguage,
      clearSession: true,
    );
  }

  void logout() {
    state = state.copyWith(clearSession: true);
  }
}
