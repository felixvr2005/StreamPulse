import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/network/url_security_validator.dart';
import 'package:iptv_stream_app/features/auth/domain/services/app_auth_service.dart';
import 'package:iptv_stream_app/features/auth/presentation/providers/auth_gate_provider.dart';
import 'package:iptv_stream_app/features/auth/presentation/screens/login_gate_screen.dart';

void main() {
  group('AppAuthService', () {
    const service = AppAuthService();

    test('verifies the configured access password and rejects wrong inputs', () {
      expect(service.verifyPassword('250205'), isTrue);
      expect(service.verifyPassword(' 250205 '), isTrue);
      expect(service.verifyPassword('000000'), isFalse);
      expect(service.verifyPassword(''), isFalse);
    });

    test('applies progressive lockout after 5 failed attempts', () {
      expect(AppAuthService.lockoutDurationForFailures(1), Duration.zero);
      expect(AppAuthService.lockoutDurationForFailures(4), Duration.zero);
      expect(
        AppAuthService.lockoutDurationForFailures(5),
        const Duration(seconds: 30),
      );
      expect(
        AppAuthService.lockoutDurationForFailures(6),
        const Duration(seconds: 60),
      );
    });
  });

  group('LoginGateScreen', () {
    testWidgets('authenticates when 250205 is submitted and rejects wrong password', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                final auth = ref.watch(authGateProvider);
                return auth.isAuthenticated
                    ? const Scaffold(body: Text('AUTHENTICATED_OK'))
                    : const LoginGateScreen();
              },
            ),
          ),
        ),
      );

      // Wrong password first
      await tester.enterText(find.byType(TextField), '123456');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      expect(find.text('AUTHENTICATED_OK'), findsNothing);

      // Correct password
      await tester.enterText(find.byType(TextField), '250205');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      expect(find.text('AUTHENTICATED_OK'), findsOneWidget);
    });
  });

  group('UrlSecurityValidator', () {
    test('allows valid public http/https URLs and blocks SSRF/dangerous schemes', () {
      expect(UrlSecurityValidator.isSafeExternalUrl('https://vidsrc.su/embed/movie/550'), isTrue);
      expect(UrlSecurityValidator.isSafeExternalUrl('javascript:alert(1)'), isFalse);
      expect(UrlSecurityValidator.isSafeExternalUrl('data:text/html,<script>'), isFalse);
      expect(UrlSecurityValidator.isSafeExternalUrl('http://127.0.0.1:8080/admin'), isFalse);
      expect(UrlSecurityValidator.isSafeExternalUrl('http://169.254.169.254/latest/meta-data/'), isFalse);
      expect(UrlSecurityValidator.isSafeExternalUrl('http://192.168.1.1/'), isFalse);
      expect(UrlSecurityValidator.isSafeExternalUrl('http://localhost:3000/'), isFalse);
    });
  });
}
