import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service.dart';

class SearcherAuthService extends AuthService {
  static const int roleId = 3;

  static const String webClientId =
      '752578251586-did7llplp1lnlg330c0ukb718nq68v4h.apps.googleusercontent.com';

  static final googleInitialization = GoogleSignIn.instance.initialize(
    serverClientId: webClientId,
  );

  // إنشاء حساب الباحث
  Future<void> signUp({
    required String username,
    required String email,
    required String phone,
    required String password,
  }) async {
    await register(email, password, {
      'username': username.trim(),
      'phone': phone.trim(),
      'account_type': 'user',
    });
  }

  // التحقق من صلاحية الباحث
  Future<Map<String, dynamic>> checkSearcher({String? email}) {
    return checkAccount(roleId: roleId, email: email);
  }

  // تسجيل دخول الباحث
  Future<Map<String, dynamic>> signIn(String email, String password) {
    return login(email, password, roleId: roleId);
  }

  // googleتسجيل الدخول باستخدام
  Future<void> signInWithGoogle() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw AuthException(' Google    j  ');
    }

    await googleInitialization;

    final googleUser = await GoogleSignIn.instance.authenticate();

    final idToken = googleUser.authentication.idToken;

    if (idToken == null) {
      throw AuthException('google تعذر الحصول على رمز مصادقة ');
    }

    const scopes = ['email', 'profile'];

    final authorization =
        await googleUser.authorizationClient.authorizationForScopes(scopes) ??
            await googleUser.authorizationClient.authorizeScopes(scopes);

    final response = await client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: authorization.accessToken,
    );

    try {
      if (response.session == null) {
        throw AuthException('تعذر إنشاء جلسة تسجيل الدخول');
      }

      await checkSearcher();
    } catch (_) {
      if (response.session != null) {
        await rejectSession();
      }

      rethrow;
    }
  }
}