import 'dart:async';

import 'package:flexpos/app/app.dart';
import 'package:flexpos/app/config/app_config.dart';
import 'package:flexpos/app/router/app_router.dart';
import 'package:flexpos/core/providers/core_providers.dart';
import 'package:flexpos/features/auth/data/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository(super.client);

  final StreamController<AuthState> _controller =
      StreamController<AuthState>.broadcast();
  Session? session;

  @override
  Stream<AuthState> get authStateChanges => _controller.stream;

  @override
  Session? get currentSession => session;

  void emit(AuthChangeEvent event, [Session? nextSession]) {
    session = nextSession;
    _controller.add(AuthState(event, nextSession));
  }

  Future<void> close() async {
    await _controller.close();
    client.auth.dispose();
  }
}

SupabaseClient _createTestClient() => SupabaseClient(
  'https://example.supabase.co',
  'sb_publishable_test',
  authOptions: const AuthClientOptions(autoRefreshToken: false),
);

void main() {
  testWidgets('navigating directly to /update-password shows update screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final authRepository = _FakeAuthRepository(_createTestClient());
    addTearDown(authRepository.close);

    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            appName: 'FlexPOS Test',
            supabaseUrl: 'https://example.supabase.co',
            supabasePublishableKey: 'sb_publishable_test',
          ),
        ),
        sharedPreferencesProvider.overrideWithValue(preferences),
        authRepositoryProvider.overrideWithValue(authRepository),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FlexPosApp(),
      ),
    );
    await tester.pumpAndSettle();

    container.read(appRouterProvider).go('/update-password');
    await tester.pumpAndSettle();

    expect(find.text('Choose a new password'), findsOneWidget);
  });

  testWidgets('passwordRecovery flag and event route to /update-password', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final authRepository = _FakeAuthRepository(_createTestClient());
    addTearDown(authRepository.close);

    final recoveryFlag = PasswordRecoveryFlag(pending: true);
    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            appName: 'FlexPOS Test',
            supabaseUrl: 'https://example.supabase.co',
            supabasePublishableKey: 'sb_publishable_test',
          ),
        ),
        sharedPreferencesProvider.overrideWithValue(preferences),
        authRepositoryProvider.overrideWithValue(authRepository),
        passwordRecoveryFlagProvider.overrideWithValue(recoveryFlag),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FlexPosApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Choose a new password'), findsOneWidget);
    expect(recoveryFlag.pending, isFalse);

    container.read(appRouterProvider).go('/login');
    await tester.pumpAndSettle();
    expect(find.text('Choose a new password'), findsNothing);

    authRepository.emit(AuthChangeEvent.passwordRecovery);
    await tester.pumpAndSettle();
    expect(find.text('Choose a new password'), findsOneWidget);
  });
}
