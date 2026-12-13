import 'package:supabase_flutter/supabase_flutter.dart';
import '../Services//Auth_service.dart';

class PasswordResetService extends AuthService {
  String? _verifiedUserId;

  // إرسال رمز استعادة كلمة المرور
  Future<void> sendOtp(String email) async {
    await cancelRecovery();

    await client.auth.resetPasswordForEmail(email.trim());
  }

  // التحقق من رمز الاستعادة
  Future<void> verifyResetCode(String email, String code) async {
    await cancelRecovery();

    final response = await client.auth.verifyOTP(
      email: email.trim(),
      token: code.trim(),
      type: OtpType.recovery,
    );

    try {
      final user = response.user;

      if (response.session == null || user == null) {
        throw AuthException('فشل التحقق من الرمز');
      }

      await checkAccount(email: email);

      _verifiedUserId = user.id;
    } catch (_) {
      if (response.session != null) {
        await rejectSession();
      }

      rethrow;
    }
  }

  // التحقق من وجود جلسة استعادة صحيحة
  bool hasVerifiedRecovery() {
    final user = client.auth.currentUser;

    return client.auth.currentSession != null &&
        user != null &&
        user.id == _verifiedUserId;
  }

  // تحديث كلمة المرور
  Future<void> resetPassword(String password) async {
    if (!hasVerifiedRecovery()) {
      throw AuthException('يجب التحقق من الرمز أولاً');
    }

    if (password.length < 8) {
      throw AuthException('يجب ألا تقل كلمة المرور عن 8 أحرف');
    }

    await checkAccount();

    await client.auth.updateUser(UserAttributes(password: password));
  }

  // إنهاء جلسة الاستعادة بعد تغيير كلمة المرور
  Future<void> finishRecovery() async {
    if (!hasVerifiedRecovery()) {
      throw AuthException('جلسة الاستعادة غير متاحة');
    }

    await client.auth.signOut(scope: SignOutScope.global);

    _verifiedUserId = null;
  }

  // إلغاء عملية الاستعادة
  Future<void> cancelRecovery() async {
    if (_verifiedUserId != null) {
      if (client.auth.currentUser?.id == _verifiedUserId) {
        await rejectSession();
      }

      _verifiedUserId = null;
    }
  }
}