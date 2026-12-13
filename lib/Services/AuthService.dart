import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {

  final SupabaseClient client = Supabase.instance.client;

  // إنهاء الجلسة غير الصالحة
  Future<void> rejectSession() async {
    await client.auth.signOut(
      scope: SignOutScope.local,
    );
  }

  // إنشاء حساب
  Future<void> register(
      String email,
      String password,
      Map<String, dynamic> data,
      ) async {

    final response = await client.auth.signUp(
      email: email.trim(),
      password: password,
      data: data,
    );

    if (response.session != null) {
      await rejectSession();

      throw AuthException(
        'يجب تفعيل تأكيد البريد الإلكتروني في النظام',
      );
    }

    if (response.user == null) {
      throw AuthException('تعذر إنشاء الحساب');
    }

    if (response.user?.identities?.isEmpty == true) {
      throw AuthException(
        'تعذر التسجيل بهذا البريد، يرجى تسجيل الدخول أو إعادة إرسال الرمز',
      );
    }
  }

  // تأكيد البريد الإلكتروني
  Future<void> verify(
      String email,
      String code,
      ) async {

    final response = await client.auth.verifyOTP(
      email: email.trim(),
      token: code.trim(),
      type: OtpType.email,
    );

    final user = response.user;
    final session = response.session;

    if (session == null ||
        user == null ||
        user.emailConfirmedAt == null ||
        user.email?.toLowerCase() !=
            email.trim().toLowerCase()) {

      if (session != null) {
        await rejectSession();
      }

      throw AuthException('تعذر تأكيد البريد الإلكتروني');
    }
  }

  // إعادة إرسال رمز التحقق
  Future<void> resend(String email) async {

    await client.auth.resend(
      type: OtpType.signup,
      email: email.trim(),
    );
  }

  // التحقق من الحساب
  Future<Map<String, dynamic>> checkAccount({
    int? roleId,
    String? email,
  }) async {

    final user = client.auth.currentUser;
    final session = client.auth.currentSession;

    if (user == null || session == null) {
      throw AuthException('يرجى تسجيل الدخول أولاً');
    }

    if (user.emailConfirmedAt == null) {
      throw AuthException('يرجى تأكيد البريد الإلكتروني');
    }

    if (email != null &&
        user.email?.toLowerCase() !=
            email.trim().toLowerCase()) {
      throw AuthException('البريد الإلكتروني غير مطابق');
    }

    final profile = await client
        .from('users')
        .select('role_id, is_active')
        .eq('auth_id', user.id)
        .maybeSingle();

    if (profile == null) {
      throw AuthException('الحساب غير موجود');
    }

    if (profile['is_active'] != true) {
      throw AuthException('الحساب غير نشط');
    }

    if (roleId != null && profile['role_id'] != roleId) {
      throw AuthException('نوع الحساب غير مطابق');
    }

    return profile;
  }

  // إكمال التسجيل
  Future<void> completeRegistration(
      String email, {
        int? roleId,
      }) async {

    try {
      await checkAccount(
        email: email,
        roleId: roleId,
      );
    } catch (_) {
      await rejectSession();
      rethrow;
    }
  }

  // تسجيل الدخول
  Future<Map<String, dynamic>> login(
      String email,
      String password, {
        int? roleId,
      }) async {

    final response = await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );

    if (response.session == null) {
      throw AuthException('تعذر تسجيل الدخول');
    }

    try {
      return await checkAccount(
        email: email,
        roleId: roleId,
      );
    } catch (_) {
      await rejectSession();
      rethrow;
    }
  }
}